import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_library_drawer_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_library_screen.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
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
