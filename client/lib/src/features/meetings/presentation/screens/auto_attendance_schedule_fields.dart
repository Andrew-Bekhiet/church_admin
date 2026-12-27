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
        AdvancedWeekdayField<MeetingEditError>(
          field: autoAttendance.weekday,
          enabled: form.mayMoveWeekday,
          label: 'يوم الاجتماع',
          translateError: MeetingEditError.messageOf,
        ),
        AdvancedPunchWindowField<MeetingEditError>(
          key: AutoAttendanceScheduleFieldsKeys.attendanceWindow,
          field: autoAttendance.attendanceWindow,
          enabled: form.mayMoveAttendanceWindow,
          label: 'وقت بصمة الحضور',
          translateError: MeetingEditError.messageOf,
        ),
        _divider,
        AdvancedCheckboxTile<MeetingEditError>(
          key: AutoAttendanceScheduleFieldsKeys.recordsCommunion,
          field: autoAttendance.recordsCommunion,
          title: 'تسجيل التناول بالبصمة أيضًا',
          subtitle: form.losesCommunionForGood
              ? const LostForGoodWarning(
                  key: AutoAttendanceScheduleFieldsKeys.communionLostForGood,
                )
              : null,
          enabled:
              autoAttendance.recordsCommunion.fieldValue ||
              form.mayRecordCommunionFromPunches,
          contentPadding: EdgeInsets.zero,
        ),
        if (autoAttendance.recordsCommunion.fieldValue)
          AdvancedPunchWindowField<MeetingEditError>(
            key: AutoAttendanceScheduleFieldsKeys.communionWindow,
            field: autoAttendance.communionWindow,
            enabled: form.mayMoveCommunionWindow,
            label: 'وقت بصمة التناول',
            translateError: MeetingEditError.messageOf,
          ),
        if (form.hasChoiceToRecordServants) ...[
          _divider,
          AdvancedFieldBuilder<bool, MeetingEditError>(
            field: autoAttendance.recordsServants,
            builder: (context, state, _) => SwitchListTile(
              key: AutoAttendanceScheduleFieldsKeys.recordsServants,
              contentPadding: EdgeInsets.zero,
              title: const Text('تسجيل حضور الخدام بالبصمة أيضًا'),
              subtitle: form.losesServantsForGood
                  ? const LostForGoodWarning(
                      key: AutoAttendanceScheduleFieldsKeys.servantsLostForGood,
                    )
                  : null,
              value: state.value,
              onChanged: form.mayRecordServantsFromPunches && !state.readOnly
                  ? autoAttendance.recordsServants.setValue
                  : null,
            ),
          ),
        ],
      ],
    );
  }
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
  static const Key communionLostForGood = ValueKey((
    AutoAttendanceScheduleFieldsKeys,
    #communionLostForGood,
  ));
  static const Key servantsLostForGood = ValueKey((
    AutoAttendanceScheduleFieldsKeys,
    #servantsLostForGood,
  ));
  static const Key recordsServants = ValueKey((
    AutoAttendanceScheduleFieldsKeys,
    #recordsServants,
  ));
}
