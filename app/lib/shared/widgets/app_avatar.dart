import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Person avatar: network photo when available, otherwise a design
/// placeholder asset, otherwise initials.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.url,
    this.initials = '',
    this.size = 40,
    this.placeholderAsset,
    this.background = const Color(0xFFDAE2FD),
  });

  final String? url;
  final String initials;
  final double size;

  /// e.g. `assets/figma/mentor_home/avatar_male.png`.
  final String? placeholderAsset;
  final Color background;

  @override
  Widget build(BuildContext context) {
    Widget fallback() {
      if (placeholderAsset != null) {
        return Image.asset(
          placeholderAsset!,
          width: size,
          height: size,
          fit: BoxFit.cover,
        );
      }
      return Container(
        width: size,
        height: size,
        color: background,
        alignment: Alignment.center,
        child: Text(
          initials.isEmpty ? '?' : initials,
          style: TextStyle(
            fontSize: size * 0.36,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      );
    }

    final hasUrl = url != null && url!.startsWith('http');
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: hasUrl
            ? Image.network(
                url!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback(),
              )
            : fallback(),
      ),
    );
  }
}
