import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:mocktail/mocktail.dart';

import 'mock_spiritual_notebook_bootstrap_cubit.dart';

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
