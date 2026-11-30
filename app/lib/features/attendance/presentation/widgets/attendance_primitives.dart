import 'package:flutter/material.dart';

import '../../domain/entities/attendance_status.dart';
import 'student_attendance_common.dart';

// Small building blocks shared by the student attendance widgets.

class AttScroll extends StatelessWidget {
  const AttScroll({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
    children: children,
  );
}

class AttSectionTitle extends StatelessWidget {
  const AttSectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: kAttInk,
          ),
        ),
      ),
      if (trailing != null)
        Text(
          trailing!,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: kAttSecondary,
          ),
        ),
    ],
  );
}

class AttBordered extends StatelessWidget {
  const AttBordered({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: kAttBorder),
    ),
    child: child,
  );
}

class AttPill extends StatelessWidget {
  const AttPill({
    super.key,
    required this.label,
    required this.fg,
    required this.bg,
    this.icon,
  });

  final String label;
  final Color fg;
  final Color bg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: fg,
          ),
        ),
      ],
    ),
  );
}

AttPill attStatusPill(AttStatus s) => switch (s) {
  AttStatus.present => const AttPill(
    label: 'Present',
    fg: kAttGreen,
    bg: kAttGreenBg,
  ),
  AttStatus.late => const AttPill(
    label: 'Late',
    fg: kAttAmber,
    bg: kAttAmberBg,
  ),
  AttStatus.absent => const AttPill(
    label: 'Absent',
    fg: kAttRed,
    bg: kAttRedBg,
  ),
  AttStatus.excused => const AttPill(
    label: 'Excused',
    fg: kAttPrimary,
    bg: kAttChipBg,
  ),
  AttStatus.pending => const AttPill(
    label: 'Pending',
    fg: kAttMuted,
    bg: kAttGreyBg,
  ),
};

class AttPrimaryButton extends StatelessWidget {
  const AttPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 53,
    width: double.infinity,
    child: FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: kAttPrimary,
        disabledBackgroundColor: kAttPrimary.withValues(alpha: 0.6),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
      ),
      child: busy
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: Colors.white,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(label),
              ],
            ),
    ),
  );
}
