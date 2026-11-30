import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'reports_tokens.dart';

class ReportCycleCard extends StatelessWidget {
  const ReportCycleCard({
    super.key,
    required this.title,
    required this.showDot,
    required this.exporting,
    required this.onPick,
    required this.onDownload,
  });

  final String title;
  final bool showDot;
  final bool exporting;
  final VoidCallback onPick;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Container(
      height: 58,
      decoration: kRpCard,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: 'Change academic cycle',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onPick,
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: kRpPrimaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const FigmaIcon(
                        '$kRpAsset/calendar.svg',
                        width: 15,
                        height: 16.667,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ACADEMIC CYCLE',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: rpText(
                              11,
                              FontWeight.w500,
                              kRpOnSurfaceVariant,
                              lh: 14,
                              ls: 0.3,
                            ),
                          ),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: rpText(
                                    14,
                                    FontWeight.w600,
                                    kRpOnSurface,
                                    lh: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const FigmaIcon(
                                '$kRpAsset/chevron_down.svg',
                                width: 9,
                                height: 5.55,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Download reports',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onDownload,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 36,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: kRpPrimaryContainerAlt,
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      boxShadow: kRpShadow,
                    ),
                    child: exporting
                        ? const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: kRpDownloadInk,
                            ),
                          )
                        : const FigmaIcon(
                            '$kRpAsset/download.svg',
                            width: 12,
                            height: 12,
                          ),
                  ),
                  if (showDot)
                    PositionedDirectional(
                      top: -4,
                      end: -4,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: kRpDot,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
