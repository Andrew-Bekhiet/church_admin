import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_sheet_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/add_book_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_library_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_library_book_tile.dart';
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

/// The spinner of a book being added or removed.
void main() {
  const first = LibraryBook(
    id: 'book-1',
    title: 'الاعتراف',
    driveUrl: 'https://drive.google.com/file/d/book-1',
    stages: [],
    openedCount: 0,
    finishedCount: 0,
  );
  const second = LibraryBook(
    id: 'book-2',
    title: 'الصلاة',
    driveUrl: 'https://drive.google.com/file/d/book-2',
    stages: [],
    openedCount: 0,
    finishedCount: 0,
  );

  const offline = CoreNetworkException(message: 'Offline');

  late MockCoreSupervisionApi supervisionApi;
  late SpiritualNotebookBootstrapCubit bootstrap;

  setUpAll(
    () => registerFallbackValue(
      const AddBookSheetResult(title: '', driveUrl: '', notify: false),
    ),
  );

  setUp(() {
    supervisionApi = MockCoreSupervisionApi();
    bootstrap = SpiritualNotebookBootstrapCubit(
      notebookApi: MockCoreNotebookApi(),
      supervisionApi: supervisionApi,
      forbiddenResponses: const Stream.empty(),
      currentRole: () => CoreUserRole.none,
    );
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(
      User(
        uid: 'priest-id',
        name: 'أبونا',
        person: Person(id: 'priest-person-1', name: 'أبونا بيشوي'),
        permissions: const PermissionsSet.fromSet({
          UserPermission.approved,
          UserPermission.readAllData,
          UserPermission.writeAllData,
          UserPermission.manageAllUsers,
        }),
      ),
    );
    when(
      supervisionApi.getLibraryBooks,
    ).thenAnswer((_) async => const [first, second]);
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      coreSupervisionApiProvider.overrideWithValue(supervisionApi),
    ]);
  });

  tearDown(() async {
    await bootstrap.close();
    defaultTearDown();
  });

  Future<void> open(WidgetTester tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      BlocProvider.value(
        value: bootstrap,
        child: const ServantLibraryScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final succeeds in [true, false]) {
    final end = succeeds ? 'the Core answers' : 'the Core fails';

    testWidgets(
      "only the removed book's bin turns, and sends once until $end",
      (
        tester,
      ) async {
        final answer = Completer<void>();
        when(
          () => supervisionApi.deleteLibraryBook(first.id),
        ).thenAnswer((_) => answer.future);
        await open(tester);
        final tile = find.byKey(ServantLibraryScreenKeys.bookTileFor(first.id));
        final bin = find.byKey(ServantLibraryBookTileKeys.deleteFor(first.id));
        final size = tester.getSize(tile);

        await tester.ensureVisible(bin);
        await tester.pumpAndSettle();
        await tester.tap(bin);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
        await tester.pump(const Duration(seconds: 1));

        final spinner = find.byKey(
          ServantLibraryBookTileKeys.deleteProgressFor(first.id),
        );
        expect(spinner, findsOneWidget);
        // The bin it would be pressed in again has given its place.
        expect(bin, findsNothing);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(tester.getSize(tile), size);
        // The tile is filled with the theme's primary container, so the
        // spinner takes the colour of the bin, not the primary one.
        final context = tester.element(spinner);
        expect(
          tester.widget<CircularProgressIndicator>(spinner).color,
          ColorScheme.of(context).onSurfaceVariant,
        );

        if (succeeds) {
          answer.complete();
        } else {
          answer.completeError(offline);
        }
        await tester.pumpAndSettle();

        expect(spinner, findsNothing);
        expect(bin, succeeds ? findsNothing : findsOneWidget);
        verify(() => supervisionApi.deleteLibraryBook(first.id)).called(1);
      },
    );

    testWidgets('«ضيف كتاب» turns and sends once until $end', (tester) async {
      final answer = Completer<LibraryBook>();
      Future<LibraryBook> send() => supervisionApi.addLibraryBook(
        opId: any(named: 'opId'),
        book: any(named: 'book'),
      );
      when(send).thenAnswer((_) => answer.future);
      // Tall enough for the whole sheet.
      tester.view
        ..physicalSize = const Size(800, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(tester);
      final button = find.byKey(ServantLibraryScreenKeys.addBookButton);
      final size = tester.getSize(button);

      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(AddBookSheetKeys.titleField),
        'حياة الصلاة',
      );
      await tester.enterText(
        find.byKey(AddBookSheetKeys.driveUrlField),
        'https://drive.google.com/file/d/book-3/view',
      );
      await tester.ensureVisible(find.byKey(AddBookSheetKeys.submitButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AddBookSheetKeys.submitButton));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(button, warnIfMissed: false);
      await tester.pump(const Duration(seconds: 1));

      final spinner = find.byKey(ServantLibraryScreenKeys.addBookProgress);
      expect(spinner, findsOneWidget);
      expect(tester.getSize(button), size);
      expect(find.byKey(AddBookSheetKeys.submitButton), findsNothing);

      if (succeeds) {
        answer.complete(
          const LibraryBook(
            id: 'book-3',
            title: 'حياة الصلاة',
            driveUrl: 'https://drive.google.com/file/d/book-3/view',
            stages: [],
            openedCount: 0,
            finishedCount: 0,
          ),
        );
      } else {
        answer.completeError(offline);
      }
      await tester.pumpAndSettle();

      expect(spinner, findsNothing);
      verify(send).called(1);
    });
  }
}
