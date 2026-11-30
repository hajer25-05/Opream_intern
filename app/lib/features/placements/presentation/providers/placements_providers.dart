import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/placements_di.dart';
import '../../domain/entities/mentor_note.dart';
import '../../domain/entities/placement.dart';

/// The mentor's placements. The backend scopes `/api/placements` etc. to the
/// signed-in mentor.
final mentorPlacementsProvider = FutureProvider.autoDispose<List<Placement>>(
  (ref) => ref.watch(getMentorPlacementsProvider)(),
);

final placementProvider = FutureProvider.autoDispose.family<Placement, String>((
  ref,
  id,
) async {
  try {
    return await ref.watch(getPlacementProvider)(id);
  } catch (_) {
    // Fall back to the list entry (e.g. if the detail endpoint is restricted).
    final list = await ref.watch(mentorPlacementsProvider.future);
    return list.firstWhere((p) => p.id == id);
  }
});

/// Private mentor notes per placement. Stored on-device only — the API has
/// no mentor-notes endpoint.
class MentorNotesController extends Notifier<Map<String, MentorNote>> {
  @override
  Map<String, MentorNote> build() => ref.read(getMentorNotesProvider)();

  void save(String placementId, String text) {
    state = ref.read(saveMentorNoteProvider)(state, placementId, text);
  }
}

final mentorNotesProvider =
    NotifierProvider<MentorNotesController, Map<String, MentorNote>>(
      MentorNotesController.new,
    );
