import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The books of the Bible, searchable by name; tapping one picks it.
class BibleBookPicker extends StatefulWidget {
  final List<BibleBook> books;
  final ValueChanged<BibleBook> onPicked;

  const BibleBookPicker({
    required this.books,
    required this.onPicked,
    super.key,
  });

  @override
  State<BibleBookPicker> createState() => _BibleBookPickerState();
}

class _BibleBookPickerState extends State<BibleBookPicker> {
  static final RegExp _alef = RegExp('[أإآ]');
  static const double _listHeight = 320;

  String _query = '';

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookRules;
    final textTheme = TextTheme.of(context);
    final mutedColor = ColorScheme.of(context).onSurfaceVariant;
    final query = _normalized(_query);
    final shown = query.isEmpty
        ? widget.books
        : widget.books
              .where((book) => _normalized(book.name).contains(query))
              .toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        TextField(
          key: BibleBookPickerKeys.search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Symbols.search),
            hintText: texts.bookPicker.hint,
          ),
          onChanged: (text) => setState(() => _query = text),
        ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Text(
              texts.bookPicker.noMatch,
              key: BibleBookPickerKeys.noMatch,
              style: textTheme.bodyMedium?.copyWith(color: mutedColor),
            ),
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: _listHeight),
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final book in shown)
                  ListTile(
                    key: BibleBookPickerKeys.bookFor(book.code),
                    leading: const Icon(Symbols.menu_book),
                    title: Text(book.name),
                    subtitle: Text(
                      texts.bookPicker.chapterCount(
                        count: book.chapters.inArabicDigits,
                      ),
                    ),
                    onTap: () => widget.onPicked(book),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  // [text] without the differences a search should not care about: the
  // alef's hamza, a final ya and ta marbuta.
  String _normalized(String text) => text
      .trim()
      .replaceAll(_alef, 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه');
}

abstract final class BibleBookPickerKeys extends WidgetKeys {
  static const Key search = ValueKey((BibleBookPickerKeys, #search));
  static const Key noMatch = ValueKey((BibleBookPickerKeys, #noMatch));

  static Key bookFor(String code) =>
      ValueKey((BibleBookPickerKeys, #bookFor, code));
}
