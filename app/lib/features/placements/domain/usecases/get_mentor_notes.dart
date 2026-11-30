import '../entities/mentor_note.dart';
import '../repositories/mentor_notes_repository.dart';

class GetMentorNotes {
  const GetMentorNotes(this._repository);

  final MentorNotesRepository _repository;

  Map<String, MentorNote> call() => _repository.getNotes();
}
