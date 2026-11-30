import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icon.dart';

const _asset = 'assets/figma/application_details';

// Screen-specific tints (alpha baked in, as in Figma).
const _tileGreen = Color(0x6616A34A);
const _tileBlue = Color(0x661D4DA1);
const _tileRed = Color(0x40DC2626);
const _tileGrey = Color(0x335B5454);
const _badgeBlue = Color(0x691D4DA1);
const _badgeRed = Color(0x80DC2626);
const _stepGrey = Color(0x755B5454);
const _textMuted = Color(0x705B5454);

enum StageTileKind { done, pending, next, rejected, withdrawn }

enum StageBadgeIcon { check, desktop, file }

class StageTileAction {
  const StageTileAction(this.label, this.onTap);

  final String label;

  /// Null = disabled (drawn at 50% opacity).
  final VoidCallback? onTap;
}

class StageTile extends StatelessWidget {
  const StageTile({
    super.key,
    required this.kind,
    required this.title,
    required this.subtitle,
    this.icon = StageBadgeIcon.check,
    this.action,
  });

  final StageTileKind kind;
  final StageBadgeIcon icon;
  final String title;
  final String subtitle;
  final StageTileAction? action;

  Color get _color => switch (kind) {
    StageTileKind.done => _tileGreen,
    StageTileKind.pending || StageTileKind.next => _tileBlue,
    StageTileKind.rejected => _tileRed,
    StageTileKind.withdrawn => _tileGrey,
  };

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 58),
    decoration: BoxDecoration(
      color: _color,
      borderRadius: BorderRadius.circular(20),
    ),
    padding: const EdgeInsetsDirectional.only(
      start: 19,
      end: 12,
      top: 9,
      bottom: 9,
    ),
    child: Row(
      children: [
        _badge(),
        const SizedBox(width: 10),
        Expanded(
          // The design sets the text block ~3px above the tile's centre.
          child: Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 7),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: _textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (action != null) ...[
          const SizedBox(width: 8),
          _Pill(label: action!.label, onTap: action!.onTap),
        ],
      ],
    ),
  );

  Widget _badge() {
    switch (kind) {
      case StageTileKind.done:
        return SizedBox(
          width: 25,
          height: 25,
          child: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.successA50,
                  shape: BoxShape.circle,
                ),
              ),
              Positioned(
                left: 6,
                top: 6,
                child: Container(
                  width: 13,
                  height: 13,
                  decoration: const BoxDecoration(
                    color: AppColors.successA50,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const Positioned(
                left: 7,
                top: 6,
                child: FigmaIcon(
                  '$_asset/done_check.svg',
                  width: 12,
                  height: 12,
                ),
              ),
            ],
          ),
        );
      case StageTileKind.rejected:
      case StageTileKind.withdrawn:
        return Container(
          width: 25,
          height: 25,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: kind == StageTileKind.rejected ? _badgeRed : _stepGrey,
            shape: BoxShape.circle,
          ),
          child: Icon(
            kind == StageTileKind.rejected
                ? Icons.close_rounded
                : Icons.remove_rounded,
            size: 15,
            color: Colors.white,
          ),
        );
      case StageTileKind.pending:
      case StageTileKind.next:
        final Widget glyph = switch (icon) {
          StageBadgeIcon.desktop => Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(1, -1, 1),
            child: const FigmaIcon(
              '$_asset/desktop.svg',
              width: 24,
              height: 24,
            ),
          ),
          StageBadgeIcon.file => const FigmaIcon(
            '$_asset/file_dock.svg',
            width: 24,
            height: 24,
            color: Colors.white,
          ),
          StageBadgeIcon.check => const FigmaIcon(
            '$_asset/done_check.svg',
            width: 12,
            height: 12,
          ),
        };
        return Container(
          width: 25,
          height: 25,
          decoration: const BoxDecoration(
            color: _badgeBlue,
            shape: BoxShape.circle,
          ),
          alignment: icon == StageBadgeIcon.desktop
              ? AlignmentDirectional.topStart
              : Alignment.center,
          padding: icon == StageBadgeIcon.desktop
              ? const EdgeInsetsDirectional.only(start: 1)
              : EdgeInsets.zero,
          child: glyph,
        );
    }
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onTap == null ? 0.5 : 1,
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    ),
  );
}
