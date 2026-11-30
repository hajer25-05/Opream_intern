import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/routes.dart';
import '../../../../../shared/widgets/components/components.dart';
import '../../../../../shared/widgets/feedback.dart';
import '../../../../applications/presentation/providers/applications_providers.dart';
import '../../../../auth/presentation/providers/auth_controller.dart';
import '../../../di/exams_di.dart';
import '../../../domain/entities/exam.dart';
import '../../../domain/entities/exam_answer.dart';
import '../../../domain/entities/exam_draft.dart';
import '../../providers/exams_providers.dart';
import 'exam_nav_bar.dart';
import 'exam_progress.dart';
import 'exam_question_content.dart';
import 'exam_question_view.dart';
import 'exam_review_sheet.dart';
import 'exam_save_label.dart';
import 'exam_session_frame.dart';
import 'exam_step_layout.dart';
import 'exam_submit_bar.dart';
import 'exam_submit_layout.dart';
import 'exam_submit_progress.dart';
import 'exam_time_up_overlay.dart';

/// Leaves the exam flow: back to the previous route, or the exam intro when
/// the runner was opened directly.
void exitExam(BuildContext context, String examId) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(Routes.exam(examId));
  }
}

/// Number of automatic submit attempts after time-up (1 + 3 backoff retries).
const _autoAttempts = 4;

/// A running exam attempt: answers, flags, autosave + on-device draft,
/// countdown and the (manual or time-up) submit.
class ExamSession extends ConsumerStatefulWidget {
  const ExamSession({
    super.key,
    required this.examId,
    required this.exam,
    required this.now,
  });

  final String examId;
  final Exam exam;
  final DateTime Function() now;

  @override
  ConsumerState<ExamSession> createState() => ExamSessionState();
}

class ExamSessionState extends ConsumerState<ExamSession> {
  late final List<ExamQuestion> _questions = widget.exam.questions;
  final Map<String, dynamic> _answers = {};
  final Set<String> _flagged = {};
  final Map<String, TextEditingController> _textCtrls = {};
  final _scroll = ScrollController();
  late DateTime _deadline;
  Duration _remaining = Duration.zero;
  Timer? _ticker;
  Timer? _debounce;
  Timer? _retry;
  int _index = 0;
  ExamSaveState _save = ExamSaveState.idle;
  bool _submitting = false;
  bool _submitted = false;

  /// Time was already up on open; the auto submit starts after the first
  /// frame (the overlay shows "Submitting…" meanwhile, not a failure).
  bool _autoPending = false;

  /// Zero-based attempt of the running time-up submit (for the overlay copy).
  int _attempt = 0;

  /// A confirm dialog (leave / submit) is open on the root navigator.
  bool _dialogOpen = false;

  /// On-device state is scoped per user and exam.
  late final String _draftId;

  bool get _timeUp => _remaining <= Duration.zero;

  DateTime _now() => widget.now();

  @override
  void initState() {
    super.initState();
    final uid = ref.read(currentUserProvider)?.id ?? 'anon';
    _draftId = ExamDraft.idFor(uid, widget.examId);
    final draft = ref.read(getExamDraftProvider)(_draftId);

    void restore(Map<String, dynamic> source) => source.forEach((qid, value) {
      final matches = _questions.where((q) => q.id == qid);
      if (matches.isEmpty) return;
      final v = matches.first.normalizeAnswer(value);
      if (v != null) _answers[qid] = v;
    });
    restore(widget.exam.savedAnswers);
    // Answers mirrored on the device win: they include changes whose autosave failed.
    final local = draft.answers;
    if (local != null) restore(local);

    final ids = _questions.map((q) => q.id).toSet();
    _flagged.addAll(draft.flags.where(ids.contains));
    final savedIndex = draft.index;
    if (savedIndex != null && savedIndex >= 0 && savedIndex < _questions.length)
      _index = savedIndex;

    // Countdown: server startedAt when available, else a locally persisted start.
    var started = widget.exam.startedAt;
    if (started == null) {
      started = draft.startedAt;
      if (started == null) {
        started = _now();
        unawaited(
          ref.read(saveExamDraftProvider)(_draftId, startedAt: started),
        );
      }
    }
    _deadline = started.add(Duration(minutes: widget.exam.durationMinutes));
    final ends = widget.exam.endsAt;
    if (ends != null && ends.isBefore(_deadline)) _deadline = ends;
    _remaining = _deadline.difference(_now());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    if (_timeUp) {
      _autoPending = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _tick());
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _debounce?.cancel();
    _retry?.cancel();
    _scroll.dispose();
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool _isAnswered(ExamQuestion q) => isExamAnswerGiven(_answers[q.id]);

  /// Refreshes [_remaining] from the clock; once time is up the ticker stops
  /// (the time-up overlay owns the flow from then on).
  bool _syncTimeUp() {
    final remaining = _deadline.difference(_now());
    if (remaining != _remaining) setState(() => _remaining = remaining);
    if (_timeUp) _ticker?.cancel();
    return _timeUp;
  }

  void _tick() {
    if (!mounted || _submitted) return;
    setState(() => _remaining = _deadline.difference(_now()));
    if (_timeUp) {
      _ticker?.cancel();
      // Close an open leave/submit dialog so the auto submit owns the flow.
      if (_dialogOpen) Navigator.of(context, rootNavigator: true).pop(false);
      FocusManager.instance.primaryFocus?.unfocus();
      _submit(auto: true);
    }
  }

  // --- answers + autosave -------------------------------------------------

  void _select(ExamQuestion q, String option) {
    setState(() {
      if (q.type == QuestionType.multi) {
        final current = List<String>.from(
          (_answers[q.id] as List?) ?? const [],
        );
        if (!current.remove(option)) current.add(option);
        if (current.isEmpty) {
          _answers.remove(q.id);
        } else {
          _answers[q.id] = current;
        }
      } else {
        _answers[q.id] = option;
      }
    });
    _scheduleSave();
  }

  void _onText(ExamQuestion q, String text) {
    final before = _isAnswered(q);
    if (text.trim().isEmpty) {
      _answers.remove(q.id);
    } else {
      _answers[q.id] = text;
    }
    if (before != _isAnswered(q)) setState(() {});
    _scheduleSave();
  }

  TextEditingController _controllerFor(ExamQuestion q) =>
      _textCtrls.putIfAbsent(
        q.id,
        () => TextEditingController(text: (_answers[q.id] as String?) ?? ''),
      );

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _saveNow);
  }

  /// Mirrors the answers on the device so a failed autosave isn't lost.
  void _saveLocal() => unawaited(
    ref.read(saveExamDraftProvider)(
      _draftId,
      answers: Map<String, dynamic>.of(_answers),
    ),
  );

  Future<void> _saveNow() async {
    _debounce = null;
    if (_submitted || !mounted) return;
    _saveLocal();
    final autosave = ref.read(autosaveAnswersProvider);
    setState(() => _save = ExamSaveState.saving);
    try {
      await autosave(widget.examId, Map.of(_answers));
      if (mounted) setState(() => _save = ExamSaveState.saved);
    } catch (_) {
      // Autosave errors are silent; the final submit carries every answer.
      if (mounted) setState(() => _save = ExamSaveState.idle);
    }
  }

  /// Fire-and-forget save used when leaving the screen.
  void _flush() {
    _debounce?.cancel();
    _debounce = null;
    _saveLocal();
    final autosave = ref.read(autosaveAnswersProvider);
    final payload = Map<String, dynamic>.of(_answers);
    Future<void> run() async {
      try {
        await autosave(widget.examId, payload);
      } catch (_) {}
    }

    unawaited(run());
  }

  // --- navigation ---------------------------------------------------------

  void _goTo(int i) {
    if (i < 0 || i >= _questions.length) return;
    FocusScope.of(context).unfocus();
    setState(() => _index = i);
    unawaited(ref.read(saveExamDraftProvider)(_draftId, index: i));
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _toggleFlag() {
    final id = _questions[_index].id;
    setState(() {
      if (!_flagged.remove(id)) _flagged.add(id);
    });
    unawaited(
      ref.read(saveExamDraftProvider)(_draftId, flags: _flagged.toList()),
    );
  }

  Future<void> _confirmLeave() async {
    if (_submitted) {
      exitExam(context, widget.examId);
      return;
    }
    // Time is up: the blocking submit overlay owns the flow (it has Exit).
    if (_dialogOpen || _submitting || _timeUp) return;
    _dialogOpen = true;
    final ok = await confirmDialog(
      context,
      title: 'Leave exam?',
      message:
          'Your answers are saved. The timer keeps running while you are away.',
      confirm: 'Leave',
    );
    _dialogOpen = false;
    if (!ok || !mounted || _submitting || _submitted || _timeUp) return;
    _flush();
    exitExam(context, widget.examId);
  }

  /// Leaves after a failed time-up submit; answers stay mirrored on the
  /// device and the submit is attempted again when the exam is reopened.
  void _exitAfterFailure() {
    _retry?.cancel();
    _saveLocal();
    exitExam(context, widget.examId);
  }

  Future<void> _openReview() async {
    final picked = await showAppSheet<int>(
      context,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (_) => ExamReviewSheet(
        current: _index,
        answered: [for (final q in _questions) _isAnswered(q)],
        flagged: [for (final q in _questions) _flagged.contains(q.id)],
      ),
    );
    if (picked != null && mounted) _goTo(picked);
  }

  /// [auto]: the timer reached 00:00 — no confirmation, and failures are
  /// retried with backoff (2/4/8 s) behind the blocking overlay.
  Future<void> _submit({bool auto = false}) async {
    if (_submitting || _submitted) return;
    if (!auto && !_timeUp) {
      if (_dialogOpen) return;
      final total = _questions.length;
      final unanswered = total - _questions.where(_isAnswered).length;
      _dialogOpen = true;
      final ok = await confirmDialog(
        context,
        title: 'Submit exam?',
        message: unanswered > 0
            ? 'You have $unanswered unanswered question${unanswered == 1 ? '' : 's'}. '
                  'Unanswered questions score zero. Once submitted, you can\'t change your answers.'
            : 'You answered all $total questions. Once submitted, you can\'t change your answers.',
        confirm: 'Submit',
      );
      _dialogOpen = false;
      if (!ok || !mounted) return;
      // The timer may have auto-submitted while the dialog was open.
      if (_submitting || _submitted) return;
    }
    await _send(backoff: auto);
  }

  Future<void> _send({required bool backoff, int attempt = 0}) async {
    _debounce?.cancel();
    _debounce = null;
    _retry?.cancel();
    _retry = null;
    final submit = ref.read(submitExamProvider);
    final payload = Map<String, dynamic>.of(_answers);
    final timeUp = _timeUp;
    setState(() {
      _submitting = true;
      _autoPending = false;
      _attempt = attempt;
    });
    try {
      await submit(widget.examId, payload);
    } catch (e) {
      if (!mounted) return;
      _saveLocal();
      // Re-read the clock: the timer may have hit 00:00 while this request
      // was in flight. Its tick could not start the auto submit (we were
      // already submitting), so this failure hands over to the automatic
      // backoff path instead of leaving the time-up overlay on a spinner.
      final timeUpNow = _syncTimeUp();
      final ranOut = timeUpNow && !timeUp;
      if ((backoff || ranOut) && attempt < _autoAttempts - 1) {
        // Stay in the blocking "Submitting…" state until the next attempt.
        _retry = Timer(Duration(seconds: 2 << attempt), () {
          if (mounted && !_submitted)
            _send(backoff: true, attempt: attempt + 1);
        });
        return;
      }
      // Not submitting + time up = the overlay's "Submission failed" (Retry/Exit).
      setState(() => _submitting = false);
      // Time-up failures are explained by the overlay; manual ones by a snackbar.
      if (!timeUpNow) showError(context, e);
      return;
    }
    if (!mounted) return;
    final timeUpNow = _syncTimeUp();
    showMessage(
      context,
      timeUpNow
          ? 'Time is up — your answers were submitted.'
          : 'Exam submitted',
    );
    _submitted = true;
    _ticker?.cancel();
    unawaited(ref.read(clearExamDraftProvider)(_draftId));
    ref.invalidate(examResultProvider(widget.examId));
    ref.invalidate(myApplicationsProvider);
    ref.invalidate(myExamsProvider);
    context.pushReplacement(Routes.examResult(widget.examId));
  }

  // --- build --------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    final total = _questions.length;
    final answered = _questions.where(_isAnswered).length;
    final isLast = _index == total - 1;
    final locked = _timeUp || _submitting || _submitted;

    final view = ExamQuestionView(
      key: ValueKey(q.id),
      question: q,
      number: _index + 1,
      answer: _answers[q.id],
      locked: locked,
      onSelect: (o) => _select(q, o),
      textController: q.type == QuestionType.shortAnswer
          ? _controllerFor(q)
          : null,
      onText: (t) => _onText(q, t),
      look: isLast ? QuestionLook.submit : questionLookFor(q),
      scrollController: isLast ? _scroll : null,
      flagged: _flagged.contains(q.id),
      onFlag: isLast && !_submitted ? _toggleFlag : null,
    );

    final Widget body = isLast
        ? ExamSubmitLayout(
            progress: ExamSubmitProgress(
              remaining: _remaining,
              answered: answered,
              total: total,
              index: _index,
              save: _save,
            ),
            question: view,
            submitBar: ExamSubmitBar(
              answered: answered,
              total: total,
              submitting: _submitting && !_timeUp,
              onSubmit: _submitted || _timeUp ? null : () => _submit(),
              onReview: _openReview,
            ),
          )
        : ExamStepLayout(
            scrollController: _scroll,
            progress: ExamProgress(
              remaining: _remaining,
              answered: answered,
              total: total,
              index: _index,
              save: _save,
            ),
            question: view,
            navBar: ExamNavBar(
              canGoBack: _index > 0,
              flagged: _flagged.contains(q.id),
              enabled: !locked,
              onPrevious: () => _goTo(_index - 1),
              onFlag: _toggleFlag,
              onNext: () => _goTo(_index + 1),
            ),
          );

    return ExamSessionFrame(
      onBack: _confirmLeave,
      body: body,
      // Time is up: block the exam until the answers are submitted.
      overlay: _timeUp && !_submitted
          ? ExamTimeUpOverlay(
              submitting: _submitting || _autoPending,
              attempt: _attempt,
              maxAttempts: _autoAttempts,
              answered: answered,
              total: total,
              onRetry: () => _send(backoff: false),
              onExit: _exitAfterFailure,
            )
          : null,
    );
  }
}
