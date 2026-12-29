import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_own_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_items_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_day_strip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_provider_scope.dart';
import '../../support/fake_core_server.dart';
import '../../support/notebook_contrast.dart';
import '../../support/own_rule_screen_harness.dart';
import '../../support/own_rule_server.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  late OwnRuleScreenHarness harness;

  void install({
    bool isOn = true,
    Set<CoreFeature> features = const {
      CoreFeature.ownRule,
      CoreFeature.ruleQuestions,
    },
  }) {
    harness = OwnRuleScreenHarness()..install(isOn: isOn, features: features);
    harness.server
      ..reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule((_) => [OwnRuleReplies.visit()]),
      ])
      ..reply(OwnRuleReplies.rulePath, [
        OwnRuleReplies.rule((_) => [OwnRuleReplies.visit()]),
      ]);
  }

  setUp(install);

  tearDown(resetGlobalProviderContainer);

  Future<void> pumpScreen(WidgetTester tester) async {
    useTallView(tester);
    await SpiritualNotebookTestApp.pump(
      tester,
      const ServantOwnRuleScreen(
        profileId: OwnRuleReplies.profileId,
        displayName: 'مينا',
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder visitTiles() => find.byKey(RuleEntryTileKeys.nameFor('c_0a1b2c3d'));

  Finder underOwnItems(Finder finder) => find.descendant(
    of: find.byKey(OwnItemsSectionKeys.self),
    matching: finder,
  );

  group('ServantOwnRuleScreen with items of his own', () {
    testWidgets('they stand once, under «بنودي أنا»', (tester) async {
      await pumpScreen(tester);

      expect(visitTiles(), findsOneWidget);
      expect(underOwnItems(visitTiles()), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(OwnItemsSectionKeys.note)).data,
        'أبونا والمسؤولين بيشوفوا البنود والأسئلة اللي ضفتها، '
        'بس إجاباتك ليك لوحدك',
      );
    });

    testWidgets('on one day they are tagged in words said to him', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tester.tapKey(RuleDayStripKeys.dayFor(CoreWeekday.sunday));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<RuleTag>(
              find.descendant(
                of: find.byKey(ServantOwnRuleScreenKeys.dayView),
                matching: find.byKey(RuleEntryTileKeys.tagFor('c_0a1b2c3d')),
              ),
            )
            .label,
        'ضفته لنفسك',
      );
    });

    testWidgets('with none yet he is invited to add', (tester) async {
      harness.server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule((_) => []),
      ]);

      await pumpScreen(tester);

      expect(find.byKey(OwnItemsSectionKeys.empty), findsOneWidget);
    });

    testWidgets('while they cannot be read his rule keeps them', (
      tester,
    ) async {
      harness.server.reply(OwnRuleReplies.ownRulePath, [
        const FakeCoreReply.offline(),
      ]);

      await pumpScreen(tester);

      expect(find.byKey(OwnItemsSectionKeys.retry), findsOneWidget);
      expect(visitTiles(), findsOneWidget);
    });

    testWidgets('where they are not offered there is no section', (
      tester,
    ) async {
      harness.server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule((_) => [], available: false),
      ]);

      await pumpScreen(tester);

      expect(find.byKey(OwnItemsSectionKeys.self), findsNothing);
      expect(visitTiles(), findsOneWidget);
    });

    testWidgets('with the feature off nothing is asked', (tester) async {
      resetGlobalProviderContainer();
      install(isOn: false);

      await pumpScreen(tester);

      expect(find.byKey(OwnItemsSectionKeys.self), findsNothing);
      expect(find.byKey(OwnItemsSectionKeys.loading), findsNothing);
      expect(harness.ownRuleRequests, isEmpty);
      expect(visitTiles(), findsOneWidget);
    });

    testWidgets('without the feature for him nothing is asked', (
      tester,
    ) async {
      resetGlobalProviderContainer();
      install(features: {CoreFeature.ruleQuestions});

      await pumpScreen(tester);

      expect(find.byKey(OwnItemsSectionKeys.self), findsNothing);
      expect(harness.ownRuleRequests, isEmpty);
    });

    testWidgets('with questions off for him no question is offered', (
      tester,
    ) async {
      resetGlobalProviderContainer();
      install(features: {CoreFeature.ownRule});
      harness.server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule((_) => []),
      ]);

      await pumpScreen(tester);

      expect(
        tester.widget<Text>(find.byKey(OwnItemsSectionKeys.empty)).data,
        'ضيف لنفسك بند أو قراية فوق قانونك.',
      );
    });

    testWidgets('while they are read their place is held', (tester) async {
      final answer = Completer<FakeCoreReply>();
      harness.server.reply(OwnRuleReplies.ownRulePath, [answer.future]);
      useTallView(tester);
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantOwnRuleScreen(
          profileId: OwnRuleReplies.profileId,
          displayName: 'مينا',
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(OwnItemsSectionKeys.loading), findsOneWidget);
      answer.complete(const FakeCoreReply.offline());
      await tester.pumpAndSettle();
    });

    testWidgets('a failed reading can be tried again from his rule', (
      tester,
    ) async {
      harness.server.reply(OwnRuleReplies.ownRulePath, [
        const FakeCoreReply.offline(),
        OwnRuleReplies.ownRule((_) => [OwnRuleReplies.visit()]),
      ]);
      await pumpScreen(tester);

      await tester.tapKey(OwnItemsSectionKeys.retry);

      expect(find.byKey(OwnItemsSectionKeys.self), findsOneWidget);
    });

    testWidgets('a day of his rule still has them', (tester) async {
      await pumpScreen(tester);

      await tester.tapKey(RuleDayStripKeys.dayFor(CoreWeekday.tuesday));

      expect(underOwnItems(visitTiles()), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(ServantOwnRuleScreenKeys.dayView),
          matching: visitTiles(),
        ),
        findsOneWidget,
      );
    });

    for (final dark in [false, true]) {
      testWidgets('it reads at 320 wide and text 2, dark: $dark', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 2400);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await SpiritualNotebookTestApp.pump(
          tester,
          const ServantOwnRuleScreen(
            profileId: OwnRuleReplies.profileId,
            displayName: 'مينا',
          ),
          theme: NotebookContrast.appTheme(dark: dark),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(OwnItemsSectionKeys.note),
          300,
          scrollable: find.byType(Scrollable).first,
        );

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    }

    testWidgets('a tap on an item opens the editor on it', (tester) async {
      useTallView(tester);
      final router = KaiselRouterConfig<AppRoute>(
        initial: const ServantOwnRuleRoute(
          profileId: OwnRuleReplies.profileId,
          displayName: 'مينا',
        ),
        builder: (context, route) => switch (route) {
          ServantOwnRuleRoute() => const ServantOwnRuleScreen(
            profileId: OwnRuleReplies.profileId,
            displayName: 'مينا',
          ),
          _ => const Scaffold(),
        },
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp.router(routerConfig: router),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(underOwnItems(visitTiles()));
      await tester.pumpAndSettle();

      expect(
        router.router.stack.last,
        const OwnItemsRoute(
          profileId: OwnRuleReplies.profileId,
          itemKey: 'c_0a1b2c3d',
        ),
      );
    });

    testWidgets('with questions off a tap on his question opens nothing', (
      tester,
    ) async {
      resetGlobalProviderContainer();
      install(features: {CoreFeature.ownRule});
      harness.server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule(
          (_) => [
            {
              'key': 'q_44444444',
              'type': 'check',
              'target': 1,
              'title': 'اتعلمت إيه؟',
              'question': {
                'text': 'اتعلمت إيه؟',
                'answer_kind': 'text',
                'visibility': 'private',
                'counts_in_points': false,
              },
              'source': {'kind': 'own'},
            },
          ],
        ),
      ]);
      useTallView(tester);
      final router = KaiselRouterConfig<AppRoute>(
        initial: const ServantOwnRuleRoute(
          profileId: OwnRuleReplies.profileId,
          displayName: 'مينا',
        ),
        builder: (context, route) => switch (route) {
          ServantOwnRuleRoute() => const ServantOwnRuleScreen(
            profileId: OwnRuleReplies.profileId,
            displayName: 'مينا',
          ),
          _ => const Scaffold(),
        },
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp.router(routerConfig: router),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        underOwnItems(
          find.byKey(RuleQuestionCardKeys.textFor('q_44444444')),
        ),
      );
      await tester.pumpAndSettle();

      expect(router.router.stack, hasLength(1));
    });

    testWidgets('a second tap opens one editor, and it reads again after', (
      tester,
    ) async {
      useTallView(tester);
      final router = KaiselRouterConfig<AppRoute>(
        initial: const ServantOwnRuleRoute(
          profileId: OwnRuleReplies.profileId,
          displayName: 'مينا',
        ),
        builder: (context, route) => switch (route) {
          ServantOwnRuleRoute() => const ServantOwnRuleScreen(
            profileId: OwnRuleReplies.profileId,
            displayName: 'مينا',
          ),
          _ => const Scaffold(),
        },
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp.router(routerConfig: router),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(OwnItemsSectionKeys.add));
      await tester.tap(find.byKey(OwnItemsSectionKeys.add));
      await tester.pumpAndSettle();

      expect(router.router.stack, hasLength(2));
      expect(
        router.router.stack.last,
        const OwnItemsRoute(profileId: OwnRuleReplies.profileId),
      );

      unawaited(router.router.pop());
      await tester.pumpAndSettle();

      expect(harness.ownRuleRequests, ['GET', 'GET']);
      expect(harness.server.requestsTo(OwnRuleReplies.rulePath), hasLength(2));
    });
  });
}
