import 'package:flutter/material.dart';

import '../../../../shared/widgets/components/app_filter_chip.dart';
import 'internship_filters.dart';

const _chipBorder = Color(0x611D4DA1); // primary @ 38%

class InternshipChipsRow extends StatelessWidget {
  const InternshipChipsRow({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final InternshipChip selected;
  final ValueChanged<InternshipChip> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final chipsWidth = InternshipChip.values.fold<double>(
          0,
          (s, e) => s + e.width,
        );
        // As designed (33 / 26) when there is room, else a tighter symmetric gutter.
        final roomy = c.maxWidth - chipsWidth >= 59 + 3 * 12;
        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: roomy ? 33 : 12,
            end: roomy ? 26 : 12,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final chip in InternshipChip.values)
                Flexible(
                  child: AppFilterChip(
                    label: chip.label,
                    width: chip.width,
                    borderColor: _chipBorder,
                    selected: chip == selected,
                    onTap: () => onSelected(chip),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
