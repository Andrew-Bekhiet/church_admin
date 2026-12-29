import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/rule_questions_access.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../../../utils.dart';

void main() {
  tearDown(defaultTearDown);

  CoreProfile profileWith(Set<CoreFeature> features) => CoreProfile(
    id: 'profile-1',
    displayName: 'مينا',
    role: CoreProfileRole.self,
    features: features,
    pinProtected: false,
  );

  void useFlag({required bool isOn}) => initGlobalProviderContainer([
    featureFlagsRepoProvider.overrideWithValue(
      FakeFeatureFlagsRepo(enableSpiritualNotebookRuleQuestions: isOn),
    ),
  ]);

  bool offered(Set<CoreFeature> features) => SpiritualNotebookBootstrapLoaded(
    cohorts: const [],
    profile: profileWith(features),
  ).hasRuleVerses;

  test('verses are not offered while the flag is off', () {
    useFlag(isOn: false);

    expect(offered({CoreFeature.ruleVerses}), isFalse);
  });

  test('verses are offered only with their own feature of the Core', () {
    useFlag(isOn: true);

    expect(
      (
        offered({CoreFeature.ruleVerses}),
        offered({CoreFeature.ruleQuestions}),
        profileWith({CoreFeature.ruleVerses}).hasRuleVerses,
      ),
      (true, false, true),
    );
  });

  test('the Core names the feature rule_verses', () {
    final profile = CoreProfile.fromJson(const {
      'features': ['rule_verses'],
    });

    expect(profile.features, {CoreFeature.ruleVerses});
  });
}
