import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «+ بند»: «بند من القانون», «بند حر» or «قراية من الكتاب». It closes with
/// the item to add, or nothing when the servant goes back.
class AddRuleItemSheet extends StatefulWidget {
  /// The program items not in the rule yet.
  final List<RuleItem> programItems;

  /// The books a reading can take, once read.
  final List<BibleBook>? books;
  final bool booksFailed;

  /// Reads the books; called when «قراية من الكتاب» opens, and on a retry.
  final VoidCallback onLoadBooks;

  const AddRuleItemSheet({
    required this.programItems,
    required this.books,
    required this.booksFailed,
    required this.onLoadBooks,
    super.key,
  });

  @override
  State<AddRuleItemSheet> createState() => _AddRuleItemSheetState();
}

class _AddRuleItemSheetState extends State<AddRuleItemSheet> {
  AddRuleItemChoice? _choice;

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final mutedColor = ColorScheme.of(context).onSurfaceVariant;
    final choice = _choice;

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: 20,
        top: 4,
        end: 20,
        bottom: 24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 4,
            children: [
              if (choice != null)
                IconButton(
                  key: AddRuleItemSheetKeys.back,
                  tooltip: 'رجوع',
                  icon: const Icon(Symbols.arrow_back),
                  onPressed: () => setState(() => _choice = null),
                ),
              Text(choice?.label ?? 'ضيف بند', style: textTheme.titleLarge),
            ],
          ),
          switch (choice) {
            null => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final offered in AddRuleItemChoice.values)
                  ListTile(
                    key: AddRuleItemSheetKeys.choiceFor(offered),
                    leading: Icon(switch (offered) {
                      AddRuleItemChoice.program => Symbols.checklist,
                      AddRuleItemChoice.custom => Symbols.edit_note,
                      AddRuleItemChoice.reading => Symbols.menu_book,
                    }),
                    title: Text(offered.label),
                    onTap: () => _choose(offered),
                  ),
              ],
            ),
            AddRuleItemChoice.program when widget.programItems.isEmpty => Text(
              'كل بنود القانون موجودة في القايمة',
              key: AddRuleItemSheetKeys.noProgramItems,
              style: textTheme.bodyMedium?.copyWith(color: mutedColor),
            ),
            AddRuleItemChoice.program => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final item in widget.programItems)
                  ListTile(
                    key: AddRuleItemSheetKeys.programItemFor(item.key),
                    leading: Icon(NotebookItemCatalog.iconFor(item.key)),
                    title: Text(item.name),
                    onTap: () => _add(NewProgramItem(item)),
                  ),
              ],
            ),
            AddRuleItemChoice.custom => CustomItemForm(onSubmit: _add),
            AddRuleItemChoice.reading => ReadingItemForm(
              books: widget.books,
              booksFailed: widget.booksFailed,
              onRetryBooks: widget.onLoadBooks,
              onSubmit: _add,
            ),
          },
        ],
      ),
    );
  }

  void _choose(AddRuleItemChoice choice) {
    if (choice == AddRuleItemChoice.reading) widget.onLoadBooks();
    setState(() => _choice = choice);
  }

  void _add(NewRuleItem item) => Navigator.of(context).pop(item);
}

abstract final class AddRuleItemSheetKeys extends WidgetKeys {
  static const Key back = ValueKey((AddRuleItemSheetKeys, #back));
  static const Key noProgramItems = ValueKey(
    (AddRuleItemSheetKeys, #noProgramItems),
  );

  static Key choiceFor(AddRuleItemChoice choice) =>
      ValueKey((AddRuleItemSheetKeys, #choiceFor, choice));
  static Key programItemFor(String itemKey) =>
      ValueKey((AddRuleItemSheetKeys, #programItemFor, itemKey));
}
