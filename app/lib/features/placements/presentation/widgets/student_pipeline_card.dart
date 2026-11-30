import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/utils/format.dart';
import '../../../../shared/widgets/figma_icon.dart';
import '../../domain/entities/placement.dart';
import 'student_details_tokens.dart';
import 'student_details_helpers.dart';

enum _StepState { done, current, upcoming, ended }

class _Step {
  const _Step(this.label, this.sub, this.state, {this.subColor, this.icon});

  final String label;
  final String sub;
  final _StepState state;
  final Color? subColor;

  /// Asset drawn inside an upcoming step's circle.
  final String? icon;

  TextStyle get labelStyle => switch (state) {
    _StepState.done => sdText(
      11,
      FontWeight.w600,
      sdOnSurface,
      height: 14 / 11,
    ),
    _StepState.current => sdText(
      11,
      FontWeight.w700,
      sdPrimary,
      height: 14 / 11,
    ),
    _StepState.upcoming => sdText(
      11,
      FontWeight.w500,
      sdOutline,
      height: 14 / 11,
    ),
    _StepState.ended => sdText(11, FontWeight.w700, sdError, height: 14 / 11),
  };

  TextStyle get subStyle => switch (state) {
    _StepState.done => sdText(
      10,
      FontWeight.w500,
      subColor ?? sdPrimary,
      height: 15 / 10,
    ),
    _StepState.current => sdText(
      10,
      FontWeight.w600,
      subColor ?? sdPrimary,
      height: 15 / 10,
    ),
    _StepState.upcoming => sdText(
      10,
      FontWeight.w400,
      sdSecondary,
      height: 15 / 10,
    ),
    _StepState.ended => sdText(10, FontWeight.w600, sdError, height: 15 / 10),
  };
}

class StudentPipelineCard extends StatelessWidget {
  const StudentPipelineCard({super.key, required this.placement});

  final Placement placement;

  @override
  Widget build(BuildContext context) {
    final p = placement;
    final now = DetailsClock.of(context);
    final wp = weekProgress(p, now);
    final phase = placementPhaseOf(p, now);
    final season = p.seasonTitle;
    final futureStart = p.startDate != null && p.startDate!.isAfter(now);
    final exam = p.examScore;

    final weekLine = switch (phase) {
      PlacementPhase.pending =>
        futureStart ? 'Starts ${Fmt.date(p.startDate)}' : 'Not started yet',
      _ when wp != null => 'Week ${wp.$1} of ${wp.$2}',
      PlacementPhase.completed => 'Internship completed',
      PlacementPhase.ended => 'Internship ended',
      PlacementPhase.active => 'Schedule not set yet',
    };
    final subtitle = season == null ? weekLine : '$weekLine ($season)';

    final internship = switch (phase) {
      PlacementPhase.pending => const _Step(
        'Internship',
        'Upcoming',
        _StepState.upcoming,
      ),
      PlacementPhase.active => _Step(
        'Internship',
        wp == null ? 'In progress' : 'Week ${wp.$1}/${wp.$2}',
        _StepState.current,
      ),
      PlacementPhase.completed => const _Step(
        'Internship',
        'Completed',
        _StepState.done,
        subColor: sdSuccess,
      ),
      PlacementPhase.ended => const _Step(
        'Internship',
        'Ended',
        _StepState.ended,
      ),
    };
    final steps = [
      const _Step('Applied', 'Verified', _StepState.done, subColor: sdSuccess),
      _Step(
        'Assessment',
        exam == null ? 'Completed' : '${sdNum(exam)}% Score',
        _StepState.done,
        subColor: sdPrimary,
      ),
      internship,
      _Step(
        'Defense',
        'Pending',
        phase == PlacementPhase.completed
            ? _StepState.current
            : _StepState.upcoming,
        icon: '$sdAssets/graduation_cap.svg',
      ),
    ];
    final stage = switch (phase) {
      PlacementPhase.pending => 2,
      PlacementPhase.completed => 4,
      _ => 3,
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: sdCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Internship Pipeline',
                      style: sdText(
                        16,
                        FontWeight.w600,
                        sdOnSurface,
                        height: 22 / 16,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: sdText(
                        13,
                        FontWeight.w400,
                        sdSecondary,
                        height: 18 / 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: const BoxDecoration(
                  color: sdPrimaryContainer,
                  borderRadius: BorderRadius.all(Radius.circular(9999)),
                ),
                child: Text(
                  'Stage $stage/4',
                  style: sdText(
                    11,
                    FontWeight.w600,
                    sdPrimary,
                    height: 14 / 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Stepper(steps: steps),
        ],
      ),
    );
  }
}

/// One full track + one progress overlay under a spaceBetween row of steps
/// (exact.md §6). Step column widths are measured so the progress bar can end
/// under the furthest reached step's circle.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.steps});

  final List<_Step> steps;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final widths = [
        for (final s in steps)
          math
              .max(
                32.0,
                math.max(
                  sdTextWidth(context, s.label, s.labelStyle),
                  sdTextWidth(context, s.sub, s.subStyle),
                ),
              )
              .ceilToDouble(),
      ];
      final total = widths.fold<double>(0, (a, b) => a + b);
      final space = steps.length < 2
          ? 0.0
          : math.max(0.0, (constraints.maxWidth - total) / (steps.length - 1));
      final centres = <double>[];
      var x = 0.0;
      for (final w in widths) {
        centres.add(x + w / 2);
        x += w + space;
      }
      final reached = steps.lastIndexWhere(
        (s) => s.state != _StepState.upcoming,
      );
      final progress = reached < 0
          ? 0.0
          : math.max(0.0, centres[reached] + 13.4 - 16);
      final progressColor =
          reached >= 0 && steps[reached].state == _StepState.ended
          ? sdError
          : sdPrimary;
      return Stack(
        children: [
          const PositionedDirectional(
            start: 16,
            end: 16,
            top: 14,
            height: 4,
            child: ColoredBox(color: sdSurfaceHigh),
          ),
          PositionedDirectional(
            start: 16,
            top: 14,
            height: 4,
            width: math.min(progress, math.max(0, constraints.maxWidth - 32)),
            child: ColoredBox(color: progressColor),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < steps.length; i++)
                SizedBox(
                  width: widths[i],
                  child: _StepView(step: steps[i]),
                ),
            ],
          ),
        ],
      );
    },
  );
}

class _StepView extends StatelessWidget {
  const _StepView({required this.step});

  final _Step step;

  @override
  Widget build(BuildContext context) {
    final Widget circle = switch (step.state) {
      _StepState.done => Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: sdPrimary,
          shape: BoxShape.circle,
          boxShadow: [sdCardShadow],
        ),
        child: const FigmaIcon('$sdAssets/step_check.svg'),
      ),
      _StepState.current => Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: sdPrimaryContainer,
          shape: BoxShape.circle,
        ),
        child: Container(
          width: 16,
          height: 16,
          decoration: const BoxDecoration(
            color: sdPrimary,
            shape: BoxShape.circle,
          ),
        ),
      ),
      _StepState.upcoming => Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: sdSurfaceHigh,
          shape: BoxShape.circle,
        ),
        child: step.icon != null
            ? FigmaIcon(step.icon!)
            : Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Color(0xFFC2C6D8),
                  shape: BoxShape.circle,
                ),
              ),
      ),
      // Not designed: terminated / withdrawn placement.
      _StepState.ended => Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: sdErrorContainer,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.close_rounded, size: 16, color: sdError),
      ),
    };
    return Column(
      children: [
        circle,
        const SizedBox(height: 8),
        Text(
          step.label,
          textAlign: TextAlign.center,
          maxLines: 1,
          softWrap: false,
          style: step.labelStyle,
        ),
        Text(
          step.sub,
          textAlign: TextAlign.center,
          maxLines: 1,
          softWrap: false,
          style: step.subStyle,
        ),
      ],
    );
  }
}
