import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class PersonEditWorkSection extends StatelessWidget {
  final PersonWorkFormController form;
  final PersonMetadataCatalog metadata;

  const PersonEditWorkSection({
    required this.form,
    required this.metadata,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        form.workStatus,
        form.studyYear,
        form.college,
        form.qualification,
        form.discipline,
      ]),
      builder: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdvancedDropdownField<WorkStatus, PersonEditError>(
            key: PersonEditWorkSectionKeys.workStatus,
            field: form.workStatus,
            label: 'حالة العمل',
            options: WorkStatus.values,
            translateError: PersonEditError.messageOf,
          ),
          if (form.isStudent) ...[
            AdvancedSingleObjectSelectionField<StudyYear, PersonEditError>(
              key: PersonEditWorkSectionKeys.studyYear,
              field: form.studyYear,
              label: 'السنة الدراسية',
              translateError: PersonEditError.messageOf,
              listController: metadata.studyYears,
              previewBuilder: (studyYear) => Text(studyYear.name),
            ),
            if (form.isUniversityStudent)
              AdvancedSingleObjectSelectionField<College, PersonEditError>(
                key: PersonEditWorkSectionKeys.college,
                field: form.college,
                onChanged: form.chooseCollegeAndMaybeClearDiscipline,
                label: 'الكلية',
                translateError: PersonEditError.messageOf,
                listController: metadata.colleges,
                onCreateCustom: metadata.createCollege,
                previewBuilder: (college) => Text(college.name),
              )
            else
              AdvancedSingleObjectSelectionField<School, PersonEditError>(
                key: PersonEditWorkSectionKeys.school,
                field: form.school,
                label: 'المدرسة',
                translateError: PersonEditError.messageOf,
                listController: metadata.schools,
                onCreateCustom: metadata.createSchool,
                previewBuilder: (school) => Text(school.name),
              ),
          ] else
            AdvancedSingleObjectSelectionField<Qualification, PersonEditError>(
              key: PersonEditWorkSectionKeys.qualification,
              field: form.qualification,
              onChanged: form.chooseQualificationAndMaybeClearDiscipline,
              label: 'المؤهل',
              translateError: PersonEditError.messageOf,
              listController: metadata.qualifications,
              onCreateCustom: metadata.createQualification,
              previewBuilder: (qualification) => Text(qualification.name),
            ),
          if (form.asksForDiscipline)
            AdvancedSingleObjectSelectionField<Discipline, PersonEditError>(
              key: PersonEditWorkSectionKeys.discipline,
              field: form.discipline,
              onChanged: form.chooseDisciplineIfOffered,
              onCreated: form.chooseCreatedDisciplineIfStillLinked,
              label: 'التخصص',
              translateError: PersonEditError.messageOf,
              listController: (search) =>
                  metadata.disciplinesMatching(form.heldLinks, search),
              onCreateCustom: switch (form.linksForNewDiscipline) {
                DisciplineLinks(isEmpty: true) => null,
                final links => (name) => metadata.createDiscipline(
                  name,
                  linkedTo: links,
                ),
              },
              previewBuilder: (discipline) => Text(discipline.name),
            ),
          if (form.workStatus.fieldValue
              case WorkStatus.employed || WorkStatus.retired) ...[
            AdvancedSingleObjectSelectionField<Job, PersonEditError>(
              key: PersonEditWorkSectionKeys.job,
              field: form.job,
              label: 'الوظيفة',
              translateError: PersonEditError.messageOf,
              listController: metadata.jobs,
              onCreateCustom: metadata.createJob,
              previewBuilder: (job) => Text(job.name),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: AdvancedTextInput<PersonEditError>(
                key: PersonEditWorkSectionKeys.jobDescription,
                field: form.jobDescription,
                translateError: PersonEditError.messageOf,
                labelText: 'تفاصيل الوظيفة',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

abstract final class PersonEditWorkSectionKeys extends WidgetKeys {
  static const Key workStatus = ValueKey((
    PersonEditWorkSectionKeys,
    #workStatus,
  ));
  static const Key studyYear = ValueKey((
    PersonEditWorkSectionKeys,
    #studyYear,
  ));
  static const Key college = ValueKey((PersonEditWorkSectionKeys, #college));
  static const Key school = ValueKey((PersonEditWorkSectionKeys, #school));
  static const Key qualification = ValueKey((
    PersonEditWorkSectionKeys,
    #qualification,
  ));
  static const Key discipline = ValueKey((
    PersonEditWorkSectionKeys,
    #discipline,
  ));
  static const Key job = ValueKey((PersonEditWorkSectionKeys, #job));
  static const Key jobDescription = ValueKey((
    PersonEditWorkSectionKeys,
    #jobDescription,
  ));
}
