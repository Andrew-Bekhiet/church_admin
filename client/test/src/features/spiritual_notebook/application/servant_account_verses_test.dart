import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_account_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_account_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_reminder.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  group("The names of a servant's verses reminders", () {
    late MockCoreNotebookApi notebookApi;
    late MockSpiritualNotebookBootstrapCubit bootstrap;

    const profile = CoreProfile(
      id: 'profile-1',
      displayName: 'مينا',
      role: CoreProfileRole.self,
      features: {},
      pinProtected: false,
    );
    const reminder = ItemReminder(
      key: 'v_0a0b0c0d',
      enabled: true,
      time: '07:00',
      defaultTime: '07:00',
    );
    const failure = CoreNetworkException(message: 'Offline');

    RuleView ruleNaming(String book) => RuleView(
      source: RuleSource.own,
      setByKind: 'account',
      offeredItems: const [],
      weekdays: [
        RuleWeekday(
          weekday: 0,
          items: [
            RuleItem(
              key: reminder.key,
              type: CoreItemType.check,
              target: 1,
              core: false,
              title: 'آيات',
              verses: SplitVerses(
                book: 'MAT',
                bookName: book,
                chapter: 5,
                perDay: 4,
              ),
            ),
          ],
        ),
      ],
    );

    ServantAccountCubit buildCubit() =>
        ServantAccountCubit(notebookApi: notebookApi, bootstrap: bootstrap);

    String? nameShownIn(ServantAccountState state) =>
        (state as ServantAccountLoaded).itemReminders.single.name;

    setUp(() {
      notebookApi = MockCoreNotebookApi();
      bootstrap = MockSpiritualNotebookBootstrapCubit();
      whenListen(
        bootstrap,
        const Stream<SpiritualNotebookBootstrapState>.empty(),
        initialState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
          profile: profile,
        ),
      );
      when(
        () => notebookApi.getFollowers(profile.id),
      ).thenAnswer((_) async => const []);
      when(() => notebookApi.getInbox(profile.id)).thenAnswer(
        (_) async => const InboxPage(items: [], unreadCount: 0),
      );
      when(
        () => notebookApi.getNotificationPrefs(profile.id),
      ).thenAnswer((_) async => const []);
      when(
        () => notebookApi.getItemReminders(profile.id),
      ).thenAnswer((_) async => const [reminder]);
    });

    blocTest<ServantAccountCubit, ServantAccountState>(
      'are the verses his rule holds',
      setUp: () => when(
        () => notebookApi.getRule(profile.id),
      ).thenAnswer((_) async => ruleNaming('إنجيل متى')),
      build: buildCubit,
      act: (_) => pumpEventQueue(),
      verify: (cubit) => expect(nameShownIn(cubit.state), 'إنجيل متى ٥'),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'are left out when the rule cannot be read, and the account still shows',
      setUp: () => when(
        () => notebookApi.getRule(profile.id),
      ).thenThrow(failure),
      build: buildCubit,
      act: (_) => pumpEventQueue(),
      verify: (cubit) => expect(nameShownIn(cubit.state), isNull),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'that cannot be read from the rule tell the servant nothing',
      setUp: () => when(
        () => notebookApi.getRule(profile.id),
      ).thenThrow(failure),
      build: buildCubit,
      act: (_) => pumpEventQueue(),
      verify: (cubit) =>
          expect(cubit.state, isNot(isA<ServantAccountNotified>())),
    );

    late Completer<RuleView> lateRule;

    blocTest<ServantAccountCubit, ServantAccountState>(
      'are not taken back by a rule that answers after a later load',
      setUp: () {
        lateRule = Completer();
        final answers = [
          lateRule.future,
          Future.value(ruleNaming('إنجيل يوحنا')),
        ];
        when(
          () => notebookApi.getRule(profile.id),
        ).thenAnswer((_) => answers.removeAt(0));
      },
      build: buildCubit,
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.load();
        lateRule.complete(ruleNaming('إنجيل متى'));
        await pumpEventQueue();
      },
      verify: (cubit) => expect(nameShownIn(cubit.state), 'إنجيل يوحنا ٥'),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'of verses by day are those of the earliest date, whatever its weekday',
      setUp: () {
        RuleWeekday on(int weekday, String date, int chapter) => RuleWeekday(
          weekday: weekday,
          items: [
            RuleItem(
              key: reminder.key,
              type: CoreItemType.check,
              target: 1,
              core: false,
              title: 'آيات',
              verses: DatedVerses(
                days: [
                  DatedPassage(
                    date: date,
                    book: 'MAT',
                    bookName: 'إنجيل متى',
                    chapter: chapter,
                    fromVerse: 1,
                    toVerse: 2,
                  ),
                ],
              ),
            ),
          ],
        );

        when(() => notebookApi.getRule(profile.id)).thenAnswer(
          (_) async => RuleView(
            source: RuleSource.own,
            setByKind: 'account',
            offeredItems: const [],
            weekdays: [on(0, '2027-01-03', 9), on(4, '2026-12-31', 5)],
          ),
        );
      },
      build: buildCubit,
      act: (_) => pumpEventQueue(),
      verify: (cubit) => expect(nameShownIn(cubit.state), 'إنجيل متى ٥'),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'arriving after a switch leave the reminder as it was switched',
      setUp: () {
        lateRule = Completer();
        when(
          () => notebookApi.getRule(profile.id),
        ).thenAnswer((_) => lateRule.future);
        when(
          () => notebookApi.updateItemReminders(
            profileId: profile.id,
            opId: any(named: 'opId'),
            items: any(named: 'items'),
          ),
        ).thenAnswer(
          (_) async => const [
            ItemReminder(key: 'v_0a0b0c0d', enabled: false, time: '07:00'),
          ],
        );
      },
      build: buildCubit,
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.setItemReminderEnabled(reminder, false);
        lateRule.complete(ruleNaming('إنجيل متى'));
        await pumpEventQueue();
      },
      verify: (cubit) => expect(
        [
          for (final shown
              in (cubit.state as ServantAccountLoaded).itemReminders)
            (shown.enabled, shown.name),
        ],
        [(false, 'إنجيل متى ٥')],
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'stay while a reload reads the rule again',
      setUp: () {
        final answers = [
          Future.value(ruleNaming('إنجيل متى')),
          Completer<RuleView>().future,
        ];
        when(
          () => notebookApi.getRule(profile.id),
        ).thenAnswer((_) => answers.removeAt(0));
      },
      build: buildCubit,
      act: (cubit) async {
        await pumpEventQueue();
        unawaited(cubit.load());
        await pumpEventQueue();
      },
      verify: (cubit) => expect(nameShownIn(cubit.state), 'إنجيل متى ٥'),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'stay when the reminder is switched off',
      setUp: () {
        when(
          () => notebookApi.getRule(profile.id),
        ).thenAnswer((_) async => ruleNaming('إنجيل متى'));
        when(
          () => notebookApi.updateItemReminders(
            profileId: profile.id,
            opId: any(named: 'opId'),
            items: any(named: 'items'),
          ),
        ).thenAnswer(
          (_) async => const [
            ItemReminder(key: 'v_0a0b0c0d', enabled: false, time: '07:00'),
          ],
        );
      },
      build: buildCubit,
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.setItemReminderEnabled(reminder, false);
      },
      verify: (cubit) => expect(
        [
          for (final shown
              in (cubit.state as ServantAccountLoaded).itemReminders)
            (shown.enabled, shown.name),
        ],
        [(false, 'إنجيل متى ٥')],
      ),
    );
  });
}
