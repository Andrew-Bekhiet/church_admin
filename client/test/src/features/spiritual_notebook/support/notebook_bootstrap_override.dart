import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:mocktail/mocktail.dart';

import 'member_rule_screen_harness.dart';

/// A loaded notebook whose servant has the Core's [features].
Override questionsBootstrapOverride(
  List<CoreCohort> cohorts, {
  Set<CoreFeature> features = const {CoreFeature.ruleQuestions},
}) {
  final bootstrap = MockSpiritualNotebookBootstrapCubit();
  whenListen(
    bootstrap,
    const Stream<SpiritualNotebookBootstrapState>.empty(),
    initialState: SpiritualNotebookBootstrapLoaded(
      cohorts: cohorts,
      selectedCohort: cohorts.first,
      profile: CoreProfile(
        id: 'profile-1',
        displayName: 'مينا',
        role: CoreProfileRole.self,
        features: features,
        pinProtected: false,
      ),
    ),
  );
  when(() => bootstrap.load(force: true)).thenAnswer((_) async {});

  return spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap);
}
