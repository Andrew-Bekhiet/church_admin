import 'package:church_admin/church_admin.dart';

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
