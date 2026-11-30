import 'package:flutter/material.dart';

import 'student_details_tokens.dart';

class _Chip extends StatelessWidget {
  const _Chip(this.label, {required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: const BorderRadius.all(Radius.circular(999)),
    ),
    child: Text(label, style: sdText(12, FontWeight.w600, fg, height: 16 / 12)),
  );
}

class StudentTileShell extends StatelessWidget {
  const StudentTileShell({
    super.key,
    required this.icon,
    required this.child,
    required this.chipLabel,
    required this.chipBg,
    required this.chipFg,
    this.onTap,
  });

  final Widget icon;
  final Widget child;
  final String chipLabel;
  final Color chipBg;
  final Color chipFg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: sdCardDecoration,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: sdSurfaceLow,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                alignment: Alignment.center,
                child: icon,
              ),
              const SizedBox(width: 12),
              Expanded(child: child),
              const SizedBox(width: 8),
              _Chip(chipLabel, bg: chipBg, fg: chipFg),
            ],
          ),
        ),
      ),
    ),
  );
}
