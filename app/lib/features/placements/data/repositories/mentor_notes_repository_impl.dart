import '../../domain/entities/mentor_note.dart';
import '../../domain/repositories/mentor_notes_repository.dart';
import '../datasources/mentor_notes_local_data_source.dart';

class MentorNotesRepositoryImpl implements MentorNotesRepository {
  MentorNotesRepositoryImpl(this._local);

  final MentorNotesLocalDataSource _local;

  @override
  Map<String, MentorNote> getNotes() => _local.read();

  @override
  Future<void> saveNotes(Map<String, MentorNote> notes) => _local.write(notes);
}
