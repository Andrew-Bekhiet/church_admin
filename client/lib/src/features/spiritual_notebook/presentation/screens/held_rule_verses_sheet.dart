import 'dart:async';

import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_verses_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_books_chooser.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/remove_rule_item_button.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_verses_header.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Verses of the rule are filled in once the books name theirs; until then
/// they can only be removed.
class HeldRuleVersesSheet extends ConsumerStatefulWidget {
  final RuleEntry entry;
  final Widget Function(List<BibleBook> books) sheetWith;

  const HeldRuleVersesSheet({
    required this.entry,
    required this.sheetWith,
    super.key,
  });

  @override
  ConsumerState<HeldRuleVersesSheet> createState() =>
      _HeldRuleVersesSheetState();
}

class _HeldRuleVersesSheetState extends ConsumerState<HeldRuleVersesSheet> {
  late final _books = BibleBooksCubit(
    api: ref.read(coreGroupRulesApiProvider),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_books.load());
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<BibleBooksCubit, BibleBooksState>(
        bloc: _books,
        builder: (_, state) => switch (state) {
          BibleBooksLoaded(:final books) => widget.sheetWith(books),
          _ => SingleChildScrollView(
            padding: const EdgeInsetsDirectional.only(
              start: 20,
              top: 12,
              end: 20,
              bottom: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                RuleVersesHeader(onClose: _close),
                BibleBooksChooser(
                  books: state,
                  onPicked: (_) => _close(),
                  onRetry: () => unawaited(_books.load()),
                ),
                if (widget.entry is HeldRuleEntry)
                  RemoveRuleItemButton(
                    key: RuleVersesSheetKeys.remove,
                    onPressed: _remove,
                  ),
              ],
            ),
          ),
        },
      );

  void _close() {
    if (context.isCurrentRoute) Navigator.maybePop(context);
  }

  void _remove() => context.popIfCurrent<RuleItemEdit?>(
    RemoveRuleItem(widget.entry.item),
  );

  @override
  void dispose() {
    unawaited(_books.close());

    super.dispose();
  }
}
