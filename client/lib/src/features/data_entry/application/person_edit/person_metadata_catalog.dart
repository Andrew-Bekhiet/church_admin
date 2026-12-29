import 'package:church_admin/church_admin.dart';
import 'package:uuid/uuid.dart';

typedef MetadataListController<T extends ViewableWithID> =
    ViewableObjectListController<T> Function(Stream<String?> search);

class PersonMetadataCatalog {
  final MetadataDAO _metadata;
  final AnalyticsService _analyticsService;

  const PersonMetadataCatalog(this._metadata, this._analyticsService);

  ViewableObjectListController<StudyYear> studyYears(Stream<String?> search) =>
      SearchableDaoListController.over(_metadata.studyYears, search);

  ViewableObjectListController<College> colleges(Stream<String?> search) =>
      SearchableDaoListController.over(_metadata.colleges, search);

  ViewableObjectListController<School> schools(Stream<String?> search) =>
      SearchableDaoListController.over(_metadata.schools, search);

  ViewableObjectListController<Qualification> qualifications(
    Stream<String?> search,
  ) => SearchableDaoListController.over(_metadata.qualifications, search);

  ViewableObjectListController<Job> jobs(Stream<String?> search) =>
      SearchableDaoListController.over(_metadata.jobs, search);

  ViewableObjectListController<Church> churches(Stream<String?> search) =>
      SearchableDaoListController.over(_metadata.churches, search);

  ViewableObjectListController<Father> fathers(Stream<String?> search) =>
      SearchableDaoListController.over(_metadata.fathers, search);

  ViewableObjectListController<ShammasLevel> shammasLevels(
    Stream<String?> search,
  ) => SearchableDaoListController.over(_metadata.shammasLevels, search);

  ViewableObjectListController<PersonState> personStates(
    Stream<String?> search,
  ) => SearchableDaoListController.over(_metadata.personStates, search);

  ViewableObjectListController<Hobby> hobbies(Stream<String?> search) =>
      SearchableDaoListController.over(_metadata.hobbies, search);

  ViewableObjectListController<Tag> tags(Stream<String?> search) =>
      SearchableDaoListController.over(_metadata.tags, search);

  ViewableObjectListController<PersonType> personTypes(
    Stream<String?> search,
  ) => SearchableDaoListController.over(_metadata.personTypes, search);

  ViewableObjectListController<Discipline> disciplinesMatching(
    DisciplineLinks links,
    Stream<String?> search,
  ) => SearchableDaoListController.over(
    _metadata.disciplines,
    search,
    where: links.filters,
  );

  Future<College> createCollege(String name) => _trackOnceCreated(
    PickerObjectType.college,
    _metadata.colleges.createObject(
      newObject: College(id: const Uuid().v4(), name: name),
    ),
  );

  Future<School> createSchool(String name) => _trackOnceCreated(
    PickerObjectType.school,
    _metadata.schools.createObject(
      newObject: School(id: const Uuid().v4(), name: name),
    ),
  );

  Future<Qualification> createQualification(String name) => _trackOnceCreated(
    PickerObjectType.qualification,
    _metadata.qualifications.createObject(
      newObject: Qualification(id: const Uuid().v4(), name: name),
    ),
  );

  Future<Discipline> createDiscipline(
    String name, {
    required DisciplineLinks linkedTo,
  }) => _trackOnceCreated(
    PickerObjectType.discipline,
    _metadata.disciplines.createObject(
      newObject: Discipline(
        id: const Uuid().v4(),
        name: name,
        qualification: linkedTo.qualification,
        college: linkedTo.college,
      ),
    ),
  );

  Future<Job> createJob(String name) => _trackOnceCreated(
    PickerObjectType.job,
    _metadata.jobs.createObject(
      newObject: Job(id: const Uuid().v4(), name: name),
    ),
  );

  Future<Church> createChurch(String name) => _trackOnceCreated(
    PickerObjectType.church,
    _metadata.churches.createObject(
      newObject: Church(id: const Uuid().v4(), name: name),
    ),
  );

  Future<Father> createFather(String name) => _trackOnceCreated(
    PickerObjectType.father,
    _metadata.fathers.createObject(
      newObject: Father(id: const Uuid().v4(), name: name),
    ),
  );

  Future<Hobby> createHobby(String name) => _trackOnceCreated(
    PickerObjectType.hobby,
    _metadata.hobbies.createObject(
      newObject: Hobby(id: const Uuid().v4(), name: name),
    ),
  );

  Future<Tag> createTag(String name) => _trackOnceCreated(
    PickerObjectType.tag,
    _metadata.tags.createObject(
      newObject: Tag(id: const Uuid().v4(), name: name),
    ),
  );

  Future<PersonType> createPersonType(String name) => _trackOnceCreated(
    PickerObjectType.personType,
    _metadata.personTypes.createObject(
      newObject: PersonType(id: const Uuid().v4(), name: name),
    ),
  );

  Future<T> _trackOnceCreated<T>(
    PickerObjectType pickerObjectType,
    Future<T> creation,
  ) async {
    final created = await creation;
    _analyticsService.track(PickerCustomItemCreate(pickerObjectType));

    return created;
  }
}
