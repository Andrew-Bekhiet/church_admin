import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('ServantLibraryCubit', () {
    late MockCoreSupervisionApi supervisionApi;

    const existingBook = LibraryBook(
      id: 'book-1',
      title: 'حياة الصلاة الأرثوذكسية',
      driveUrl: 'https://drive.google.com/file/d/book-1/view',
      stages: ['servant'],
      openedCount: 12,
      finishedCount: 5,
    );

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
    });

    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'loading books marks featureDisabled when the library feature is disabled',
      build: () {
        when(() => supervisionApi.getLibraryBooks()).thenThrow(
          const CoreFeatureDisabledException(message: 'Library disabled'),
        );

        return ServantLibraryCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => cubit.load(),
      expect: () => const [
        ServantLibraryState(isLoading: true),
        ServantLibraryState(featureDisabled: true),
      ],
    );

    late String? addResult;
    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'receiving forbidden when adding a book disables book management and returns priest-only message',
      build: () {
        addResult = null;
        when(
          () => supervisionApi.addLibraryBook(
            opId: any(named: 'opId'),
            title: any(named: 'title'),
            driveUrl: any(named: 'driveUrl'),
            notify: any(named: 'notify'),
            author: any(named: 'author'),
            category: any(named: 'category'),
            pages: any(named: 'pages'),
            note: any(named: 'note'),
          ),
        ).thenThrow(const CoreForbiddenException(message: 'Priest only'));

        return ServantLibraryCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) async {
        addResult = await cubit.addBook(
          title: 'كتاب جديد',
          driveUrl: 'https://drive.google.com/file/d/new/view',
        );
      },
      expect: () => const [
        ServantLibraryState(isSubmitting: true),
        ServantLibraryState(canManageBooks: false),
      ],
      verify: (_) {
        expect(addResult, 'إضافة الكتب متاحة للأب الكاهن فقط');
      },
    );

    late String? deleteResult;
    blocTest<ServantLibraryCubit, ServantLibraryState>(
      'receiving forbidden when deleting a book disables book management and returns priest-only message',
      build: () {
        deleteResult = null;
        when(
          () => supervisionApi.deleteLibraryBook(existingBook.id),
        ).thenThrow(const CoreForbiddenException(message: 'Priest only'));

        return ServantLibraryCubit(supervisionApi: supervisionApi);
      },
      seed: () => const ServantLibraryState(books: [existingBook]),
      act: (cubit) async {
        deleteResult = await cubit.deleteBook(existingBook.id);
      },
      expect: () => const [
        ServantLibraryState(isSubmitting: true, books: [existingBook]),
        ServantLibraryState(canManageBooks: false, books: [existingBook]),
      ],
      verify: (_) {
        expect(deleteResult, 'حذف الكتب متاح للأب الكاهن فقط');
      },
    );
  });
}
