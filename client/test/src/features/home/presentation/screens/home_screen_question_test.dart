import 'package:church_admin/src/features/home/presentation/widgets/home_notebook_today_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/day_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_water_today.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../utils.dart';
import '../../support/home_core_fixture.dart';
import '../../support/home_screen_harness.dart';

void main() {
  tearDown(defaultTearDown);

  testWidgets(
    'the home of a day with a question shows no question and the same drops',
    (
      tester,
    ) async {
      final plain = HomeCoreFixture.dayWith(sleepDone: false);
      final asked = DayView(
        day: plain.day,
        editable: plain.editable,
        complete: plain.complete,
        progress: plain.progress,
        items: [
          ...plain.items,
          const DayItem(
            key: 'q_00000001',
            type: CoreItemType.check,
            target: 1,
            value: 0,
            core: false,
            title: 'إيه أكتر آية أثّرت فيك النهارده؟',
            question: RuleQuestion(
              text: 'إيه أكتر آية أثّرت فيك النهارده؟',
              answerKind: AnswerKind.verseText,
              visibility: AnswerVisibility.shared,
              countsInPoints: true,
            ),
          ),
        ],
      );
      final drops = <List<bool>>[];
      for (final day in [plain, asked]) {
        final harness = HomeScreenHarness()
          ..reduceMotion = true
          ..featureFlags = FakeFeatureFlagsRepo(
            enableSpiritualNotebookRuleQuestions: true,
          )
          ..signInAs(HomeCoreFixture.servant);
        harness.core
          ..today = day
          ..profile = const CoreProfile(
            id: 'profile-1',
            displayName: 'مينا',
            role: CoreProfileRole.self,
            features: {CoreFeature.notebook, CoreFeature.ruleQuestions},
            pinProtected: false,
          );
        await harness.pump(tester);
        await tester.pumpAndSettle();
        final water = tester.widget<ServantWaterToday>(
          find.byKey(HomeNotebookTodayCardKeys.water),
        );
        drops.add([for (final drop in water.drops) drop.done]);
        expect(find.byKey(DayQuestionCardKeys.question), findsNothing);
        await harness.unmount(tester);
      }

      expect(drops.last, drops.first);
    },
  );
}
