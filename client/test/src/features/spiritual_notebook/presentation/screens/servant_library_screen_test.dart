import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_library_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card.dart';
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

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  late MockCoreSupervisionApi supervisionApi;
  late SpiritualNotebookBootstrapCubit bootstrapCubit;

  setUp(() {
    supervisionApi = MockCoreSupervisionApi();
    bootstrapCubit = SpiritualNotebookBootstrapCubit(
      notebookApi: MockCoreNotebookApi(),
      supervisionApi: supervisionApi,
      forbiddenResponses: const Stream.empty(),
      currentRole: () => CoreUserRole.none,
    );
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(
      const User(
        uid: 'servant-id',
        name: 'خادم',
        permissions: PermissionsSet.fromSet({UserPermission.approved}),
      ),
    );
    when(
      () => supervisionApi.getLibraryBooks(),
    ).thenThrow(const CoreFeatureDisabledException(message: ''));
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      coreSupervisionApiProvider.overrideWithValue(supervisionApi),
    ]);
  });
  tearDown(() async {
    await bootstrapCubit.close();
    defaultTearDown();
  });

  testWidgets('the library holds its place while its books are read', (
    tester,
  ) async {
    when(
      () => supervisionApi.getLibraryBooks(),
    ).thenAnswer((_) => Completer<Never>().future);

    await SpiritualNotebookTestApp.pump(
      tester,
      BlocProvider.value(
        value: bootstrapCubit,
        child: const ServantLibraryScreen(),
      ),
    );

    expect(
      find.descendant(
        of: find.byKey(ServantLibraryScreenKeys.loading),
        matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
      ),
      findsOneWidget,
    );
    // One book a row under the counters, as the books are listed.
    expect(find.byKey(NotebookSkeletonKeys.blockFor(1, 0)), findsOneWidget);
    expect(find.byKey(NotebookSkeletonKeys.blockFor(1, 1)), findsNothing);
  });

  testWidgets('a library that is off for the servant hides itself', (
    tester,
  ) async {
    bool isHidden = false;

    await SpiritualNotebookTestApp.pump(
      tester,
      BlocProvider.value(
        value: bootstrapCubit,
        child: ServantLibraryScreen(
          onFeatureDisabled: () {
            isHidden = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(isHidden, isTrue);
  });

  testWidgets('the library counts its books in Arabic digits', (tester) async {
    const confession = LibraryBook(
      id: 'book-1',
      title: 'الاعتراف',
      driveUrl: 'https://drive.google.com/file/d/book-1',
      stages: [],
      openedCount: 12,
      finishedCount: 3,
    );
    const prayer = LibraryBook(
      id: 'book-2',
      title: 'الصلاة',
      driveUrl: 'https://drive.google.com/file/d/book-2',
      stages: [],
      openedCount: 12,
      finishedCount: 3,
    );
    when(
      () => supervisionApi.getLibraryBooks(),
    ).thenAnswer((_) async => const [confession, prayer]);

    await SpiritualNotebookTestApp.pump(
      tester,
      BlocProvider.value(
        value: bootstrapCubit,
        child: const ServantLibraryScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widgetList<Text>(find.byKey(ServantStatCardKeys.value))
          .map((value) => value.data),
      [2.inArabicDigits, 6.inArabicDigits, 24.inArabicDigits],
    );
  });
}
