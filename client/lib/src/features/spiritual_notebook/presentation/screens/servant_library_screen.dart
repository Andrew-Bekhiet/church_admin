import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// «المكتبة»: every servant reads the list; only the priest adds and removes
/// books.
class ServantLibraryScreen extends StatefulWidget {
  /// Leaves the library once it answers that it is off for him; the drawer
  /// stops offering it by then.
  final VoidCallback? onFeatureDisabled;

  const ServantLibraryScreen({this.onFeatureDisabled, super.key});

  @override
  State<ServantLibraryScreen> createState() => _ServantLibraryScreenState();
}

class _ServantLibraryScreenState extends State<ServantLibraryScreen> {
  late final ServantLibraryCubit _cubit = ServantLibraryCubit();
  final _pending = PendingActionsCubit();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ServantLibraryCubit, ServantLibraryState>(
        listener: _reportOutcome,
        builder: (context, state) => AnimatedSwitcher(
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
                title: 'تعذر تحميل المكتبة',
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

  /// Loads the books; a library that is off for him hides itself and its drawer
  /// entry.
  Future<void> _load() async {
    await _cubit.load();
    if (!mounted || _cubit.state is! ServantLibraryFeatureDisabled) return;

    context.read<SpiritualNotebookBootstrapCubit>().hideLibrary();
    widget.onFeatureDisabled?.call();
  }

  void _reportOutcome(BuildContext context, ServantLibraryState state) {
    final message = switch (state) {
      ServantLibraryBookAdded() => 'تمت إضافة الكتاب للمكتبة',
      ServantLibraryBookDeleted(:final book) => 'اتمسح «${book.title}»',
      ServantLibraryActionFailed(error: CoreForbiddenException()) =>
        'إضافة الكتب ومسحها للأب الكاهن بس',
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: 'امسح «${book.title}»؟',
        explanation: 'هيختفي من مكتبة كل المخدومين، وقراياتهم بتفضل محفوظة.',
        confirmLabel: 'امسح',
        cancelLabel: 'رجوع',
        isDestructive: true,
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await _pending.run(book.id, () => _cubit.deleteBook(book));
  }

  void _openBook(LibraryBook book) {
    final uri = Uri.tryParse(book.driveUrl);
    if (uri == null || !uri.isScheme('https')) return;
    unawaited(LauncherService.I.launchUrl(uri));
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
