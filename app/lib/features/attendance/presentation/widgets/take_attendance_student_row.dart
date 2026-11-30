import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../domain/entities/attendance_roster_entry.dart';
import 'take_attendance_tokens.dart';
import 'take_attendance_small_button.dart';

class TakeAttendanceStudentRow extends StatelessWidget {
  const TakeAttendanceStudentRow({
    super.key,
    required this.entry,
    required this.mark,
    required this.edited,
    required this.enabled,
    required this.deciding,
    required this.onToggle,
    required this.onChip,
    required this.onAccept,
    required this.onReject,
    this.error,
  });

  final AttendanceRosterEntry entry;
  final AttendanceMark mark;
  final bool edited;
  final bool enabled;
  final bool deciding;
  final String? error;
  final ValueChanged<bool> onToggle;
  final VoidCallback onChip;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final s = entry.student;
    final sub = s.department ?? s.level ?? s.universityId ?? '';
    final avatar = entry.gender.toLowerCase().startsWith('f')
        ? taFemaleAvatar
        : taMaleAvatar;
    final border = error != null
        ? taDanger
        : (edited ? AppColors.primary : taCardBorder);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        decoration: taCardDecoration(border: border),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 6, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppAvatar(
                  url: s.avatarUrl,
                  initials: s.initials,
                  size: 48,
                  placeholderAsset: avatar,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: taText(16, FontWeight.w600, taInk),
                      ),
                      if (sub.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: taText(13, FontWeight.w400, taMuted),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _StatusChip(
                            mark: mark,
                            onTap: enabled && entry.canMark ? onChip : null,
                          ),
                          if (!entry.canMark)
                            Text(
                              'Not linked to a student account',
                              style: taText(12, FontWeight.w500, taMuted),
                            )
                          else if (edited)
                            Text(
                              'Unsaved',
                              style: taText(
                                12,
                                FontWeight.w600,
                                AppColors.primary,
                              ),
                            )
                          else if (entry.checkInAt != null)
                            Text(
                              'Checked in ${DateFormat('hh:mm a').format(entry.checkInAt!)}',
                              style: taText(12, FontWeight.w500, taMuted),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Checkbox(
                  value: mark == AttendanceMark.present,
                  onChanged: enabled && entry.canMark
                      ? (v) => onToggle(v ?? false)
                      : null,
                  activeColor: AppColors.primary,
                  side: const BorderSide(color: taOutline, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ],
            ),
            if (entry.excusePending) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  decoration: BoxDecoration(
                    color: taGrey3,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.outlined_flag_rounded,
                            size: 16,
                            color: taDanger,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'EXCUSE REQUEST',
                            style: taText(
                              12,
                              FontWeight.w600,
                              taMuted,
                              spacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        entry.excuseReason ?? 'No reason given.',
                        style: taText(
                          14,
                          FontWeight.w400,
                          taInk,
                          height: 20 / 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (deciding)
                            const Padding(
                              padding: EdgeInsets.all(6),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          else ...[
                            TakeAttendanceSmallButton(
                              label: 'Reject',
                              icon: Icons.close_rounded,
                              background: taGrey1,
                              foreground: taDanger,
                              onTap: enabled ? onReject : null,
                            ),
                            const SizedBox(width: 8),
                            TakeAttendanceSmallButton(
                              label: 'Accept',
                              icon: Icons.check_rounded,
                              background: AppColors.primary,
                              foreground: Colors.white,
                              onTap: enabled ? onAccept : null,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (error != null) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 16,
                    color: taDanger,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      error!,
                      style: taText(
                        12,
                        FontWeight.w500,
                        taDanger,
                        height: 16 / 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.mark, this.onTap});

  final AttendanceMark mark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = mark.palette;
    return Semantics(
      button: onTap != null,
      label: 'Status: ${mark.label}. Tap to change.',
      child: Material(
        color: p.bg,
        shape: StadiumBorder(
          side: p.border == null
              ? BorderSide.none
              : BorderSide(color: p.border!),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 10,
              end: 6,
              top: 4,
              bottom: 4,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: p.dot,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  mark.label,
                  style: taText(12, FontWeight.w600, p.fg, height: 1.2),
                ),
                const SizedBox(width: 2),
                Icon(Icons.expand_more_rounded, size: 16, color: p.fg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
