import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_checkbox_tile.dart';
import 'package:church_admin/src/features/meetings/application/meeting_edit/meeting_form_controller.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_error.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/auto_attendance_schedule_fields.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/turn_off_refusal.dart';
import 'package:material_ui/material_ui.dart';

class AutoAttendanceFields extends StatelessWidget {
  final MeetingFormController form;

  const AutoAttendanceFields({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings.editAutoAttendance;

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
            title: texts.enable,
            subtitle: switch (form) {
              MeetingFormController(removesSavedSchedule: true) => Text(
                texts.scheduleRemoval,
                key: AutoAttendanceFieldsKeys.scheduleRemoval,
              ),
              MeetingFormController(mayTurnOffAutoAttendance: false) =>
                const TurnOffRefusal(
                  key: AutoAttendanceFieldsKeys.scheduleRefusal,
                ),
              _ => null,
            },
            enabled: form.isAutoAttendanceEnabled.fieldValue
                ? form.mayTurnOffAutoAttendance
                : form.mayTurnOnAutoAttendance,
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
  static const Key scheduleRefusal = ValueKey((
    AutoAttendanceFieldsKeys,
    #scheduleRefusal,
  ));
}
