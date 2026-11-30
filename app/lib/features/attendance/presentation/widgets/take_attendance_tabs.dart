import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'take_attendance_tokens.dart';

class TakeAttendanceTabs extends StatelessWidget {
  const TakeAttendanceTabs({
    super.key,
    required this.index,
    required this.labels,
    required this.onChanged,
  });

  final int index;
  final List<String> labels;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final icons = [Icons.qr_code_2_rounded, Icons.checklist_rounded];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 44,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: taGrey2,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == index,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      alignment: Alignment.center,
                      decoration: i == index
                          ? BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0F000000),
                                  blurRadius: 2,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            )
                          : null,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            icons[i % icons.length],
                            size: 18,
                            color: i == index ? AppColors.primary : taMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            labels[i],
                            maxLines: 1,
                            style: i == index
                                ? taText(14, FontWeight.w600, AppColors.primary)
                                : taText(14, FontWeight.w500, taMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
