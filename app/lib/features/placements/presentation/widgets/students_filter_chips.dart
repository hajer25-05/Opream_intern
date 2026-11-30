import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'students_tokens.dart';

class StudentsFilterChips extends StatelessWidget {
  const StudentsFilterChips({
    super.key,
    required this.selected,
    required this.onSelect,
    this.all,
    this.active,
    this.top,
  });

  final StudentsFilter selected;
  final ValueChanged<StudentsFilter> onSelect;
  final int? all;
  final int? active;
  final int? top;

  @override
  Widget build(BuildContext context) {
    final chips = [
      _Chip(
        label: 'All',
        count: all,
        selected: selected == StudentsFilter.all,
        onTap: () => onSelect(StudentsFilter.all),
      ),
      _Chip(
        label: 'At Risk (<60%)',
        leading: const StatusDot(msError),
        selected: selected == StudentsFilter.atRisk,
        onTap: () => onSelect(StudentsFilter.atRisk),
      ),
      _Chip(
        label: 'Active',
        count: active,
        selected: selected == StudentsFilter.active,
        onTap: () => onSelect(StudentsFilter.active),
      ),
      _Chip(
        label: 'Top Performers',
        count: top,
        leading: const FigmaIcon(
          '$msAssets/star.svg',
          width: 11.667,
          height: 11.083,
        ),
        selected: selected == StudentsFilter.top,
        onTap: () => onSelect(StudentsFilter.top),
      ),
    ];
    return SizedBox(
      height: 28,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsetsDirectional.only(start: 21, end: 16),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) =>
            Align(alignment: Alignment.topCenter, child: chips[i]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? msPrimary : Colors.white,
          borderRadius: BorderRadius.circular(9999),
          boxShadow: msShadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 6)],
            Text(
              label,
              style: msText(
                11,
                FontWeight.w500,
                selected ? Colors.white : msSecondary,
                lh: 14,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: selected ? const Color(0x40FFFFFF) : msSurfaceHigh,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  '$count',
                  style: msText(
                    10,
                    FontWeight.w500,
                    selected ? Colors.white : msOnSurfaceVariant,
                    lh: 14,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
