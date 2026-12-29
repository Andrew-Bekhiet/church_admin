import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Verses of the rule are filled in once the books name theirs; until then
/// they can only be removed.
class HeldRuleVersesSheet extends StatefulWidget {
  final RuleEntry entry;
  final Widget Function(List<BibleBook> books) sheetWith;

  const HeldRuleVersesSheet({
    required this.entry,
    required this.sheetWith,
    super.key,
  });

  @override
  State<HeldRuleVersesSheet> createState() => _HeldRuleVersesSheetState();
}

class _HeldRuleVersesSheetState extends State<HeldRuleVersesSheet> {
  final _books = BibleBooksCubit();

  @override
  void initState() {
    super.initState();
    unawaited(_books.load());
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<BibleBooksCubit, BibleBooksState>(
        bloc: _books,
        builder: (context, state) => switch (state) {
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
