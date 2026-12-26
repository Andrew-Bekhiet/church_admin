import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AutoAttendanceFields extends StatelessWidget {
  final MeetingFormController form;

  const AutoAttendanceFields({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    final schedule = form.autoAttendance;

    return ListenableBuilder(
      listenable: form.onValuesChanged,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          AdvancedCheckboxTile<MeetingEditError>(
            key: AutoAttendanceFieldsKeys.isEnabled,
            field: schedule.isEnabled,
            title: 'تفعيل التسجيل التلقائي بالبصمة',
            subtitle: schedule.removesSavedSchedule
                ? 'سيُحذف الموعد عند الحفظ'
                : null,
            enabled:
                schedule.isEnabled.fieldValue || form.mayTurnOnAutoAttendance,
          ),
          if (schedule.isEnabled.fieldValue)
            Card.outlined(
              margin: EdgeInsets.zero,
              color: ColorScheme.of(context).surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: AutoAttendanceScheduleFields(form: form),
              ),
            ),
        ],
      ),
    );
  }
}

abstract final class AutoAttendanceFieldsKeys extends WidgetKeys {
  static const Key isEnabled = ValueKey((
    AutoAttendanceFieldsKeys,
    #isEnabled,
  ));
}
