import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/rule_questions_access.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

void main() {
  CoreProfile profileWith(Set<CoreFeature> features) => CoreProfile(
    id: 'profile-1',
    displayName: 'مينا',
    role: CoreProfileRole.self,
    features: features,
    pinProtected: false,
  );

  FakeFeatureFlagsRepo flags({required bool isOn}) =>
      FakeFeatureFlagsRepo(enableSpiritualNotebookRuleQuestions: isOn);

  bool offered(Set<CoreFeature> features, {required bool isFlagOn}) =>
      SpiritualNotebookBootstrapLoaded(
        cohorts: const [],
        profile: profileWith(features),
      ).hasRuleVersesWith(flags(isOn: isFlagOn));

  test('verses are not offered while the flag is off', () {
    expect(offered({CoreFeature.ruleVerses}, isFlagOn: false), isFalse);
  });

  test('verses are offered only with their own feature of the Core', () {
    expect(
      (
        offered({CoreFeature.ruleVerses}, isFlagOn: true),
        offered({CoreFeature.ruleQuestions}, isFlagOn: true),
        profileWith({
          CoreFeature.ruleVerses,
        }).hasRuleVersesWith(flags(isOn: true)),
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
