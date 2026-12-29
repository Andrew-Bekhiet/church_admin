import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_write_runner.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_library_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_sheet_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_book.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// The church's library: every servant lists it, the priest adds and removes
/// books.
class ServantLibraryCubit extends Cubit<ServantLibraryState>
    with CoreWriteRunner<ServantLibraryState> {
  final CoreSupervisionApi _supervisionApi;
  final CoreUserRole _role;
  @override
  final Uuid uuid;

  ServantLibraryCubit({
    this.uuid = const Uuid(),
    CoreSupervisionApi? supervisionApi,
    CoreUserRole? role,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _role = role ?? CoreUserRole.of(AuthBloc.I.currentUserData),
       super(const ServantLibraryLoading());

  Future<void> load() async {
    final canManageBooks = switch (state) {
      final ServantLibraryLoaded loaded => loaded.canManageBooks,
      _ => _role.isPriest,
    };
    emit(const ServantLibraryLoading());
    try {
      final books = await _supervisionApi.getLibraryBooks();
      if (isClosed) return;
      emit(ServantLibraryLoaded(books: books, canManageBooks: canManageBooks));
    } on CoreFeatureDisabledException {
      if (isClosed) return;
      // Adding and removing stay open to the priest.
      emit(
        canManageBooks
            ? const ServantLibraryLoaded(books: [], canManageBooks: true)
            : const ServantLibraryFeatureDisabled(),
      );
    } on CoreApiException catch (error) {
      if (!isClosed) emit(ServantLibraryLoadFailed(error));
    }
  }

  Future<void> addBook(AddBookSheetResult book) => _submit(
    action: (#addBook, book.driveUrl),
    content: book,
    write: (opId) => _supervisionApi.addLibraryBook(opId: opId, book: book),
    apply: (loaded, added) => ServantLibraryBookAdded.from(
      loaded.copyWith(books: [added, ...loaded.books]),
      added,
    ),
  );

  Future<void> deleteBook(LibraryBook book) => _submit(
    action: (#deleteBook, book.id),
    content: null,
    write: (_) => _supervisionApi.deleteLibraryBook(book.id),
    apply: (loaded, _) => ServantLibraryBookDeleted.from(
      loaded.copyWith(
        books: loaded.books.where((b) => b.id != book.id).toList(),
      ),
      book,
    ),
  );

  // Sends one change; a second waits until the first is answered. A 403 hides
  // adding and removing.
  Future<void> _submit<T>({
    required Object action,
    required Object? content,
    required Future<T> Function(String opId) write,
    required ServantLibraryLoaded Function(ServantLibraryLoaded loaded, T added)
    apply,
  }) async {
    final current = state;
    if (current is! ServantLibraryLoaded ||
        current is ServantLibrarySubmitting ||
        !current.canManageBooks) {
      return;
    }
    final loaded = ServantLibraryLoaded.from(current);
    emit(ServantLibrarySubmitting.from(loaded));
    await runCoreWrite<T>(
      action: action,
      content: content,
      write: write,
      onSuccess: (result) => apply(loaded, result),
      onFailure: (error) => ServantLibraryActionFailed.from(
        error is CoreForbiddenException
            ? loaded.copyWith(canManageBooks: false)
            : loaded,
        error,
      ),
    );
  }
}
