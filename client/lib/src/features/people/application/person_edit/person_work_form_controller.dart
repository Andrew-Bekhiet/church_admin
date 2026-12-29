import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/person_form_values.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_form_section.dart';
import 'package:church_admin/src/features/people/domain/models/college.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:church_admin/src/features/people/domain/models/discipline_answer.dart';
import 'package:church_admin/src/features/people/domain/models/discipline_links.dart';
import 'package:church_admin/src/features/people/domain/models/job.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/person_derived_data.dart';
import 'package:church_admin/src/features/people/domain/models/qualification.dart';
import 'package:church_admin/src/features/people/domain/models/school.dart';
import 'package:church_admin/src/features/people/domain/models/work_status.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_error.dart';

class PersonWorkFormController extends AdvancedFormController
    implements PersonFormSection {
  final Person _person;

  late Qualification? _latestHeldQualification = _person.qualification;
  late College? _latestHeldCollege = _person.college;

  late final workStatus = AdvancedFieldController<WorkStatus?, PersonEditError>(
    initialValue: _person.workStatus,
  );
  late final studyYear = AdvancedFieldController<StudyYear?, PersonEditError>(
    initialValue: _person.studyYear,
  );
  late final college = AdvancedFieldController<College?, PersonEditError>(
    initialValue: _person.college,
  );
  late final school = AdvancedFieldController<School?, PersonEditError>(
    initialValue: _person.school,
  );
  late final qualification =
      AdvancedFieldController<Qualification?, PersonEditError>(
        initialValue: _person.qualification,
      );
  late final discipline = AdvancedFieldController<Discipline?, PersonEditError>(
    initialValue: _person.discipline,
  );
  late final job = AdvancedFieldController<Job?, PersonEditError>(
    initialValue: _person.job,
  );
  late final jobDescription = AdvancedTextFieldController<PersonEditError>(
    initialValue: _person.jobDescription ?? '',
  );

  bool get isStudent => workStatus.fieldValue == WorkStatus.student;

  bool get isUniversityStudent => _editedPerson.isUniversityStudent;

  DisciplineLinks get heldLinks => DisciplineLinks(
    qualification: qualification.fieldValue,
    college: college.fieldValue,
  );

  DisciplineLinks get linksForNewDiscipline => DisciplineLinks(
    qualification: isStudent ? null : qualification.fieldValue,
    college: isUniversityStudent ? college.fieldValue : null,
  );

  bool get asksForDiscipline =>
      _editedPerson.canHaveDiscipline &&
      (!heldLinks.isEmpty || discipline.fieldValue != null);

  DisciplineAnswer get disciplineAnswer =>
      switch ((_person.discipline?.id, discipline.fieldValue?.id)) {
        _ when !asksForDiscipline => DisciplineAnswer.notAsked,
        (null, null) => DisciplineAnswer.leftEmpty,
        (_, null) => DisciplineAnswer.removed,
        (final before, final now) when before == now => DisciplineAnswer.kept,
        _ => DisciplineAnswer.chosen,
      };

  Person get _editedPerson => editedVersionOf(_person);

  PersonWorkFormController({required this._person}) : super(debugName: 'work') {
    registerFields([
      workStatus,
      studyYear,
      college,
      school,
      qualification,
      discipline,
      job,
      jobDescription,
    ]);
  }

  void chooseQualificationAndMaybeClearDiscipline(Qualification? chosen) {
    qualification.setValue(chosen);
    if (chosen == null) return;

    _clearDisciplineIfLinkedOnlyTo(
      DisciplineLinks(qualification: _latestHeldQualification),
    );
    _latestHeldQualification = chosen;
  }

  void chooseCollegeAndMaybeClearDiscipline(College? chosen) {
    college.setValue(chosen);
    if (chosen == null) return;

    _clearDisciplineIfLinkedOnlyTo(
      DisciplineLinks(college: _latestHeldCollege),
    );
    _latestHeldCollege = chosen;
  }

  void chooseDisciplineIfOffered(Discipline? chosen) {
    final isOffered =
        chosen == null || heldLinks.isEmpty || heldLinks.matches(chosen);

    if (isOffered) discipline.setValue(chosen);
  }

  void chooseCreatedDisciplineIfStillLinked(Discipline created) {
    if (linksForNewDiscipline.matches(created)) {
      discipline.setValue(created);
    }
  }

  void _clearDisciplineIfLinkedOnlyTo(DisciplineLinks replacedLinks) {
    final chosen = discipline.fieldValue;
    if (chosen == null) return;

    if (replacedLinks.matches(chosen) && !heldLinks.matches(chosen)) {
      discipline.setValue(null);
    }
  }

  @override
  Person editedVersionOf(Person person) => person.copyWith(
    workStatus: workStatus.fieldValue,
    studyYear: studyYear.fieldValue,
    studyYearId: studyYear.fieldValue?.order,
    college: college.fieldValue,
    collegeId: college.fieldValue?.id,
    school: school.fieldValue,
    schoolId: school.fieldValue?.id,
    qualification: qualification.fieldValue,
    qualificationId: qualification.fieldValue?.id,
    discipline: discipline.fieldValue,
    disciplineId: discipline.fieldValue?.id,
    job: job.fieldValue,
    jobId: job.fieldValue?.id,
    jobDescription: PersonFormValues.optionalText(
      _person.jobDescription,
      jobDescription.fieldValue,
    ),
  );
}
