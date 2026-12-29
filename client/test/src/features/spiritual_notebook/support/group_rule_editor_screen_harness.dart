import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/custom_item_form.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import 'fake_core_server.dart';
import 'notebook_bootstrap_override.dart';
import 'pump_spiritual_notebook.dart';
import 'tap_key.dart';

/// The group rule editor over a [FakeCoreServer].
class GroupRuleEditorScreenHarness {
  final FakeCoreServer server = FakeCoreServer();

  /// The rules the screen handed back.
  final List<GroupRule> saved = [];

  Future<void> pumpEditor(
    WidgetTester tester, {
    required CoreCohort cohort,
    required List<RuleItem> offered,
    GroupRule? rule,
    bool questionsOn = false,
    Set<CoreFeature> features = const {CoreFeature.ruleQuestions},
  }) async {
    initGlobalProviderContainer([
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
      coreQuestionsApiProvider.overrideWithValue(
        CoreQuestionsApi(http: server.httpClient),
      ),
      questionsBootstrapOverride([cohort], features: features),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(
          enableSpiritualNotebookRuleQuestions: questionsOn,
        ),
      ),
    ]);
    await SpiritualNotebookTestApp.pump(
      tester,
      GroupRuleEditorScreen(
        cohort: cohort,
        rule: rule,
        offered: offered,
        onSaved: saved.add,
      ),
    );
    await tester.pumpAndSettle();
  }
}

extension GroupRuleEditorSteps on WidgetTester {
  Future<void> addFreeItem(String title) async {
    await tapKey(GroupRuleEditorViewKeys.addItem);
    await tapKey(AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.custom));
    await enterText(find.byKey(CustomItemFormKeys.title), title);
    await tapKey(CustomItemFormKeys.submit);
  }

  Future<void> saveAndConfirm() async {
    await tapKey(RuleSaveBarKeys.save);
    await tapKey(ConfirmationDialogKeys.confirmButton);
  }

  Future<void> chooseKind(GroupRuleMode mode) async {
    await tapKey(GroupRuleSettingsCardKeys.change);
    await tapKey(GroupRuleSettingsSheetKeys.modeFor(mode));
    await tapKey(GroupRuleSettingsSheetKeys.done);
  }

  String? textOf(Key key) => widget<Text>(find.byKey(key)).data;
}
