import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/mentor_notes_local_data_source.dart';
import '../data/datasources/placements_remote_data_source.dart';
import '../data/repositories/mentor_notes_repository_impl.dart';
import '../data/repositories/placements_repository_impl.dart';
import '../domain/repositories/mentor_notes_repository.dart';
import '../domain/repositories/placements_repository.dart';
import '../domain/usecases/compute_evaluation.dart';
import '../domain/usecases/get_mentor_notes.dart';
import '../domain/usecases/get_mentor_placements.dart';
import '../domain/usecases/get_my_placements.dart';
import '../domain/usecases/get_placement.dart';
import '../domain/usecases/report_violation.dart';
import '../domain/usecases/save_mentor_note.dart';

final placementsRemoteDataSourceProvider = Provider(
  (ref) => PlacementsRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(jsonCacheProvider),
  ),
);

final mentorNotesLocalDataSourceProvider = Provider(
  (ref) => MentorNotesLocalDataSource(ref.watch(jsonCacheProvider)),
);

final placementsRepositoryProvider = Provider<PlacementsRepository>(
  (ref) =>
      PlacementsRepositoryImpl(ref.watch(placementsRemoteDataSourceProvider)),
);

final mentorNotesRepositoryProvider = Provider<MentorNotesRepository>(
  (ref) =>
      MentorNotesRepositoryImpl(ref.watch(mentorNotesLocalDataSourceProvider)),
);

final getMyPlacementsProvider = Provider(
  (ref) => GetMyPlacements(ref.watch(placementsRepositoryProvider)),
);
final getMentorPlacementsProvider = Provider(
  (ref) => GetMentorPlacements(ref.watch(placementsRepositoryProvider)),
);
final getPlacementProvider = Provider(
  (ref) => GetPlacement(ref.watch(placementsRepositoryProvider)),
);
final computeEvaluationProvider = Provider(
  (ref) => ComputeEvaluation(ref.watch(placementsRepositoryProvider)),
);
final reportViolationProvider = Provider(
  (ref) => ReportViolation(ref.watch(placementsRepositoryProvider)),
);
final getMentorNotesProvider = Provider(
  (ref) => GetMentorNotes(ref.watch(mentorNotesRepositoryProvider)),
);
final saveMentorNoteProvider = Provider(
  (ref) => SaveMentorNote(ref.watch(mentorNotesRepositoryProvider)),
);
