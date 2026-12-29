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

  SpiritualNotebookBootstrapState stateWith(Set<CoreFeature> features) =>
      SpiritualNotebookBootstrapLoaded(
        cohorts: const [],
        profile: CoreProfile(
          id: 'profile-1',
          displayName: 'مينا',
          role: CoreProfileRole.self,
          features: features,
          pinProtected: false,
        ),
      );

  void useFlag({required bool isOn}) => initGlobalProviderContainer([
    featureFlagsRepoProvider.overrideWithValue(
      FakeFeatureFlagsRepo(enableSpiritualNotebookRuleQuestions: isOn),
    ),
  ]);

  group('Questions and own items', () {
    test('are off while the flag is', () {
      useFlag(isOn: false);

      final state = stateWith({CoreFeature.ruleQuestions, CoreFeature.ownRule});

      expect((state.hasRuleQuestions, state.hasOwnItems), (false, false));
    });

    test('are each on only with their own feature of the Core', () {
      useFlag(isOn: true);

      final asking = stateWith({CoreFeature.ruleQuestions});
      final adding = stateWith({CoreFeature.ownRule});

      expect((asking.hasRuleQuestions, asking.hasOwnItems), (true, false));
      expect((adding.hasRuleQuestions, adding.hasOwnItems), (false, true));
    });
  });
}
