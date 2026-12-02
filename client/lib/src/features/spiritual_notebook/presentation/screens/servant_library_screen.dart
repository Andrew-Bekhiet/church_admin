import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class ServantLibraryScreen extends StatefulWidget {
  const ServantLibraryScreen({super.key});

  @override
  State<ServantLibraryScreen> createState() => _ServantLibraryScreenState();
}

class _ServantLibraryScreenState extends State<ServantLibraryScreen> {
  late final ServantLibraryCubit _cubit = ServantLibraryCubit(
    supervisionApi: globalProviderContainer.read(coreSupervisionApiProvider),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<ServantLibraryCubit, ServantLibraryState>(
        builder: (context, state) {
          if (state.featureDisabled) {
            return const CoreStatusView(
              key: ServantLibraryScreenKeys.emptyState,
              icon: Symbols.menu_book,
              title: 'المكتبة غير مفعّلة',
              subtitle: 'ميزة المكتبة مقفولة حالياً للخدمة.',
            );
          }

          return RefreshIndicator(
            onRefresh: _cubit.load,
            child: ListView(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                top: 12,
                end: 16,
                bottom: 24,
              ),
              children: [
                Text(
                  'المكتبة',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'اقرا، وشارك الكتب مع فصلك',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: ServantStatCard(
                        value: '${state.books.length}',
                        label: 'كتاب',
                      ),
                    ),
                    Expanded(
                      child: ServantStatCard(
                        value: '${state.totalFinished}',
                        label: 'خلّصوا كتاب',
                      ),
                    ),
                    Expanded(
                      child: ServantStatCard(
                        value: '${state.totalOpened}',
                        label: 'فتحوا كتب',
                      ),
                    ),
                  ],
                ),
                if (state.canManageBooks) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: ServantLibraryScreenKeys.addBookButton,
                    onPressed: state.isSubmitting
                        ? null
                        : () => _openAddBook(context),
                    icon: const Icon(Symbols.add),
                    label: const Text('ضيف كتاب'),
                  ),
                ],
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: switchDuration,
                  switchInCurve: Easing.standard,
                  switchOutCurve: Easing.standard,
                  child: state.isLoading && state.books.isEmpty
                      ? const Padding(
                          key: ValueKey('loading'),
                          padding: EdgeInsetsDirectional.all(32),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : state.errorMessage != null && state.books.isEmpty
                      ? CoreStatusView(
                          key: const ValueKey('error'),
                          icon: Symbols.error_outline,
                          title: 'تعذر تحميل المكتبة',
                          subtitle: state.errorMessage ?? 'جرّب تاني.',
                          actionLabel: 'إعادة المحاولة',
                          onAction: _cubit.load,
                        )
                      : state.books.isEmpty
                      ? const CoreStatusView(
                          key: ServantLibraryScreenKeys.emptyState,
                          icon: Symbols.menu_book,
                          title: 'مفيش كتب في المكتبة لسه',
                          subtitle: 'الكتب اللي بيضيفها الأب الكاهن هتظهر هنا.',
                        )
                      : Card.outlined(
                          key: ValueKey('books_${state.books.length}'),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (int i = 0; i < state.books.length; i++) ...[
                                if (i > 0) const Divider(height: 1),
                                ListTile(
                                  key: ServantLibraryScreenKeys.bookTileFor(
                                    state.books[i].id,
                                  ),
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        colorScheme.primaryContainer,
                                    foregroundColor:
                                        colorScheme.onPrimaryContainer,
                                    child: const Icon(Symbols.menu_book),
                                  ),
                                  title: Text(state.books[i].title),
                                  subtitle: Text(
                                    [
                                      if (state.books[i].category case final c?)
                                        c,
                                      if (state.books[i].pages case final p?)
                                        '$p صفحة',
                                      'فتحوه ${state.books[i].openedCount} · خلّصوه ${state.books[i].finishedCount}',
                                    ].join(' · '),
                                  ),
                                  onTap: () => _openBook(state.books[i]),
                                  trailing: state.canManageBooks
                                      ? IconButton(
                                          key:
                                              ServantLibraryScreenKeys.deleteBookFor(
                                                state.books[i].id,
                                              ),
                                          tooltip: 'مسح الكتاب',
                                          icon: const Icon(
                                            Symbols.delete_outline,
                                          ),
                                          onPressed: state.isSubmitting
                                              ? null
                                              : () => _confirmDelete(
                                                  context,
                                                  state.books[i],
                                                ),
                                        )
                                      : const Icon(Symbols.open_in_new),
                                ),
                              ],
                            ],
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openAddBook(BuildContext context) async {
    final result = await AddBookSheet.show(context);
    if (result == null || !context.mounted) return;

    final error = await _cubit.addBook(
      title: result.title,
      driveUrl: result.driveUrl,
      author: result.author,
      category: result.category,
      pages: result.pages,
      note: result.note,
      notify: result.notify,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'تمت إضافة الكتاب للمكتبة')),
    );
  }

  Future<void> _confirmDelete(BuildContext context, LibraryBook book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('امسح «${book.title}»؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('امسح'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final error = await _cubit.deleteBook(book.id);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _openBook(LibraryBook book) {
    final uri = Uri.tryParse(book.driveUrl);
    if (uri != null && uri.isScheme('https')) {
      unawaited(
        launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        ).catchError((Object _) => false),
      );
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ServantLibraryScreenKeys extends WidgetKeys {
  static const Key addBookButton = ValueKey(
    (ServantLibraryScreenKeys, #addBookButton),
  );
  static const Key emptyState = ValueKey(
    (ServantLibraryScreenKeys, #emptyState),
  );

  static Key bookTileFor(String bookId) =>
      ValueKey((ServantLibraryScreenKeys, #bookTileFor, bookId));
  static Key deleteBookFor(String bookId) =>
      ValueKey((ServantLibraryScreenKeys, #deleteBookFor, bookId));
}
