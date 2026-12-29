import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_library_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_library_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_sheet_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_stage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('ServantLibraryCubit', () {
    late MockCoreSupervisionApi supervisionApi;

    const priest = CoreUserRole(
      isPriest: true,
      churchWide: {
        CoreServantPermission.view,
        CoreServantPermission.setRule,
        CoreServantPermission.followServants,
      },
      byCohortRef: {},
    );
    const existingBook = LibraryBook(
      id: 'book-1',
      title: 'حياة الصلاة الأرثوذكسية',
      driveUrl: 'https://drive.google.com/file/d/book-1/view',
      stages: [],
      openedCount: 12,
      finishedCount: 5,
    );
    const newBook = LibraryBook(
      id: 'book-2',
      title: 'بستان الرهبان',
      driveUrl: 'https://drive.google.com/file/d/book-2/view',
      stages: [],
      openedCount: 0,
      finishedCount: 0,
    );
    const filledIn = AddBookSheetResult(
      title: 'بستان الرهبان',
      driveUrl: 'https://drive.google.com/file/d/book-2/view',
      notify: true,
    );

    final limitedBook = AddBookSheetResult(
      title: filledIn.title,
      driveUrl: filledIn.driveUrl,
      notify: true,
      stages: const {LibraryStage.prep, LibraryStage.servant},
      notifyText: 'كتاب جميل للصوم',
    );

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
    });

    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'a servant who is not the priest reads the books without managing them',
      build: () {
        when(
          () => supervisionApi.getLibraryBooks(),
        ).thenAnswer((_) async => const [existingBook]);

        return ServantLibraryCubit(
          supervisionApi: supervisionApi,
          role: CoreUserRole.none,
        );
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(
        cubit.state,
        const ServantLibraryLoaded(
          books: [existingBook],
          canManageBooks: false,
        ),
      ),
    );

    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'the priest manages the books',
      build: () {
        when(
          () => supervisionApi.getLibraryBooks(),
        ).thenAnswer((_) async => const [existingBook]);

        return ServantLibraryCubit(
          supervisionApi: supervisionApi,
          role: priest,
        );
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(
        cubit.state,
        const ServantLibraryLoaded(books: [existingBook], canManageBooks: true),
      ),
    );

    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'a library that is off everywhere a servant serves is off for him',
      build: () {
        when(
          () => supervisionApi.getLibraryBooks(),
        ).thenThrow(const CoreFeatureDisabledException(message: ''));

        return ServantLibraryCubit(
          supervisionApi: supervisionApi,
          role: CoreUserRole.none,
        );
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) =>
          expect(cubit.state, const ServantLibraryFeatureDisabled()),
    );

    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'the priest can still add books to a library that is off',
      build: () {
        when(
          () => supervisionApi.getLibraryBooks(),
        ).thenThrow(const CoreFeatureDisabledException(message: ''));

        return ServantLibraryCubit(
          supervisionApi: supervisionApi,
          role: priest,
        );
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantLibraryLoaded>().having(
          (state) => state.canManageBooks,
          'canManageBooks',
          isTrue,
        ),
      ),
    );

    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'an added book comes first',
      build: () {
        when(
          () => supervisionApi.addLibraryBook(
            opId: any(named: 'opId'),
            book: filledIn,
          ),
        ).thenAnswer((_) async => newBook);

        return ServantLibraryCubit(
          supervisionApi: supervisionApi,
          role: priest,
        );
      },
      seed: () => const ServantLibraryLoaded(
        books: [existingBook],
        canManageBooks: true,
      ),
      act: (cubit) => cubit.addBook(filledIn),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantLibraryBookAdded>().having((added) => added.books, 'books', [
          newBook,
          existingBook,
        ]),
      ),
    );

    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'a book limited to stages reaches the Core with them and its push text',
      build: () {
        when(
          () => supervisionApi.addLibraryBook(
            opId: any(named: 'opId'),
            book: limitedBook,
          ),
        ).thenAnswer((_) async => newBook);

        return ServantLibraryCubit(
          supervisionApi: supervisionApi,
          role: priest,
        );
      },
      seed: () => const ServantLibraryLoaded(books: [], canManageBooks: true),
      act: (cubit) => cubit.addBook(limitedBook),
      verify: (_) => verify(
        () => supervisionApi.addLibraryBook(
          opId: any(named: 'opId'),
          book: limitedBook,
        ),
      ),
    );

    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'a servant who is not the priest adds no book',
      build: () {
        when(
          () => supervisionApi.addLibraryBook(
            opId: any(named: 'opId'),
            book: filledIn,
          ),
        ).thenAnswer((_) async => newBook);

        return ServantLibraryCubit(
          supervisionApi: supervisionApi,
          role: CoreUserRole.none,
        );
      },
      seed: () => const ServantLibraryLoaded(
        books: [existingBook],
        canManageBooks: false,
      ),
      act: (cubit) => cubit.addBook(filledIn),
      expect: () => const <ServantLibraryState>[],
      verify: (_) => verifyNever(
        () => supervisionApi.addLibraryBook(
          opId: any(named: 'opId'),
          book: filledIn,
        ),
      ),
    );

    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'a removed book leaves the list',
      build: () {
        when(
          () => supervisionApi.deleteLibraryBook(existingBook.id),
        ).thenAnswer((_) async {});

        return ServantLibraryCubit(
          supervisionApi: supervisionApi,
          role: priest,
        );
      },
      seed: () => const ServantLibraryLoaded(
        books: [newBook, existingBook],
        canManageBooks: true,
      ),
      act: (cubit) => cubit.deleteBook(existingBook),
      verify: (cubit) => expect(
        cubit.state,
        ServantLibraryBookDeleted.from(
          const ServantLibraryLoaded(books: [newBook], canManageBooks: true),
          existingBook,
        ),
      ),
    );

    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'a 403 hides adding and removing books',
      build: () {
        when(
          () => supervisionApi.deleteLibraryBook(existingBook.id),
        ).thenThrow(const CoreForbiddenException(message: ''));

        return ServantLibraryCubit(
          supervisionApi: supervisionApi,
          role: priest,
        );
      },
      seed: () => const ServantLibraryLoaded(
        books: [existingBook],
        canManageBooks: true,
      ),
      act: (cubit) => cubit.deleteBook(existingBook),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantLibraryActionFailed>()
            .having((failed) => failed.canManageBooks, 'canManageBooks', false)
            .having((failed) => failed.books, 'books', [existingBook]),
      ),
    );

    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'another failure keeps the books and reports it',
      build: () {
        when(
          () => supervisionApi.deleteLibraryBook(existingBook.id),
        ).thenThrow(const CoreNetworkException(message: ''));

        return ServantLibraryCubit(
          supervisionApi: supervisionApi,
          role: priest,
        );
      },
      seed: () => const ServantLibraryLoaded(
        books: [existingBook],
        canManageBooks: true,
      ),
      act: (cubit) => cubit.deleteBook(existingBook),
      verify: (cubit) => expect(
        cubit.state,
        ServantLibraryActionFailed.from(
          const ServantLibraryLoaded(
            books: [existingBook],
            canManageBooks: true,
          ),
          const CoreNetworkException(message: ''),
        ),
      ),
    );

    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'a second removal while the first is on its way sends nothing',
      build: () {
        when(
          () => supervisionApi.deleteLibraryBook(any()),
        ).thenAnswer((_) => Completer<void>().future);

        return ServantLibraryCubit(
          supervisionApi: supervisionApi,
          role: priest,
        );
      },
      seed: () => const ServantLibraryLoaded(
        books: [newBook, existingBook],
        canManageBooks: true,
      ),
      act: (cubit) {
        unawaited(cubit.deleteBook(existingBook));
        unawaited(cubit.deleteBook(newBook));
      },
      verify: (_) =>
          verifyNever(() => supervisionApi.deleteLibraryBook(newBook.id)),
    );
  });
}
