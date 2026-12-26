import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AutoAttendanceFields extends StatelessWidget {
  final MeetingFormController form;

  const AutoAttendanceFields({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: form.onValuesChanged,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          AdvancedCheckboxTile<MeetingEditError>(
            key: AutoAttendanceFieldsKeys.isEnabled,
            field: form.isAutoAttendanceEnabled,
            title: 'تفعيل التسجيل التلقائي بالبصمة',
            subtitle: form.removesSavedSchedule
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'سيُحذف الموعد عند الحفظ',
                        key: AutoAttendanceFieldsKeys.scheduleRemoval,
                      ),
                      if (form.losesScheduleForGood)
                        const LostForGoodWarning(
                          key: AutoAttendanceFieldsKeys.scheduleLostForGood,
                        ),
                    ],
                  )
                : null,
            enabled:
                form.isAutoAttendanceEnabled.fieldValue ||
                form.mayTurnOnAutoAttendance,
          ),
          if (form.isAutoAttendanceEnabled.fieldValue)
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
  static const Key scheduleRemoval = ValueKey((
    AutoAttendanceFieldsKeys,
    #scheduleRemoval,
  ));
  static const Key scheduleLostForGood = ValueKey((
    AutoAttendanceFieldsKeys,
    #scheduleLostForGood,
  ));
}
