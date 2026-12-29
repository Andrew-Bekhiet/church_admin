import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/recording_analytics_provider.dart';
import 'fake_auth_repository.dart';
import 'fake_home_daily_data_repository.dart';
import 'fake_local_auth_service.dart';
import 'home_database_fixture.dart';
import 'in_memory_user_preferences_service.dart';
import 'recording_user_persistence_service.dart';

class HomeCubitFixture {
  final InMemoryUserPreferencesService preferences;
  final FakeHomeDailyDataRepository dailyData;
  final HomeDatabaseFixture database;
  final Stream<User?> userDataStream;
  final FakeAuthRepository authRepository = FakeAuthRepository();
  final FakeLocalAuthService localAuthService = FakeLocalAuthService();
  final RecordingAnalyticsProvider analytics = RecordingAnalyticsProvider();

  /// How many queued notebook marks the Core would not take at sign-out.
  int lostNotebookMarks = 0;

  HomeCubitFixture({
    HomeMode? lastHomeMode = HomeMode.sundaySchool,
    FakeHomeDailyDataRepository? dailyData,
    HomeDatabaseFixture? database,
    Stream<User?>? userDataStream,
  }) : preferences = InMemoryUserPreferencesService(
         lastHomeMode: lastHomeMode,
       ),
       dailyData = dailyData ?? FakeHomeDailyDataRepository(),
       database = database ?? HomeDatabaseFixture(),
       userDataStream = userDataStream ?? Stream.value(null);

  HomeCubit buildCubit() => HomeCubit(
    userPreferencesService: preferences,
    homeDailyDataRepository: dailyData,
    databaseService: database.service,
    userDataStream: userDataStream,
    authRepository: authRepository,
    localAuthService: localAuthService,
    userPersistenceService: RecordingUserPersistenceService(),
    analyticsService: AnalyticsService([analytics], FakeLoggingService()),
    notebookMarksLostAtSignOut: () => lostNotebookMarks,
  );
}
