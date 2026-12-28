import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class PushHourField extends StatelessWidget {
  final AdvancedFieldController<String?, SplitVersesError> field;

  const PushHourField(this.field, {super.key});

  @override
  Widget build(
    BuildContext context,
  ) => AdvancedFieldBuilder<String?, SplitVersesError>(
    field: field,
    builder: (context, state, _) => InputDecorator(
      decoration: const InputDecoration(labelText: 'ساعة الإشعار'),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          key: PushHourFieldKeys.self,
          isExpanded: true,
          isDense: true,
          itemHeight: null,
          value: state.value,
          items: [
            DropdownMenuItem(
              key: PushHourFieldKeys.hourFor(null),
              child: const Text('من غير إشعار'),
            ),
            for (int hour = 0; hour < TimeOfDay.hoursPerDay; hour++)
              DropdownMenuItem(
                key: PushHourFieldKeys.hourFor(_wireOf(hour)),
                value: _wireOf(hour),
                child: Text(
                  DateFormat.jm(
                    'ar_EG',
                  ).format(DateTime.utc(2000, 1, 1, hour)),
                ),
              ),
          ],
          onChanged: field.setValue,
        ),
      ),
    ),
  );

  String _wireOf(int hour) => '${hour.toString().padLeft(2, '0')}:00';
}

abstract final class PushHourFieldKeys extends WidgetKeys {
  static const Key self = ValueKey((PushHourFieldKeys, #self));

  static Key hourFor(String? hour) =>
      ValueKey((PushHourFieldKeys, #hourFor, hour));
}
