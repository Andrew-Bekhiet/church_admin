import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_input_field.dart';
import 'package:church_admin/src/features/meetings/domain/models/punch_window_draft.dart';
import 'package:material_ui/material_ui.dart';

class PunchWindowPicker extends StatefulWidget {
  final PunchWindowDraft window;
  final String label;
  final String? errorText;
  final FocusNode focusNode;
  final ValueChanged<PunchWindowDraft>? onChanged;

  const PunchWindowPicker({
    required this.window,
    required this.label,
    required this.errorText,
    required this.focusNode,
    required this.onChanged,
    super.key,
  });

  @override
  State<PunchWindowPicker> createState() => _PunchWindowPickerState();
}

class _PunchWindowPickerState extends State<PunchWindowPicker> {
  static const TimeOfDay _suggestedStart = TimeOfDay(hour: 10, minute: 0);

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings.punchWindow;
    final PunchWindowPicker(
      window: PunchWindowDraft(:start, :end),
      :errorText,
      :onChanged,
    ) = widget;
    final boxDecoration = InputDecoration(
      error: errorText == null ? null : const SizedBox.shrink(),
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
        errorText: errorText,
        errorMaxLines: 3,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.label, style: TextTheme.of(context).titleSmall),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: TappableInputField<TimeOfDay?>(
                  key: PunchWindowPickerKeys.start,
                  value: start,
                  isEmpty: start == null,
                  focusNode: widget.focusNode,
                  decoration: boxDecoration.copyWith(labelText: texts.start),
                  onTap: onChanged == null ? null : _pickStart,
                  child: Text(start?.format(context) ?? ''),
                ),
              ),
              Expanded(
                child: TappableInputField<TimeOfDay?>(
                  key: PunchWindowPickerKeys.end,
                  value: end,
                  isEmpty: end == null,
                  decoration: boxDecoration.copyWith(labelText: texts.end),
                  onTap: onChanged == null ? null : _pickEnd,
                  child: Text(end?.format(context) ?? ''),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickStart() async {
    final picked = await showTimePicker(
      context: context,
      helpText:
          '${widget.label}: ${Translations.of(context).meetings.punchWindow.start}',
      initialTime: widget.window.start ?? _suggestedStart,
    );
    if (picked == null || !mounted) return;

    widget.onChanged?.call(
      PunchWindowDraft(start: picked, end: widget.window.end),
    );
  }

  Future<void> _pickEnd() async {
    final PunchWindowDraft(:start, :end) = widget.window;
    final picked = await showTimePicker(
      context: context,
      helpText:
          '${widget.label}: ${Translations.of(context).meetings.punchWindow.end}',
      initialTime: end ?? start ?? _suggestedStart,
    );
    if (picked == null || !mounted) return;

    widget.onChanged?.call(
      PunchWindowDraft(start: widget.window.start, end: picked),
    );
  }
}

abstract final class PunchWindowPickerKeys extends WidgetKeys {
  static const Key start = ValueKey((PunchWindowPickerKeys, #start));
  static const Key end = ValueKey((PunchWindowPickerKeys, #end));
}
