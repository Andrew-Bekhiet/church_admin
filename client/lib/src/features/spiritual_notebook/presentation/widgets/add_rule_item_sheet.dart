import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/custom_item_form.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/reading_item_form.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class AddRuleItemSheet extends StatefulWidget {
  /// The item to add; none when he goes back.
  static Future<NewRuleItem?> pickNewItem(
    BuildContext context, {
    required WidgetBuilder sheet,
    required Future<NewRuleItem?> Function() writeQuestion,
    required Future<NewRuleItem?> Function() writeVerses,
  }) async {
    final result = await showModalBottomSheet<AddRuleItemResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: sheet,
    );

    return switch (result) {
      AddNewItem(:final item) => item,
      WriteQuestion() when context.mounted => writeQuestion(),
      WriteVerses() when context.mounted => writeVerses(),
      WriteQuestion() || WriteVerses() || null => null,
    };
  }

  /// The program items not in the rule yet.
  final List<RuleItem> programItems;

  /// The books a reading can take, once read.
  final List<BibleBook>? books;
  final bool booksFailed;

  final VoidCallback onLoadBooks;

  final bool offersQuestions;

  final bool offersVerses;

  const AddRuleItemSheet({
    required this.programItems,
    required this.books,
    required this.booksFailed,
    required this.onLoadBooks,
    this.offersQuestions = false,
    this.offersVerses = false,
    super.key,
  });

  @override
  State<AddRuleItemSheet> createState() => _AddRuleItemSheetState();
}

class _AddRuleItemSheetState extends State<AddRuleItemSheet> {
  AddRuleItemChoice? _choice;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);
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
                  tooltip: texts.notebook.actions.back,
                  icon: const Icon(Symbols.arrow_back),
                  onPressed: () => setState(() => _choice = null),
                ),
              Text(
                switch (choice) {
                  final choice? => texts.notebookRules.addItem.choice(
                    choice: choice,
                  ),
                  null => texts.notebookRules.addItem.title,
                },
                style: textTheme.titleLarge,
              ),
            ],
          ),
          switch (choice) {
            AddRuleItemChoice.program => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final item in widget.programItems)
                  ListTile(
                    key: AddRuleItemSheetKeys.programItemFor(item.key),
                    leading: Icon(NotebookItemCatalog.iconFor(item.key)),
                    title: Text(item.nameIn(texts)),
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
            _ => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final offered in AddRuleItemChoice.values)
                  if (switch (offered) {
                    AddRuleItemChoice.program => widget.programItems.isNotEmpty,
                    AddRuleItemChoice.question => widget.offersQuestions,
                    AddRuleItemChoice.verses => widget.offersVerses,
                    AddRuleItemChoice.custom ||
                    AddRuleItemChoice.reading => true,
                  })
                    ListTile(
                      key: AddRuleItemSheetKeys.choiceFor(offered),
                      leading: Icon(switch (offered) {
                        AddRuleItemChoice.program => Symbols.checklist,
                        AddRuleItemChoice.custom => Symbols.edit_note,
                        AddRuleItemChoice.reading => Symbols.menu_book,
                        AddRuleItemChoice.question => Symbols.psychology_alt,
                        AddRuleItemChoice.verses => Symbols.auto_stories,
                      }),
                      title: Text(
                        texts.notebookRules.addItem.choice(choice: offered),
                      ),
                      onTap: () => _choose(offered),
                    ),
              ],
            ),
          },
        ],
      ),
    );
  }

  void _choose(AddRuleItemChoice choice) {
    if (choice case .question || .verses) {
      context.popIfCurrent<AddRuleItemResult?>(
        choice == .question ? const WriteQuestion() : const WriteVerses(),
      );

      return;
    }
    if (choice == AddRuleItemChoice.reading) widget.onLoadBooks();
    setState(() => _choice = choice);
  }

  void _add(NewRuleItem item) =>
      context.popIfCurrent<AddRuleItemResult?>(AddNewItem(item));
}

abstract final class AddRuleItemSheetKeys extends WidgetKeys {
  static const Key back = ValueKey((AddRuleItemSheetKeys, #back));

  static Key choiceFor(AddRuleItemChoice choice) =>
      ValueKey((AddRuleItemSheetKeys, #choiceFor, choice));
  static Key programItemFor(String itemKey) =>
      ValueKey((AddRuleItemSheetKeys, #programItemFor, itemKey));
}
