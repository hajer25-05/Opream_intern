import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/async_view.dart';
import 'student_details_tokens.dart';

class StudentListTab<T> extends StatelessWidget {
  const StudentListTab({
    super.key,
    required this.value,
    required this.onRetry,
    required this.empty,
    required this.emptyIcon,
    required this.item,
  });

  final AsyncValue<List<T>> value;
  final VoidCallback onRetry;
  final String empty;
  final Widget emptyIcon;
  final Widget Function(T) item;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: AsyncView<List<T>>(
      value: value,
      onRetry: onRetry,
      compact: true,
      data: (list) => list.isEmpty
          ? Container(
              decoration: sdCardDecoration,
              child: _EmptyBox(message: empty, icon: emptyIcon),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < list.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  item(list[i]),
                ],
              ],
            ),
    ),
  );
}

/// Same layout as the shared `EmptyState`, but takes any icon widget so the
/// Figma SVG exports can be used.
class _EmptyBox extends StatelessWidget {
  const _EmptyBox({required this.message, required this.icon});

  final String message;
  final Widget icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );
}
