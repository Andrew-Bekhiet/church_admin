import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../utils.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_requests_fixtures.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  group('ServantLibraryDrawerEntry', () {
    late MockCoreNotebookApi notebookApi;
    late MockCoreSupervisionApi supervisionApi;
    late SpiritualNotebookBootstrapCubit bootstrapCubit;

    CoreProfile profileWith(Set<CoreFeature> features) => CoreProfile(
      id: 'profile-1',
      displayName: 'خادم تجريبي',
      role: CoreProfileRole.self,
      features: features,
      pinProtected: false,
    );

    setUp(() {
      notebookApi = MockCoreNotebookApi();
      supervisionApi = MockCoreSupervisionApi();
      when(() => supervisionApi.getCohorts()).thenAnswer((_) async => const []);
      final authBloc = MockAuthBloc();
      when(() => authBloc.currentUserData).thenReturn(
        const User(
          uid: 'servant-id',
          name: 'خادم',
          permissions: PermissionsSet.fromSet({UserPermission.approved}),
        ),
      );
      bootstrapCubit = SpiritualNotebookBootstrapCubit(
        notebookApi: notebookApi,
        supervisionApi: supervisionApi,
        forbiddenResponses: const Stream.empty(),
        currentRole: () => CoreUserRole.none,
      );
      initGlobalProviderContainer([
        spiritualNotebookBootstrapCubitProvider.overrideWithValue(
          bootstrapCubit,
        ),
        authBlocProvider.overrideWithValue(authBloc),
        coreSupervisionApiProvider.overrideWithValue(supervisionApi),
      ]);
    });

    tearDown(() async {
      await bootstrapCubit.close();
      defaultTearDown();
    });

    testWidgets('opens the library when it is on for him', (tester) async {
      when(() => notebookApi.getProfiles()).thenAnswer(
        (_) async => [
          profileWith({CoreFeature.notebook, CoreFeature.library}),
        ],
      );
      await bootstrapCubit.load();
      bool opened = false;

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantLibraryDrawerEntry(onOpen: () => opened = true),
      );
      await tester.tap(find.byKey(ServantLibraryDrawerEntryKeys.self));

      expect(opened, isTrue);
    });

    testWidgets('is hidden once the library screen finds the library off for '
        'him', (tester) async {
      when(() => notebookApi.getProfiles()).thenAnswer(
        (_) async => [
          profileWith({CoreFeature.notebook, CoreFeature.library}),
        ],
      );
      when(
        () => supervisionApi.getLibraryBooks(),
      ).thenThrow(const CoreFeatureDisabledException(message: ''));
      await bootstrapCubit.load();

      await SpiritualNotebookTestApp.pump(
        tester,
        BlocProvider.value(
          value: bootstrapCubit,
          child: Column(
            children: [
              ServantLibraryDrawerEntry(onOpen: () {}),
              const Expanded(child: ServantLibraryScreen()),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(ServantLibraryDrawerEntryKeys.self), findsNothing);
    });

    testWidgets('is hidden while the library is off for him', (tester) async {
      when(() => notebookApi.getProfiles()).thenAnswer(
        (_) async => [
          profileWith({CoreFeature.notebook}),
        ],
      );
      await bootstrapCubit.load();

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantLibraryDrawerEntry(onOpen: () {}),
      );

      expect(find.byKey(ServantLibraryDrawerEntryKeys.self), findsNothing);
    });
  });
}
