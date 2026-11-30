import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../di/reports_di.dart';
import '../../domain/entities/daily_report.dart';

/// Result of reviewing the pending entries of one weekly log.
class ReviewOutcome {
  const ReviewOutcome({
    required this.done,
    required this.total,
    required this.error,
  });

  final List<String> done;
  final int total;
  final Object? error;
}

/// Reviews every report in [pending] (one request per daily entry). Entries
/// that succeed are reported in [ReviewOutcome.done] even if a later one fails.
Future<ReviewOutcome> reviewReports(
  WidgetRef ref,
  List<DailyReport> pending, {
  required String decision,
  String? feedback,
}) async {
  final reviewReport = ref.read(reviewReportProvider);
  final done = <String>[];
  Object? error;
  try {
    for (final r in pending) {
      await reviewReport(r.id, decision: decision, feedback: feedback);
      done.add(r.id);
    }
  } catch (e) {
    error = e;
  }
  return ReviewOutcome(done: done, total: pending.length, error: error);
}

/// Tells the mentor how a review finished.
void showReviewOutcome(
  BuildContext context,
  ReviewOutcome outcome, {
  required String success,
}) {
  final error = outcome.error;
  if (error == null) {
    showMessage(context, success);
  } else if (outcome.done.isEmpty) {
    showError(context, error);
  } else {
    showMessage(
      context,
      '${outcome.done.length} of ${outcome.total} entries were saved. ${toAppException(error).message}',
      error: true,
    );
  }
}

/// Requests the reports export and reports the result to the mentor.
/// Call only while [context] is mounted; re-checks after the await.
Future<void> requestReportsExport(BuildContext context, WidgetRef ref) async {
  try {
    final job = await ref.read(createExportProvider)('reports');
    if (!context.mounted) return;
    showMessage(
      context,
      job.isReady
          ? 'Your reports export is ready.'
          : 'Reports export requested. We\'ll notify you when it\'s ready to download.',
    );
  } catch (e) {
    if (!context.mounted) return;
    final err = toAppException(e);
    if (err.statusCode == 403 || err.code == 'ROLE_FORBIDDEN') {
      showMessage(
        context,
        'Report exports are not available for mentor accounts yet. Please ask the internship office.',
        error: true,
      );
    } else {
      showError(context, e);
    }
  }
}
