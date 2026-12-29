import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class DatedVersesFields extends StatelessWidget {
  final DatedVersesFormController form;
  final DatedVersesWindow window;
  final VoidCallback onAdd;
  final ValueChanged<DatedPassage> onEdit;

  const DatedVersesFields({
    required this.form,
    required this.window,
    required this.onAdd,
    required this.onEdit,
    super.key,
  });

  @override
  Widget build(BuildContext context) =>
      AdvancedFieldBuilder<List<DatedPassage>, DatedVersesError>(
        field: form.passages,
        builder: (context, passages, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            for (final passage in passages.value)
              ListTile(
                key: DatedVersesFieldsKeys.rowFor(passage.date),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  CairoDay.tryParseWire(passage.date)?.dayNameMonthAndYear ??
                      passage.date,
                  key: DatedVersesFieldsKeys.dateFor(passage.date),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      passage.inWords,
                      key: DatedVersesFieldsKeys.versesFor(passage.date),
                    ),
                    if (passage.message case final message?)
                      Text(
                        message,
                        key: DatedVersesFieldsKeys.messageFor(passage.date),
                      ),
                  ],
                ),
                trailing: IconButton(
                  key: DatedVersesFieldsKeys.removeFor(passage.date),
                  tooltip: 'شيل اليوم',
                  icon: const Icon(Symbols.delete),
                  onPressed: () => form.remove(passage),
                ),
                onTap: () => onEdit(passage),
              ),
            if (passages.error case final error?)
              AnnouncedErrorText(
                error.messageFor(window: window),
                textKey: DatedVersesFieldsKeys.error,
              ),
            if (window.isEmpty)
              const Text(
                'القانون خلص، مفيش تاريخ ينفع تضيفه',
                key: DatedVersesFieldsKeys.noDates,
              )
            else if (form.isFull)
              Text(
                'أقصى حاجة ${DatedVersesWindow.maxDates.inArabicDigits} يوم',
                key: DatedVersesFieldsKeys.full,
              ),
            OutlinedButton.icon(
              key: DatedVersesFieldsKeys.add,
              style: OutlinedButton.styleFrom(
                foregroundColor: ColorScheme.of(context).onSurface,
              ),
              onPressed: window.isEmpty || form.isFull ? null : onAdd,
              icon: const Icon(Symbols.add),
              label: const Text('ضيف يوم'),
            ),
            PushHourField(form.remindAt),
          ],
        ),
      );
}

abstract final class DatedVersesFieldsKeys extends WidgetKeys {
  static const Key add = ValueKey((DatedVersesFieldsKeys, #add));
  static const Key error = ValueKey((DatedVersesFieldsKeys, #error));
  static const Key noDates = ValueKey((DatedVersesFieldsKeys, #noDates));
  static const Key full = ValueKey((DatedVersesFieldsKeys, #full));

  static Key rowFor(String date) =>
      ValueKey((DatedVersesFieldsKeys, #rowFor, date));
  static Key dateFor(String date) =>
      ValueKey((DatedVersesFieldsKeys, #dateFor, date));
  static Key versesFor(String date) =>
      ValueKey((DatedVersesFieldsKeys, #versesFor, date));
  static Key messageFor(String date) =>
      ValueKey((DatedVersesFieldsKeys, #messageFor, date));
  static Key removeFor(String date) =>
      ValueKey((DatedVersesFieldsKeys, #removeFor, date));
}
