import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class ServantLibraryCubit extends Cubit<ServantLibraryState> {
  final CoreSupervisionApi _supervisionApi;
  final Uuid _uuid;

  ServantLibraryCubit({
    required this._supervisionApi,
    this._uuid = const Uuid(),
  }) : super(const ServantLibraryState());

  Future<void> load() async {
    emit(
      state.copyWith(
        isLoading: true,
        featureDisabled: false,
        errorMessage: () => null,
      ),
    );
    try {
      final books = await _supervisionApi.getLibraryBooks();
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, books: books));
    } on CoreFeatureDisabledException {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, featureDisabled: true));
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<String?> addBook({
    required String title,
    required String driveUrl,
    bool notify = false,
    String? author,
    String? category,
    int? pages,
    String? note,
  }) async {
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true));
    try {
      final book = await _supervisionApi.addLibraryBook(
        opId: _uuid.v4(),
        title: title,
        driveUrl: driveUrl,
        notify: notify,
        author: author,
        category: category,
        pages: pages,
        note: note,
      );
      if (isClosed) return null;
      emit(
        state.copyWith(
          isSubmitting: false,
          books: [book, ...state.books],
        ),
      );

      return null;
    } on CoreForbiddenException {
      if (isClosed) return 'إضافة الكتب متاحة للأب الكاهن فقط';
      emit(state.copyWith(isSubmitting: false, canManageBooks: false));

      return 'إضافة الكتب متاحة للأب الكاهن فقط';
    } on CoreApiException catch (exception) {
      if (isClosed) return exception.userMessage;
      emit(state.copyWith(isSubmitting: false));

      return exception.userMessage;
    }
  }

  Future<String?> deleteBook(String bookId) async {
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true));
    try {
      await _supervisionApi.deleteLibraryBook(bookId);
      if (isClosed) return null;
      emit(
        state.copyWith(
          isSubmitting: false,
          books: state.books.where((b) => b.id != bookId).toList(),
        ),
      );

      return null;
    } on CoreForbiddenException {
      if (isClosed) return 'حذف الكتب متاح للأب الكاهن فقط';
      emit(state.copyWith(isSubmitting: false, canManageBooks: false));

      return 'حذف الكتب متاح للأب الكاهن فقط';
    } on CoreApiException catch (exception) {
      if (isClosed) return exception.userMessage;
      emit(state.copyWith(isSubmitting: false));

      return exception.userMessage;
    }
  }
}
