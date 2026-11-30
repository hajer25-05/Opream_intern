import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/opportunity.dart';

enum InternshipChip { all, fullTime, partTime, remote }

enum InternshipSort { newest, oldest, title }

extension InternshipChipX on InternshipChip {
  String get label => switch (this) {
    InternshipChip.all => 'All',
    InternshipChip.fullTime => 'Full-time',
    InternshipChip.partTime => 'Part-time',
    InternshipChip.remote => 'Remote',
  };

  double get width => this == InternshipChip.all ? 43 : 75;
}

extension InternshipSortX on InternshipSort {
  String get label => switch (this) {
    InternshipSort.newest => 'Newest',
    InternshipSort.oldest => 'Oldest',
    InternshipSort.title => 'Title',
  };

  /// Makes clear that date sorts use the posting date, not the deadline shown
  /// on the cards.
  String? get hint => switch (this) {
    InternshipSort.newest => 'Most recently posted first',
    InternshipSort.oldest => 'Earliest posted first',
    InternshipSort.title => null,
  };
}

/// Filters by search query and chip, then sorts. Pure list logic.
List<Opportunity> applyInternshipFilters(
  List<Opportunity> all, {
  required String query,
  required InternshipChip chip,
  required InternshipSort sort,
}) {
  final filtered = <({int i, Opportunity o})>[];
  for (var i = 0; i < all.length; i++) {
    final o = all[i];
    if (query.isNotEmpty &&
        !o.title.toLowerCase().contains(query) &&
        !o.companyName.toLowerCase().contains(query)) {
      continue;
    }
    final emp = normKey(o.employmentType);
    final mode = normKey(o.workMode);
    final keep = switch (chip) {
      InternshipChip.all => true,
      InternshipChip.fullTime => emp.contains('fulltime'),
      InternshipChip.partTime => emp.contains('parttime'),
      InternshipChip.remote =>
        mode.contains('remote') || emp.contains('remote'),
    };
    if (keep) filtered.add((i: i, o: o));
  }
  int byDate(
    ({int i, Opportunity o}) a,
    ({int i, Opportunity o}) b, {
    required bool desc,
  }) {
    final da = a.o.displayDate, db = b.o.displayDate;
    if (da == null && db == null) return a.i.compareTo(b.i);
    if (da == null) return 1; // undated last
    if (db == null) return -1;
    final c = desc ? db.compareTo(da) : da.compareTo(db);
    return c != 0 ? c : a.i.compareTo(b.i);
  }

  filtered.sort(
    (a, b) => switch (sort) {
      InternshipSort.newest => byDate(a, b, desc: true),
      InternshipSort.oldest => byDate(a, b, desc: false),
      InternshipSort.title => () {
        final c = a.o.title.toLowerCase().compareTo(b.o.title.toLowerCase());
        return c != 0 ? c : a.i.compareTo(b.i);
      }(),
    },
  );
  return [for (final e in filtered) e.o];
}

/// Lowercase with everything but letters/digits removed ("Full_Time" -> "fulltime").
String normKey(String? s) =>
    (s ?? '').toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

/// Bottom sheet to pick the sort order; null when dismissed.
Future<InternshipSort?> showInternshipSortSheet(
  BuildContext context,
  InternshipSort current,
) {
  return showModalBottomSheet<InternshipSort>(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsetsDirectional.fromSTEB(24, 0, 24, 8),
            child: Text(
              'Sort by',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          for (final s in InternshipSort.values)
            ListTile(
              contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: 24,
              ),
              title: Text(
                s.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: s == current ? FontWeight.w600 : FontWeight.w400,
                  color: s == current
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
              subtitle: s.hint == null
                  ? null
                  : Text(
                      s.hint!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
              trailing: s == current
                  ? const Icon(Icons.check_rounded, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(ctx).pop(s),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
