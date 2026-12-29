import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_mark_queue.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_marks_at_sign_out.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/queued_mark.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fakes/fake_logging_service.dart';

class _MockCoreSessionManager extends Mock implements CoreSessionManager {}

class _MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

class _MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

/// The Khen Etfi Core as the home reaches it: the real session and bootstrap
/// cubits over a Core that answers what a test sets before the harness
/// pumps. By default the Core gives a session and holds nothing for the
/// user: no notebook, no class, no request.
///
/// A test that shows the home also overrides [connectivityServiceProvider]
/// with [network], which the session and the notebook card follow.
class HomeCoreFixture {
  static const CoreProfile notebookProfile = CoreProfile(
    id: 'profile-1',
    displayName: 'مينا',
    role: CoreProfileRole.self,
    features: {CoreFeature.notebook},
    pinProtected: false,
  );
  static const CoreCohort myClass = CoreCohort(
    id: 'cohort-1',
    ref: 'grp:class-1',
    name: 'ثالثة ثانوي بنين',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  static const CoreCohort servantsCohort = CoreCohort(
    id: 'cohort-servants',
    ref: 'svc:service-1:servants',
    name: 'خدام ثانوي',
    kind: CoreCohortKind.servants,
    deleted: false,
  );

  /// A Church Admin user the sync makes a servant in the Core (he reads all
  /// data): the home reaches the Core for him.
  static final User servant = User(
    uid: 'uid-servant',
    name: 'مينا',
    person: Person(id: 'person-servant', name: 'مينا'),
    permissions: const PermissionsSet.fromSet({
      UserPermission.approved,
      UserPermission.readAllData,
    }),
  );

  /// [servant] as the priest: the whole church's data and its users.
  static final User priest = User(
    uid: servant.uid,
    name: servant.name,
    person: servant.person,
    permissions: const PermissionsSet.fromSet({
      UserPermission.approved,
      UserPermission.readAllData,
      UserPermission.writeAllData,
      UserPermission.manageAllUsers,
    }),
  );

  /// باكر and الكتاب done, النوم not yet: two of three drops.
  static final DayView twoDropsDay = dayWith(sleepDone: false);

  static final CoreSessionTokens _tokens = CoreSessionTokens(
    accessToken: 'access-1',
    refreshToken: 'refresh-1',
    expiresAt: DateTime.utc(2026, 12, 7, 12),
    accountId: 'account-1',
    firebaseUid: 'uid-servant',
  );

  /// A day of the servant program with its three drops, the last one done
  /// or not, after a streak of [streak] days.
  static DayView dayWith({required bool sleepDone, int streak = 3}) => DayView(
    day: '2026-07-01',
    editable: true,
    complete: sleepDone,
    items: [
      for (final (key, done) in [
        ('prayer_prime', true),
        ('bible', true),
        ('prayer_compline', sleepDone),
      ])
        DayItem(
          key: key,
          type: CoreItemType.check,
          target: 1,
          value: done ? 1 : 0,
          core: true,
        ),
    ],
    progress: ProgressSnapshot.fromJson({
      'streak': streak,
      'tree': const {
        'stage': 1,
        'shape': 'seed',
        'thirst': {'level': 0, 'state': 'watered'},
      },
    }),
  );

  final _MockCoreSessionManager _sessionManager = _MockCoreSessionManager();
  final _MockCoreNotebookApi _notebookApi = _MockCoreNotebookApi();
  final _MockCoreSupervisionApi _supervisionApi = _MockCoreSupervisionApi();
  final StreamController<CoreForbiddenException> _forbidden =
      StreamController<CoreForbiddenException>.broadcast();

  /// The servant's own profile in the Core; null when it has none for him.
  CoreProfile? profile;
  List<CoreCohort> cohorts = const [];

  /// What the Core answers for today, read at each load.
  DayView today = twoDropsDay;

  /// Today's answer when a test gives it itself, instead of [today].
  Completer<DayView>? todayAnswer;

  /// What the Core answers for a class's summary: two members, one done
  /// today, the other's tree thirsty.
  CohortSummary classSummary = CohortSummary.fromJson(const {
    'cohort_id': 'cohort-1',
    'day': '2026-07-01',
    'items': [
      {'person_ref': 'person-1', 'linked': true, 'marked_today': true},
      {
        'person_ref': 'person-2',
        'linked': true,
        'tree': {'stage': 2, 'thirst_level': 2},
        'tree_thirst_state': 'thirsty',
      },
    ],
  });

  /// Why the Core gives no session; null when it gives one.
  CoreApiException? sessionFailure;

  /// Why the servant's profile does not load; null when it does.
  CoreApiException? profileFailure;

  /// Whether the Core never answers the session at all.
  bool neverAnswers = false;

  /// Why the class's summary does not load; null when it does.
  CoreApiException? classSummaryFailure;

  /// Whether the Core never answers the class's summary.
  bool classSummaryNeverAnswers = false;

  /// The class summaries a test answers itself, by cohort id; any other
  /// class's summary answers as set above.
  final Map<String, Completer<CohortSummary>> classSummaryAnswers = {};

  /// Why the Core takes no mark sent from the offline queue; null when it
  /// takes them.
  CoreApiException? markFailure;

  /// Whether the phone has a network.
  final BehaviorSubject<bool> network = BehaviorSubject.seeded(true);

  late final OfflineMarkQueue _offlineMarkQueue;
  late final OfflineMarksAtSignOut _marksAtSignOut;

  /// The overrides that put this Core behind the home.
  List<Override> install() {
    SharedPreferences.setMockInitialValues({});
    _stubSession();
    _stubNotebook();
    when(_supervisionApi.getCohorts).thenAnswer((_) async => cohorts);
    when(() => _supervisionApi.getCohortSummary(any())).thenAnswer((
      invocation,
    ) {
      final cohortId = invocation.positionalArguments.single;
      if (classSummaryAnswers[cohortId] case final answer?) {
        return answer.future;
      }
      if (classSummaryNeverAnswers) return Completer<CohortSummary>().future;
      if (classSummaryFailure case final failure?) return Future.error(failure);

      return Future.value(classSummary);
    });
    when(_supervisionApi.getLibraryBooks).thenAnswer((_) async => const []);
    when(
      () => _supervisionApi.getLinkRequests(any()),
    ).thenAnswer((_) async => const []);
    when(
      () => _supervisionApi.getEditRequests(any()),
    ).thenAnswer((_) async => const []);

    final offlineMarkQueue = _offlineMarkQueue = OfflineMarkQueue();
    final marksAtSignOut = _marksAtSignOut = OfflineMarksAtSignOut(
      offlineMarkQueue: offlineMarkQueue,
      notebookApi: _notebookApi,
      loggingService: FakeLoggingService(),
    );
    final session = CoreSessionCubit(
      sessionManager: _sessionManager,
      connectivity: network.stream,
    );
    final bootstrap = SpiritualNotebookBootstrapCubit(
      notebookApi: _notebookApi,
      supervisionApi: _supervisionApi,
      forbiddenResponses: _forbidden.stream,
      currentRole: () => CoreUserRole.of(servant),
    );
    addTearDown(() async {
      await session.close();
      await bootstrap.close();
      await _forbidden.close();
      await network.close();
    });

    return [
      coreSessionCubitProvider.overrideWithValue(session),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      coreNotebookApiProvider.overrideWithValue(_notebookApi),
      coreSupervisionApiProvider.overrideWithValue(_supervisionApi),
      offlineMarkQueueProvider.overrideWithValue(offlineMarkQueue),
      offlineMarksAtSignOutProvider.overrideWithValue(marksAtSignOut),
    ];
  }

  /// The phone loses its network, then finds it again.
  void reconnect() {
    network
      ..add(false)
      ..add(true);
  }

  /// Sends the marks kept offline, as the auth repository does before every
  /// sign-out.
  Future<void> sendMarksAtSignOut() => _marksAtSignOut.sendThenForget();

  /// Keeps [count] marks of today waiting for the network, as marks made
  /// offline wait.
  Future<void> queueOfflineMarks(int count) async {
    for (var index = 0; index < count; index++) {
      await _offlineMarkQueue.enqueue(_markOfToday('item-$index'));
    }
  }

  QueuedMark _markOfToday(String item) => QueuedMark(
    opId: 'op-$item',
    profileId: notebookProfile.id,
    day: today.day,
    item: item,
    value: 1,
    createdAt: DateTime.utc(2026, 7, 1, 8),
  );

  /// The Core refuses a request (403 `forbidden`), as it does once an
  /// assignment or a feature is taken away: the servant's profile reloads.
  void refuseARequest() =>
      _forbidden.add(const CoreForbiddenException(message: 'Forbidden'));

  void _stubSession() {
    when(
      () => _sessionManager.sessionLost,
    ).thenAnswer((_) => const Stream.empty());
    when(_sessionManager.restoreOrEndStoredSession).thenAnswer((_) {
      if (neverAnswers) return Completer<CoreSessionTokens?>().future;

      return Future.value(sessionFailure == null ? _tokens : null);
    });
    when(
      () => _sessionManager.exchange(
        forceRefresh: any(named: 'forceRefresh'),
      ),
    ).thenAnswer((_) async {
      if (sessionFailure case final failure?) throw failure;

      return _tokens;
    });
  }

  void _stubNotebook() {
    when(_notebookApi.getProfiles).thenAnswer((_) async {
      if (profileFailure case final failure?) throw failure;

      return [?profile];
    });
    when(
      () => _notebookApi.getDay(any(), any()),
    ).thenAnswer((_) async => todayAnswer?.future ?? today);
    when(
      () => _notebookApi.getDayRange(
        any(),
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => const []);
    registerFallbackValue(_markOfToday('any'));
    when(() => _notebookApi.sendQueuedMark(any())).thenAnswer((_) async {
      if (markFailure case final failure?) throw failure;

      return today;
    });
    when(() => _notebookApi.getMedals(any())).thenAnswer(
      (_) async => const MedalCollection(earned: [], locked: []),
    );
  }
}
