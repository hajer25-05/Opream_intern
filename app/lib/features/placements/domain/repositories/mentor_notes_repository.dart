import '../entities/mentor_note.dart';

/// On-device mentor notes, keyed by placement id.
abstract interface class MentorNotesRepository {
  Map<String, MentorNote> getNotes();

  Future<void> saveNotes(Map<String, MentorNote> notes);
}
