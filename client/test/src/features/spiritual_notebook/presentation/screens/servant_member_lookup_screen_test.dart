import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_lookup_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../support/mock_spiritual_notebook_bootstrap_cubit.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockCoreSessionCubit extends MockCubit<CoreSessionState>
    implements CoreSessionCubit {}

void main() {
  testWidgets("a member's page holds its place while the classes are read", (
    tester,
  ) async {
    final session = MockCoreSessionCubit();
    when(session.ensureSession).thenAnswer((_) async {});
    whenListen(
      session,
      const Stream<CoreSessionState>.empty(),
      initialState: CoreSessionReady(
        tokens: CoreSessionTokens(
          accessToken: 'access-1',
          refreshToken: 'refresh-1',
          expiresAt: DateTime.utc(2026, 12, 7, 12),
          accountId: 'account-1',
          firebaseUid: 'uid-servant-a',
        ),
      ),
    );
    final bootstrap = MockSpiritualNotebookBootstrapCubit();
    when(
      () => bootstrap.load(force: any(named: 'force')),
    ).thenAnswer((_) async {});
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoading(),
    );
    initGlobalProviderContainer([
      coreSessionCubitProvider.overrideWithValue(session),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(enableSpiritualNotebookSupervision: true),
      ),
    ]);
    addTearDown(resetGlobalProviderContainer);

    await SpiritualNotebookTestApp.pump(
      tester,
      BlocProvider<SpiritualNotebookBootstrapCubit>.value(
        value: bootstrap,
        child: const ServantMemberLookupScreen(
          person: ResolvedPersonInfo(
            personRef: 'person-1',
            displayName: 'ماركو مينا',
          ),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byKey(ServantMemberLookupScreenKeys.loading),
        matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
      ),
      findsOneWidget,
    );
  });
}
