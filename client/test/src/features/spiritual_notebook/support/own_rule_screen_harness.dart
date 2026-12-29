import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import 'fake_core_server.dart';
import 'own_rule_server.dart';

class _MockBootstrapCubit extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

/// A servant over an [OwnRuleServer]; a test queues the replies it reads.
class OwnRuleScreenHarness {
  final OwnRuleServer server = OwnRuleServer();

  void install({
    bool isOn = true,
    Set<CoreFeature> features = const {
      CoreFeature.ownRule,
      CoreFeature.ruleQuestions,
    },
  }) {
    server.reply('/v1/rule-questions', [
      const FakeCoreReply(200, <String, Object?>{}),
    ]);
    final bootstrap = _MockBootstrapCubit();
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: SpiritualNotebookBootstrapLoaded(
        cohorts: const [],
        profile: CoreProfile(
          id: OwnRuleReplies.profileId,
          displayName: 'مينا',
          role: CoreProfileRole.self,
          features: features,
          pinProtected: false,
        ),
      ),
    );
    initGlobalProviderContainer([
      coreQuestionsApiProvider.overrideWithValue(
        CoreQuestionsApi(http: server.httpClient),
      ),
      coreNotebookApiProvider.overrideWithValue(
        CoreNotebookApi(http: server.httpClient),
      ),
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(enableSpiritualNotebookRuleQuestions: isOn),
      ),
    ]);
  }

  List<String> get ownRuleRequests => [
    for (final request in server.requestsTo(OwnRuleReplies.ownRulePath))
      request.method,
  ];
}

/// Gives the screen a tall view, so lists build whole.
void useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
