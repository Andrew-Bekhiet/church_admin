import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/rule_questions_access.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

void main() {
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

  (bool, bool) questionsAndOwnItemsOf(
    SpiritualNotebookBootstrapState state, {
    required bool isFlagOn,
  }) {
    final flags = FakeFeatureFlagsRepo(
      enableSpiritualNotebookRuleQuestions: isFlagOn,
    );

    return (state.hasRuleQuestionsWith(flags), state.hasOwnItemsWith(flags));
  }

  group('Questions and own items', () {
    test('are off while the flag is', () {
      final state = stateWith({CoreFeature.ruleQuestions, CoreFeature.ownRule});

      expect(questionsAndOwnItemsOf(state, isFlagOn: false), (false, false));
    });

    test('are each on only with their own feature of the Core', () {
      final asking = stateWith({CoreFeature.ruleQuestions});
      final adding = stateWith({CoreFeature.ownRule});

      expect(questionsAndOwnItemsOf(asking, isFlagOn: true), (true, false));
      expect(questionsAndOwnItemsOf(adding, isFlagOn: true), (false, true));
    });
  });
}
