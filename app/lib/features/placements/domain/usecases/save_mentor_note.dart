import '../entities/mentor_note.dart';
import '../repositories/mentor_notes_repository.dart';

/// Sets the note of one placement, persists all notes and returns the new
/// map. Persisting is fire-and-forget (an on-device write).
class SaveMentorNote {
  const SaveMentorNote(this._repository);

  final MentorNotesRepository _repository;

  Map<String, MentorNote> call(
    Map<String, MentorNote> notes,
    String placementId,
    String text,
  ) {
    final next = {...notes, placementId: MentorNote(text, DateTime.now())};
    _repository.saveNotes(next);
    return next;
  }
}
