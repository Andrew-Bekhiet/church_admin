import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';

extension RuleQuestionsAccess on SpiritualNotebookBootstrapState {
  bool get hasRuleQuestions => profile?.hasRuleQuestions ?? false;

  bool get hasOwnItems => profile?.hasOwnItems ?? false;

  bool get hasRuleVerses => profile?.hasRuleVerses ?? false;
}

/// Each needs both the app's flag and the Core's feature.
extension ProfileRuleQuestionsAccess on CoreProfile {
  bool get hasRuleQuestions => _hasOn(CoreFeature.ruleQuestions);

  bool get hasOwnItems => _hasOn(CoreFeature.ownRule);

  bool get hasRuleVerses => _hasOn(CoreFeature.ruleVerses);

  bool _hasOn(CoreFeature feature) =>
      FeatureFlagsRepository.I.enableSpiritualNotebookRuleQuestions &&
      hasFeature(feature);
}
