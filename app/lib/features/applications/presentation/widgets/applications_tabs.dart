import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

enum ApplicationsTab { all, inProgress, completed }

/// All / In Progress / Completed tab row (Figma 111 px boxes at x 16 / 139 / 256).
class ApplicationsTabs extends StatelessWidget {
  const ApplicationsTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ApplicationsTab selected;
  final ValueChanged<ApplicationsTab> onChanged;

  static const _labels = {
    ApplicationsTab.all: 'All',
    ApplicationsTab.inProgress: 'In Progress',
    ApplicationsTab.completed: 'Completed',
  };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        // Figma: 111 px boxes at x 16 / 139 / 256 (gaps 12 and 6) so the free
        // labels land on their exact centres 71.5 / 194.5 / 311.5. The whole
        // group (351 px) scales down uniformly on narrow screens.
        final k = math.min(1.0, c.maxWidth / 351);
        Widget tab(ApplicationsTab t) => _TabPill(
          label: _labels[t]!,
          width: 111 * k,
          selected: t == selected,
          onTap: () => onChanged(t),
        );
        return Row(
          children: [
            tab(ApplicationsTab.all),
            SizedBox(width: 12 * k),
            tab(ApplicationsTab.inProgress),
            SizedBox(width: 6 * k),
            tab(ApplicationsTab.completed),
          ],
        );
      },
    );
  }
}

/// Kept local instead of AppFilterChip: the label is top-aligned (padding 8,
/// not centred), has no border and keeps one font weight when selected, and the
/// fill animates over 180 ms; AppFilterChip centres the label and always
/// borders / re-weights it, so it cannot reproduce these pixels.
class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.width,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final double width;
  final bool selected;
  final VoidCallback onTap;

  static const _radius = BorderRadius.all(Radius.circular(19));

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        borderRadius: _radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: _radius,
          // Only the fill animates; the size follows the layout immediately so
          // a width change (rotation / resize) never overflows the row.
          child: SizedBox(
            width: width,
            height: 38,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              // Label box top = pill top + 8 (2.5 px above the centre).
              alignment: Alignment.topCenter,
              padding: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: selected ? const Color(0x661D4DA1) : Colors.transparent,
                borderRadius: _radius,
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.21,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
