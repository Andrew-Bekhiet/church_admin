import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/standing_questions_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/standing_question_card.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/router/support/app_routing_harness.dart';
import 'fake_core_server.dart';
import 'notebook_bootstrap_override.dart';
import 'tap_key.dart';

const String verseQuestion = 'q_00000001';
const String messageQuestion = 'q_00000002';

const CoreCohort standingQuestionsCohort = CoreCohort(
  id: 'cohort-1',
  ref: 'cls:class-1',
  name: 'فصل رابعة',
  kind: CoreCohortKind.classCohort,
  deleted: false,
  canSetRule: true,
);

/// Both rule editors behind the app's router, over a [FakeCoreServer].
class StandingQuestionsRoutingHarness {
  final FakeCoreServer server = FakeCoreServer()
    ..reply('/v1/rule-questions', const [
      FakeCoreReply(200, {
        'items': [
          {'key': verseQuestion, 'text': 'أكتر آية عجبتك'},
          {'key': messageQuestion, 'text': 'ربنا عايز يقولك إيه؟'},
        ],
        'suggestions': <Object>[],
      }),
    ]);
  final AppRoutingHarness app = AppRoutingHarness();

  StandingQuestionsRoutingHarness() {
    app
      ..featureFlags.areRuleQuestionsOn = true
      ..featureFlags.isSupervisionOn = true
      ..withHomeCore = false
      ..extraOverrides = [
        coreQuestionsApiProvider.overrideWithValue(
          CoreQuestionsApi(http: server.httpClient),
        ),
        coreGroupRulesApiProvider.overrideWithValue(
          CoreGroupRulesApi(http: server.httpClient),
        ),
        coreSupervisionApiProvider.overrideWithValue(
          CoreSupervisionApi(http: server.httpClient),
        ),
        questionsBootstrapOverride(const [standingQuestionsCohort]),
      ]
      ..signIn(
        AppRoutingHarness.approvedUser(
          permissions: const {
            UserPermission.readAllData,
            UserPermission.writeAllData,
          },
        ),
      );
  }

  static Json asked(
    String key, {
    String visibility = 'private',
    String source = 'personal',
  }) => {
    'key': key,
    'title': 'سؤال',
    'question': {
      'text': 'سؤال',
      'visibility': visibility,
      'counts_in_points': true,
    },
    'source': {'kind': source, 'cohort_name': 'فصل رابعة'},
  };

  static Json sunday(List<Json> items) => {'weekday': 0, 'items': items};

  /// The Sunday items of the last rule sent to [path].
  List<Json> sentOnSunday(String path) {
    final sent = server.requestsTo(path).last.data as Json;

    return ((sent['weekdays']! as List).cast<Json>().first['items']! as List)
        .cast<Json>();
  }
}

extension StandingQuestionsSteps on WidgetTester {
  Future<void> openStandingQuestions(AppRoutingHarness app) async {
    await tapKey(RuleSectionsViewKeys.standingQuestions);
    await app.settle(this);
  }

  Future<void> switchAndClose(AppRoutingHarness app, String key) async {
    await tapKey(StandingQuestionCardKeys.toggleFor(key));
    await tapKey(StandingQuestionsScreenKeys.done);
    await app.settle(this);
  }

  Future<void> removeQuestion(AppRoutingHarness app, String key) async {
    await tapKey(RuleQuestionCardKeys.selfFor(key));
    await tapKey(QuestionSheetKeys.remove);
    await app.settle(this);
  }

  Future<void> tapTwiceInOneFrame(AppRoutingHarness app, Key key) async {
    final button = find.byKey(key);
    await ensureVisible(button);
    await pumpAndSettle();
    await tap(button);
    await tap(button);
    await app.settle(this);
  }
}
