import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class PushHourField<E extends Object> extends StatelessWidget {
  static final NumberFormat _twoDigits = NumberFormat('00', 'en_US');

  final AdvancedFieldController<String?, E> field;

  List<String> get _hours => [
    for (int hour = 0; hour < TimeOfDay.hoursPerDay; hour++)
      '${_twoDigits.format(hour)}:00',
  ];

  const PushHourField(this.field, {super.key});

  String _inWords(String wire) =>
      switch (DateTime.tryParse('2000-01-01T${wire}Z')) {
        final time? => DateFormat.jm('ar_EG').format(time),
        null => wire,
      };

  @override
  Widget build(
    BuildContext context,
  ) {
    final texts = Translations.of(context).notebookVerses;

    return AdvancedFieldBuilder<String?, E>(
      field: field,
      builder: (_, state, _) => InputDecorator(
        decoration: InputDecoration(labelText: texts.sheet.pushHour),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String?>(
            key: PushHourFieldKeys.self,
            isExpanded: true,
            isDense: true,
            itemHeight: null,
            value: state.value,
            items: [
              // An hour not offered here still shows as held.
              if (state.value case final held? when !_hours.contains(held))
                DropdownMenuItem(
                  key: PushHourFieldKeys.hourFor(held),
                  value: held,
                  child: Text(_inWords(held)),
                ),
              DropdownMenuItem(
                key: PushHourFieldKeys.hourFor(null),
                child: Text(texts.sheet.noPush),
              ),
              for (final wire in _hours)
                DropdownMenuItem(
                  key: PushHourFieldKeys.hourFor(wire),
                  value: wire,
                  child: Text(_inWords(wire)),
                ),
            ],
            onChanged: field.setValue,
          ),
        ),
      ),
    );
  }
}

abstract final class PushHourFieldKeys extends WidgetKeys {
  static const Key self = ValueKey((PushHourFieldKeys, #self));

  static Key hourFor(String? hour) =>
      ValueKey((PushHourFieldKeys, #hourFor, hour));
}
