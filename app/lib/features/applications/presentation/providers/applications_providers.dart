import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/applications_di.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/interview.dart';
import '../../domain/entities/offer.dart';

/// The student's applications, newest first.
final myApplicationsProvider = FutureProvider.autoDispose<List<Application>>(
  (ref) => ref.watch(getMyApplicationsProvider)(),
);

/// No GET /api/applications/:id exists — resolve from the "mine" list.
final applicationProvider = FutureProvider.autoDispose
    .family<Application, String>((ref, id) async {
      final list = await ref.watch(myApplicationsProvider.future);
      return list.firstWhere(
        (a) => a.id == id,
        orElse: () => throw StateError('Application not found'),
      );
    });

final myOffersProvider = FutureProvider.autoDispose<List<Offer>>(
  (ref) => ref.watch(getMyOffersProvider)(),
);

final myInterviewsProvider = FutureProvider.autoDispose<List<Interview>>(
  (ref) => ref.watch(getInterviewsProvider)(),
);
