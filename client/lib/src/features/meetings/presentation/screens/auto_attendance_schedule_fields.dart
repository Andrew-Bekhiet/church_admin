import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AutoAttendanceScheduleFields extends StatelessWidget {
  static const Divider _divider = Divider(indent: 0, endIndent: 0);

  final MeetingFormController form;

  const AutoAttendanceScheduleFields({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    final autoAttendance = form.autoAttendance;
    final secondaryColor = ColorScheme.of(context).onSurfaceVariant;
    final secondaryStyle = TextTheme.of(
      context,
    ).bodyMedium?.copyWith(color: secondaryColor);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          spacing: 8,
          children: [
            Icon(Symbols.schedule, size: 20, color: secondaryColor),
            Expanded(
              child: Text('كل المواعيد بتوقيت القاهرة', style: secondaryStyle),
            ),
          ],
        ),
        AdvancedFieldBuilder<int?, MeetingEditError>(
          field: autoAttendance.weekday,
          builder: (context, state, _) => WeekdayPicker(
            weekday: state.value,
            label: 'يوم الاجتماع',
            errorText: _messageOf(state.error),
            focusNode: autoAttendance.weekday.focusNode,
            onChanged: form.mayMoveWeekday && !state.readOnly
                ? autoAttendance.weekday.setValue
                : null,
          ),
        ),
        AdvancedFieldBuilder<PunchWindowDraft, MeetingEditError>(
          field: autoAttendance.attendanceWindow,
          builder: (context, state, _) => PunchWindowPicker(
            key: AutoAttendanceScheduleFieldsKeys.attendanceWindow,
            window: state.value,
            label: 'وقت بصمة الحضور',
            errorText: _messageOf(state.error),
            focusNode: autoAttendance.attendanceWindow.focusNode,
            onChanged: form.mayMoveAttendanceWindow && !state.readOnly
                ? autoAttendance.attendanceWindow.setValue
                : null,
          ),
        ),
        _divider,
        AdvancedCheckboxTile<MeetingEditError>(
          key: AutoAttendanceScheduleFieldsKeys.recordsCommunion,
          field: autoAttendance.recordsCommunion,
          title: 'تسجيل التناول بالبصمة أيضًا',
          subtitle:
              autoAttendance.recordsCommunion.fieldValue &&
                  !form.mayStopRecordingCommunionFromPunches
              ? const TurnOffRefusal(
                  key: AutoAttendanceScheduleFieldsKeys.communionRefusal,
                )
              : null,
          enabled: autoAttendance.recordsCommunion.fieldValue
              ? form.mayStopRecordingCommunionFromPunches
              : form.mayRecordCommunionFromPunches,
          contentPadding: EdgeInsets.zero,
        ),
        if (autoAttendance.recordsCommunion.fieldValue)
          AdvancedFieldBuilder<PunchWindowDraft, MeetingEditError>(
            field: autoAttendance.communionWindow,
            builder: (context, state, _) => PunchWindowPicker(
              key: AutoAttendanceScheduleFieldsKeys.communionWindow,
              window: state.value,
              label: 'وقت بصمة التناول',
              errorText: _messageOf(state.error),
              focusNode: autoAttendance.communionWindow.focusNode,
              onChanged: form.mayMoveCommunionWindow && !state.readOnly
                  ? autoAttendance.communionWindow.setValue
                  : null,
            ),
          ),
        if (form.hasChoiceToRecordServants) ...[
          _divider,
          AdvancedFieldBuilder<bool, MeetingEditError>(
            field: autoAttendance.recordsServants,
            builder: (context, state, _) => SwitchListTile(
              key: AutoAttendanceScheduleFieldsKeys.recordsServants,
              contentPadding: EdgeInsets.zero,
              title: const Text('تسجيل حضور الخدام بالبصمة أيضًا'),
              subtitle: state.value && !form.mayStopRecordingServantsFromPunches
                  ? const TurnOffRefusal(
                      key: AutoAttendanceScheduleFieldsKeys.servantsRefusal,
                    )
                  : null,
              value: state.value,
              onChanged:
                  !state.readOnly &&
                      (state.value
                          ? form.mayStopRecordingServantsFromPunches
                          : form.mayRecordServantsFromPunches)
                  ? autoAttendance.recordsServants.setValue
                  : null,
            ),
          ),
        ],
      ],
    );
  }

  String? _messageOf(MeetingEditError? error) =>
      error == null ? null : MeetingEditError.messageOf(error);
}

abstract final class AutoAttendanceScheduleFieldsKeys extends WidgetKeys {
  static const Key attendanceWindow = ValueKey((
    AutoAttendanceScheduleFieldsKeys,
    #attendanceWindow,
  ));
  static const Key recordsCommunion = ValueKey((
    AutoAttendanceScheduleFieldsKeys,
    #recordsCommunion,
  ));
  static const Key communionWindow = ValueKey((
    AutoAttendanceScheduleFieldsKeys,
    #communionWindow,
  ));
  static const Key communionRefusal = ValueKey((
    AutoAttendanceScheduleFieldsKeys,
    #communionRefusal,
  ));
  static const Key servantsRefusal = ValueKey((
    AutoAttendanceScheduleFieldsKeys,
    #servantsRefusal,
  ));
  static const Key recordsServants = ValueKey((
    AutoAttendanceScheduleFieldsKeys,
    #recordsServants,
  ));
}
