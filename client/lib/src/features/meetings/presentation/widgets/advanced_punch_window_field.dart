import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AdvancedPunchWindowField<E extends Object> extends StatelessWidget {
  static const TimeOfDay _suggestedStart = TimeOfDay(hour: 10, minute: 0);
  static const String _startLabel = 'من';
  static const String _endLabel = 'إلى';

  final AdvancedFieldController<PunchWindowDraft, E> field;
  final String label;
  final ErrorTranslator<E> translateError;
  final bool enabled;

  const AdvancedPunchWindowField({
    required this.field,
    required this.label,
    required this.translateError,
    this.enabled = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AdvancedFieldBuilder<PunchWindowDraft, E>(
      field: field,
      builder: (context, state, _) {
        final PunchWindowDraft(:start, :end) = state.value;
        final error = state.error;
        final boxDecoration = InputDecoration(
          error: error == null ? null : const SizedBox.shrink(),
        );

        return InputDecorator(
          decoration: InputDecoration(
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            isDense: true,
            contentPadding: EdgeInsets.zero,
            errorText: error == null ? null : translateError(error),
            errorMaxLines: 3,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: TextTheme.of(context).titleSmall),
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: TappableInputField<TimeOfDay?>(
                      key: AdvancedPunchWindowFieldKeys.start,
                      value: start,
                      isEmpty: start == null,
                      focusNode: field.focusNode,
                      decoration: boxDecoration.copyWith(
                        labelText: _startLabel,
                      ),
                      onTap: state.readOnly || !enabled
                          ? null
                          : () => _pickStart(context),
                      child: Text(start?.format(context) ?? ''),
                    ),
                  ),
                  Expanded(
                    child: TappableInputField<TimeOfDay?>(
                      key: AdvancedPunchWindowFieldKeys.end,
                      value: end,
                      isEmpty: end == null,
                      decoration: boxDecoration.copyWith(labelText: _endLabel),
                      onTap: state.readOnly || !enabled
                          ? null
                          : () => _pickEnd(context),
                      child: Text(end?.format(context) ?? ''),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickStart(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      helpText: '$label: $_startLabel',
      initialTime: field.fieldValue.start ?? _suggestedStart,
    );
    if (picked == null || field.isDisposed) return;

    field.setValue(PunchWindowDraft(start: picked, end: field.fieldValue.end));
  }

  Future<void> _pickEnd(BuildContext context) async {
    final PunchWindowDraft(:start, :end) = field.fieldValue;
    final picked = await showTimePicker(
      context: context,
      helpText: '$label: $_endLabel',
      initialTime: end ?? start ?? _suggestedStart,
    );
    if (picked == null || field.isDisposed) return;

    field.setValue(
      PunchWindowDraft(start: field.fieldValue.start, end: picked),
    );
  }
}

abstract final class AdvancedPunchWindowFieldKeys extends WidgetKeys {
  static const Key start = ValueKey((AdvancedPunchWindowFieldKeys, #start));
  static const Key end = ValueKey((AdvancedPunchWindowFieldKeys, #end));
}
