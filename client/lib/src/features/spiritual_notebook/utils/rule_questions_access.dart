import 'package:church_admin/church_admin.dart';

/// Each needs both the app's flag and the Core's feature.
extension RuleQuestionsAccess on SpiritualNotebookBootstrapState {
  bool get hasRuleQuestions => _hasOn(CoreFeature.ruleQuestions);

  bool get hasOwnItems => _hasOn(CoreFeature.ownRule);

  bool _hasOn(CoreFeature feature) =>
      FeatureFlagsRepository.I.enableSpiritualNotebookRuleQuestions &&
      (profile?.hasFeature(feature) ?? false);
}
