import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_mark_queue.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/queued_mark.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import 'mock_spiritual_notebook_bootstrap_cubit.dart';

export 'mock_spiritual_notebook_bootstrap_cubit.dart';

/// The servant's notebook on 1 December 2026 in Cairo, with one item to
/// mark: «صلاة باكر», a drop of the day's water.
class ServantNotebookCubitFixture {
  static const String day = '2026-12-01';

  /// [day], the Cairo day of [fixedNow].
  static const CairoDay today = CairoDay(year: 2026, month: 12, day: 1);
  static const CoreProfile profile = CoreProfile(
    id: 'profile-1',
    displayName: 'مينا',
    role: CoreProfileRole.self,
    features: {CoreFeature.notebook},
    pinProtected: false,
  );
  static const DayItem prime = DayItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    value: 0,
    core: true,
  );

  /// «صلاة الساعة الثالثة», done or not, besides the water.
  static const DayItem terce = DayItem(
    key: 'prayer_terce',
    type: CoreItemType.check,
    target: 1,
    value: 0,
    core: false,
  );
  static const CoreServerException serverError = CoreServerException(
    code: 'internal_error',
    message: 'Down',
    statusCode: 500,
  );

  /// 9:00 UTC is 11:00 in Cairo: the same day.
  static final DateTime fixedNow = DateTime.utc(2026, 12, 1, 9);
  static final ProgressSnapshot progress = ProgressSnapshot.fromJson(const {});

  /// The day as it loads: «صلاة باكر» not marked.
  static final DayView initialDay = DayView(
    day: day,
    editable: true,
    complete: false,
    items: const [prime],
    progress: progress,
  );

  /// The day once «صلاة باكر» is ticked, before the Core answers.
  static final DayView tickedDay = DayView(
    day: day,
    editable: true,
    complete: false,
    items: [prime.copyWith(value: 1)],
    progress: progress,
  );

  /// The Core's answer to ticking «صلاة باكر».
  static final DayView serverDay = DayView(
    day: day,
    editable: true,
    complete: true,
    items: tickedDay.items,
    progress: progress,
  );

  /// The day with «صلاة باكر» and «صلاة الساعة الثالثة», as the Core
  /// holds it.
  static DayView bothItemsDay({
    int primeValue = 0,
    int terceValue = 0,
    bool complete = false,
  }) => DayView(
    day: day,
    editable: true,
    complete: complete,
    items: [
      prime.copyWith(value: primeValue),
      terce.copyWith(value: terceValue),
    ],
    progress: progress,
  );

  static void registerFallbacks() => registerFallbackValue(
    QueuedMark(
      opId: 'fallback',
      profileId: 'fallback',
      day: '2000-01-01',
      item: 'fallback',
      value: 0,
      createdAt: DateTime.utc(2000),
    ),
  );

  final MockCoreNotebookApi notebookApi = MockCoreNotebookApi();
  final MockSpiritualNotebookBootstrapCubit bootstrap =
      MockSpiritualNotebookBootstrapCubit();
  final OfflineMarkQueue offlineQueue = OfflineMarkQueue();
  final StreamController<bool> connectivity =
      StreamController<bool>.broadcast();

  /// spiritual_notebook_beta, for the cubits built from here on.
  bool isBeta = true;

  /// Today loads for [profile], with nothing queued and an empty week.
  void stubLoading() {
    SharedPreferences.setMockInitialValues({});
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [],
        profile: profile,
      ),
    );
    when(
      () => bootstrap.load(force: any(named: 'force')),
    ).thenAnswer((_) async {});
    when(
      () => notebookApi.getDay(profile.id, day),
    ).thenAnswer((_) async => initialDay);
    when(
      () => notebookApi.getDayRange(
        profile.id,
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => const []);
    when(
      () => notebookApi.sendQueuedMark(any()),
    ).thenAnswer((_) async => serverDay);
  }

  QueuedMark queuedMark({required String opId, required int value}) =>
      QueuedMark(
        opId: opId,
        profileId: profile.id,
        day: day,
        item: prime.key,
        value: value,
        createdAt: fixedNow,
      );

  ServantNotebookCubit buildCubit() => withClock(
    Clock.fixed(fixedNow),
    () => ServantNotebookCubit(
      notebookApi: notebookApi,
      offlineQueue: offlineQueue,
      bootstrap: bootstrap,
      featureFlags: FakeFeatureFlagsRepo(isSpiritualNotebookBeta: isBeta),
      connectivity: connectivity.stream,
    ),
  );

  /// The Core's [answer] to setting [itemKey] (by default «صلاة باكر») to
  /// [value].
  void stubMark({
    required int value,
    required Future<DayView> Function() answer,
    String itemKey = 'prayer_prime',
  }) => when(
    () => notebookApi.markItem(
      profileId: profile.id,
      day: day,
      opId: any(named: 'opId'),
      item: itemKey,
      value: value,
    ),
  ).thenAnswer((_) => answer());

  /// Sets [itemKey] (by default «صلاة باكر») to [value] once the day has
  /// loaded.
  Future<void> mark(
    ServantNotebookCubit cubit,
    int value, {
    String itemKey = 'prayer_prime',
  }) async {
    await pumpEventQueue();
    await withClock(
      Clock.fixed(fixedNow),
      () => cubit.markItem(itemKey: itemKey, value: value),
    );
  }

  Future<void> dispose() => connectivity.close();
}

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}
