import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/pending_actions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_library_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_library_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/add_book_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_library_loaded_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// «المكتبة»: every servant reads the list; only the priest adds and removes
/// books.
class ServantLibraryScreen extends ConsumerStatefulWidget {
  /// Leaves the library once it answers that it is off for him; the drawer
  /// stops offering it by then.
  final VoidCallback? onFeatureDisabled;

  const ServantLibraryScreen({this.onFeatureDisabled, super.key});

  @override
  ConsumerState<ServantLibraryScreen> createState() =>
      _ServantLibraryScreenState();
}

class _ServantLibraryScreenState extends ConsumerState<ServantLibraryScreen> {
  late final ServantLibraryCubit _cubit = ServantLibraryCubit(
    supervisionApi: ref.read(coreSupervisionApiProvider),
    role: CoreUserRole.of(ref.read(authBlocProvider).currentUserData),
  );
  final _pending = PendingActionsCubit();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookLibrary;
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ServantLibraryCubit, ServantLibraryState>(
        listener: _reportOutcome,
        builder: (_, state) => AnimatedSwitcher(
          duration: switchDuration,
          switchInCurve: Easing.standard,
          switchOutCurve: Easing.standard,
          child: switch (state) {
            ServantLibraryLoading() => const NotebookSkeleton.page(
              key: ServantLibraryScreenKeys.loading,
              shape: NotebookSkeletonShape.library,
            ),
            ServantLibraryFeatureDisabled() => const SizedBox.shrink(
              key: ServantLibraryScreenKeys.featureDisabled,
            ),
            ServantLibraryLoadFailed(:final error) =>
              CoreStatusView.retryableError(
                key: ServantLibraryScreenKeys.loadFailed,
                title: texts.loadFailed,
                message: error.userMessage,
                onRetry: () => unawaited(_load()),
              ),
            final ServantLibraryLoaded loaded =>
              BlocBuilder<PendingActionsCubit, Set<Object>>(
                key: ServantLibraryScreenKeys.content,
                bloc: _pending,
                builder: (context, pending) => ServantLibraryLoadedView(
                  state: loaded,
                  isAdding: pending.contains(#addBook),
                  deletingBookIds: pending.whereType<String>().toSet(),
                  onRefresh: _load,
                  onAddBook: () => unawaited(_addBook(context)),
                  onDeleteBook: (book) => unawaited(_deleteBook(context, book)),
                  onOpenBook: _openBook,
                ),
              ),
          },
        ),
      ),
    );
  }

  // Loads the books; a library that is off for him hides itself and its drawer
  // entry.
  Future<void> _load() async {
    await _cubit.load();
    if (!mounted || _cubit.state is! ServantLibraryFeatureDisabled) return;

    context.read<SpiritualNotebookBootstrapCubit>().hideLibrary();
    widget.onFeatureDisabled?.call();
  }

  void _reportOutcome(BuildContext context, ServantLibraryState state) {
    final texts = Translations.of(context).notebookLibrary;
    final message = switch (state) {
      ServantLibraryBookAdded() => texts.outcome.added,
      ServantLibraryBookDeleted(:final book) => texts.outcome.deleted(
        title: book.title,
      ),
      ServantLibraryActionFailed(error: CoreForbiddenException()) =>
        texts.outcome.forbidden,
      ServantLibraryActionFailed(:final error) => error.userMessage,
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addBook(BuildContext context) async {
    final book = await AddBookSheet.show(context);
    if (book == null || !context.mounted) return;

    await _pending.run(#addBook, () => _cubit.addBook(book));
  }

  Future<void> _deleteBook(BuildContext context, LibraryBook book) async {
    final texts = Translations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: texts.notebookLibrary.deleteDialog.title(title: book.title),
        explanation: texts.notebookLibrary.deleteDialog.explanation,
        confirmLabel: texts.notebookLibrary.deleteDialog.confirm,
        cancelLabel: texts.notebook.actions.back,
        isDestructive: true,
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await _pending.run(book.id, () => _cubit.deleteBook(book));
  }

  void _openBook(LibraryBook book) {
    final uri = Uri.tryParse(book.driveUrl);
    if (uri == null || !uri.isScheme('https')) return;
    unawaited(ref.read(launcherServiceProvider).launchUrl(uri));
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    unawaited(_pending.close());

    super.dispose();
  }
}

abstract final class ServantLibraryScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey((ServantLibraryScreenKeys, #loading));
  static const Key featureDisabled = ValueKey(
    (ServantLibraryScreenKeys, #featureDisabled),
  );
  static const Key loadFailed = ValueKey(
    (ServantLibraryScreenKeys, #loadFailed),
  );
  static const Key content = ValueKey((ServantLibraryScreenKeys, #content));
  static const Key addBookButton = ValueKey(
    (ServantLibraryScreenKeys, #addBookButton),
  );
  static const Key addBookProgress = ValueKey(
    (ServantLibraryScreenKeys, #addBookProgress),
  );
  static const Key emptyState = ValueKey(
    (ServantLibraryScreenKeys, #emptyState),
  );

  static Key bookTileFor(String bookId) =>
      ValueKey((ServantLibraryScreenKeys, #bookTileFor, bookId));
}
