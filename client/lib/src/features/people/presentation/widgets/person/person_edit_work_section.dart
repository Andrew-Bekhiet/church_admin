import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_dropdown_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_work_form_controller.dart';
import 'package:church_admin/src/features/people/domain/models/college.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:church_admin/src/features/people/domain/models/discipline_links.dart';
import 'package:church_admin/src/features/people/domain/models/job.dart';
import 'package:church_admin/src/features/people/domain/models/qualification.dart';
import 'package:church_admin/src/features/people/domain/models/school.dart';
import 'package:church_admin/src/features/people/domain/models/work_status.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_error.dart';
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
    final texts = Translations.of(context).people;

    return ListenableBuilder(
      listenable: Listenable.merge([
        form.workStatus,
        form.studyYear,
        form.college,
        form.qualification,
        form.discipline,
      ]),
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdvancedDropdownField<WorkStatus, PersonEditError>(
            key: PersonEditWorkSectionKeys.workStatus,
            field: form.workStatus,
            label: texts.personFields.workStatus,
            options: WorkStatus.values,
            translateError: (error) =>
                Translations.of(context).people.editError(error: error),
          ),
          if (form.isStudent) ...[
            AdvancedSingleObjectSelectionField<StudyYear, PersonEditError>(
              key: PersonEditWorkSectionKeys.studyYear,
              field: form.studyYear,
              label: texts.personFields.studyYear,
              translateError: (error) =>
                  Translations.of(context).people.editError(error: error),
              listController: metadata.studyYears,
              previewBuilder: (studyYear) => Text(studyYear.name),
            ),
            if (form.isUniversityStudent)
              AdvancedSingleObjectSelectionField<College, PersonEditError>(
                key: PersonEditWorkSectionKeys.college,
                field: form.college,
                onChanged: form.chooseCollegeAndMaybeClearDiscipline,
                label: texts.personFields.college,
                translateError: (error) =>
                    Translations.of(context).people.editError(error: error),
                listController: metadata.colleges,
                onCreateCustom: metadata.createCollege,
                previewBuilder: (college) => Text(college.name),
              )
            else
              AdvancedSingleObjectSelectionField<School, PersonEditError>(
                key: PersonEditWorkSectionKeys.school,
                field: form.school,
                label: texts.personFields.school,
                translateError: (error) =>
                    Translations.of(context).people.editError(error: error),
                listController: metadata.schools,
                onCreateCustom: metadata.createSchool,
                previewBuilder: (school) => Text(school.name),
              ),
          ] else
            AdvancedSingleObjectSelectionField<Qualification, PersonEditError>(
              key: PersonEditWorkSectionKeys.qualification,
              field: form.qualification,
              onChanged: form.chooseQualificationAndMaybeClearDiscipline,
              label: texts.personFields.qualification,
              translateError: (error) =>
                  Translations.of(context).people.editError(error: error),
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
              label: texts.personFields.discipline,
              translateError: (error) =>
                  Translations.of(context).people.editError(error: error),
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
              label: texts.personFields.job,
              translateError: (error) =>
                  Translations.of(context).people.editError(error: error),
              listController: metadata.jobs,
              onCreateCustom: metadata.createJob,
              previewBuilder: (job) => Text(job.name),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: AdvancedTextInput<PersonEditError>(
                key: PersonEditWorkSectionKeys.jobDescription,
                field: form.jobDescription,
                translateError: (error) =>
                    Translations.of(context).people.editError(error: error),
                labelText: texts.personFields.jobDescription,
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
