import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_checkbox_tile.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_color_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_dropdown_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_gender_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/object_selection_preview.dart';
import 'package:church_admin/src/features/meetings/application/meeting_edit/meeting_form_controller.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_error.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/auto_attendance_fields.dart';
import 'package:material_ui/material_ui.dart';

class EditMeetingFields extends StatelessWidget {
  final MeetingFormController form;

  const EditMeetingFields({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: AdvancedTextInput<MeetingEditError>(
            key: EditMeetingFieldsKeys.name,
            field: form.name,
            translateError: (error) => texts.editMeetingError(error: error),
            labelText: texts.editMeeting.name,
            hintText: texts.editMeeting.nameHint,
          ),
        ),
        ListenableBuilder(
          listenable: form.onValuesChanged,
          builder: (_, _) =>
              AdvancedDropdownField<MeetingAudience, MeetingEditError>(
                key: EditMeetingFieldsKeys.audience,
                field: form.audience,
                label: texts.editMeeting.audience,
                options: MeetingAudience.values,
                isOptionEnabled: form.mayChooseAudience,
                translateError: (error) => texts.editMeetingError(error: error),
              ),
        ),
        if (form.serviceOfNewMeeting case final service?) ...[
          AdvancedSingleObjectSelectionField<StudyYear, MeetingEditError>(
            key: EditMeetingFieldsKeys.studyYear,
            field: form.studyYear,
            label: texts.editMeeting.studyYear,
            translateError: (error) => texts.editMeetingError(error: error),
            listController: form.studyYearsMatching,
            previewBuilder: ObjectSelectionPreview.new,
            clearable: !form.mustChooseStudyYear,
            helperText: form.mustChooseStudyYear
                ? null
                : texts.editMeeting.studyYearHint(service: service.name),
          ),
          AdvancedFieldBuilder<StudyYear?, MeetingEditError>(
            field: form.studyYear,
            builder: (_, _, _) => AdvancedGenderField<MeetingEditError>(
              key: EditMeetingFieldsKeys.gender,
              field: form.gender,
              maleLabel: texts.editClass.male,
              femaleLabel: texts.editClass.female,
              anyLabel: texts.editClass.any,
              isOptionEnabled: form.mayChooseGender,
            ),
          ),
        ],
        AdvancedColorField<MeetingEditError>(
          key: EditMeetingFieldsKeys.color,
          field: form.color,
          translateError: (error) => texts.editMeetingError(error: error),
        ),
        AdvancedCheckboxTile<MeetingEditError>(
          key: EditMeetingFieldsKeys.showsCommunionCheckbox,
          field: form.showsCommunionCheckbox,
          title: texts.recordingCard.showsCommunionCheckbox,
        ),
        AutoAttendanceFields(form: form),
      ],
    );
  }
}

abstract final class EditMeetingFieldsKeys extends WidgetKeys {
  static const Key name = ValueKey((EditMeetingFieldsKeys, #name));
  static const Key audience = ValueKey((EditMeetingFieldsKeys, #audience));
  static const Key studyYear = ValueKey((EditMeetingFieldsKeys, #studyYear));
  static const Key gender = ValueKey((EditMeetingFieldsKeys, #gender));
  static const Key color = ValueKey((EditMeetingFieldsKeys, #color));
  static const Key showsCommunionCheckbox = ValueKey((
    EditMeetingFieldsKeys,
    #showsCommunionCheckbox,
  ));
}
