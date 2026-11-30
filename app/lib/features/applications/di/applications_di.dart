import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/applications_remote_data_source.dart';
import '../data/repositories/applications_repository_impl.dart';
import '../domain/repositories/applications_repository.dart';
import '../domain/usecases/accept_offer.dart';
import '../domain/usecases/confirm_interview.dart';
import '../domain/usecases/decline_offer.dart';
import '../domain/usecases/get_interviews.dart';
import '../domain/usecases/get_my_applications.dart';
import '../domain/usecases/get_my_offers.dart';
import '../domain/usecases/request_reschedule.dart';
import '../domain/usecases/withdraw_application.dart';

final applicationsRemoteDataSourceProvider = Provider(
  (ref) => ApplicationsRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(jsonCacheProvider),
  ),
);

final applicationsRepositoryProvider = Provider<ApplicationsRepository>(
  (ref) => ApplicationsRepositoryImpl(
    ref.watch(applicationsRemoteDataSourceProvider),
  ),
);

final getMyApplicationsProvider = Provider(
  (ref) => GetMyApplications(ref.watch(applicationsRepositoryProvider)),
);
final withdrawApplicationProvider = Provider(
  (ref) => WithdrawApplication(ref.watch(applicationsRepositoryProvider)),
);
final getMyOffersProvider = Provider(
  (ref) => GetMyOffers(ref.watch(applicationsRepositoryProvider)),
);
final acceptOfferProvider = Provider(
  (ref) => AcceptOffer(ref.watch(applicationsRepositoryProvider)),
);
final declineOfferProvider = Provider(
  (ref) => DeclineOffer(ref.watch(applicationsRepositoryProvider)),
);
final getInterviewsProvider = Provider(
  (ref) => GetInterviews(ref.watch(applicationsRepositoryProvider)),
);
final confirmInterviewProvider = Provider(
  (ref) => ConfirmInterview(ref.watch(applicationsRepositoryProvider)),
);
final requestRescheduleProvider = Provider(
  (ref) => RequestReschedule(ref.watch(applicationsRepositoryProvider)),
);
