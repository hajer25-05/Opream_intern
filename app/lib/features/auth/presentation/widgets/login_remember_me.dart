import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class RememberMeCheckbox extends StatelessWidget {
  const RememberMeCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      label: 'Remember me',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 25,
              height: 25,
              decoration: BoxDecoration(
                color: value ? AppColors.primary : Colors.white,
                border: Border.all(
                  color: value ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
              child: value
                  ? const Icon(Icons.check, size: 19, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 5),
            const Text(
              'Remember me',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textPrimary,
                height: 1.21,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
