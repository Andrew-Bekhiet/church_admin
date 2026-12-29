import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';

extension RuleQuestionsAccess on SpiritualNotebookBootstrapState {
  bool hasRuleQuestionsWith(FeatureFlagsRepository featureFlags) =>
      profile?.hasRuleQuestionsWith(featureFlags) ?? false;

  bool hasOwnItemsWith(FeatureFlagsRepository featureFlags) =>
      profile?.hasOwnItemsWith(featureFlags) ?? false;

  bool hasRuleVersesWith(FeatureFlagsRepository featureFlags) =>
      profile?.hasRuleVersesWith(featureFlags) ?? false;
}

/// Each needs both the app's flag and the Core's feature.
extension ProfileRuleQuestionsAccess on CoreProfile {
  bool hasRuleQuestionsWith(FeatureFlagsRepository featureFlags) =>
      _hasOn(CoreFeature.ruleQuestions, featureFlags);

  bool hasOwnItemsWith(FeatureFlagsRepository featureFlags) =>
      _hasOn(CoreFeature.ownRule, featureFlags);

  bool hasRuleVersesWith(FeatureFlagsRepository featureFlags) =>
      _hasOn(CoreFeature.ruleVerses, featureFlags);

  bool _hasOn(CoreFeature feature, FeatureFlagsRepository featureFlags) =>
      featureFlags.enableSpiritualNotebookRuleQuestions && hasFeature(feature);
}
