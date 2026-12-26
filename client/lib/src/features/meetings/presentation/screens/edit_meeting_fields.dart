import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class EditMeetingFields extends StatelessWidget {
  final MeetingFormController form;

  const EditMeetingFields({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: AdvancedTextInput<MeetingEditError>(
            key: EditMeetingFieldsKeys.name,
            field: form.name,
            translateError: MeetingEditError.messageOf,
            labelText: 'الاسم',
            hintText: 'اسم الاجتماع',
          ),
        ),
        ListenableBuilder(
          listenable: form.onValuesChanged,
          builder: (context, _) =>
              AdvancedDropdownField<MeetingAudience, MeetingEditError>(
                key: EditMeetingFieldsKeys.audience,
                field: form.audience,
                label: 'من يحضر الاجتماع',
                options: MeetingAudience.values,
                isOptionEnabled: form.mayChooseAudience,
                translateError: MeetingEditError.messageOf,
              ),
        ),
        if (form.serviceOfNewMeeting case final service?) ...[
          AdvancedSingleObjectSelectionField<StudyYear, MeetingEditError>(
            key: EditMeetingFieldsKeys.studyYear,
            field: form.studyYear,
            label: 'السنة الدراسية',
            translateError: MeetingEditError.messageOf,
            listController: form.studyYearsMatching,
            previewBuilder: ObjectSelectionPreview.new,
            clearable: !form.mustChooseStudyYear,
            helperText: form.mustChooseStudyYear
                ? null
                : 'اتركها فارغة إذا كان الاجتماع لكل السنوات الدراسية '
                      'في ${service.name}',
          ),
          AdvancedFieldBuilder<StudyYear?, MeetingEditError>(
            field: form.studyYear,
            builder: (context, _, _) => AdvancedGenderField<MeetingEditError>(
              key: EditMeetingFieldsKeys.gender,
              field: form.gender,
              maleLabel: 'بنيــن',
              femaleLabel: 'بنات',
              anyLabel: 'بنيــن و بنات',
              isOptionEnabled: form.mayChooseGender,
            ),
          ),
        ],
        AdvancedColorField<MeetingEditError>(
          key: EditMeetingFieldsKeys.color,
          field: form.color,
          translateError: MeetingEditError.messageOf,
        ),
        AdvancedCheckboxTile<MeetingEditError>(
          key: EditMeetingFieldsKeys.showsCommunionCheckbox,
          field: form.showsCommunionCheckbox,
          title: 'تسجيل التناول بجانب الحضور',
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
