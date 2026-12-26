import 'package:church_admin/church_admin.dart';
import 'package:uuid/uuid.dart';

typedef MetadataListController<T extends ViewableWithID> =
    ViewableObjectListController<T> Function(Stream<String?> search);

class PersonMetadataCatalog {
  final MetadataDAO _metadata;
  final AnalyticsService _analyticsService;

  MetadataListController<StudyYear> get studyYears =>
      SearchableDaoListController.over(_metadata.studyYears);

  MetadataListController<College> get colleges =>
      SearchableDaoListController.over(_metadata.colleges);

  MetadataListController<School> get schools =>
      SearchableDaoListController.over(_metadata.schools);

  MetadataListController<Qualification> get qualifications =>
      SearchableDaoListController.over(_metadata.qualifications);

  MetadataListController<Job> get jobs =>
      SearchableDaoListController.over(_metadata.jobs);

  MetadataListController<Church> get churches =>
      SearchableDaoListController.over(_metadata.churches);

  MetadataListController<Father> get fathers =>
      SearchableDaoListController.over(_metadata.fathers);

  MetadataListController<ShammasLevel> get shammasLevels =>
      SearchableDaoListController.over(_metadata.shammasLevels);

  MetadataListController<PersonState> get personStates =>
      SearchableDaoListController.over(_metadata.personStates);

  MetadataListController<Hobby> get hobbies =>
      SearchableDaoListController.over(_metadata.hobbies);

  MetadataListController<Tag> get tags =>
      SearchableDaoListController.over(_metadata.tags);

  MetadataListController<PersonType> get personTypes =>
      SearchableDaoListController.over(_metadata.personTypes);

  const PersonMetadataCatalog(this._metadata, this._analyticsService);

  MetadataListController<Discipline> disciplinesMatching(
    DisciplineLinks links,
  ) =>
      (search) => ViewableObjectListController(
        objectsPaginatableStream: _metadata.disciplines.streamAll(
          searchQuery: search,
          where: Stream.value(links.filters),
        ),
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
