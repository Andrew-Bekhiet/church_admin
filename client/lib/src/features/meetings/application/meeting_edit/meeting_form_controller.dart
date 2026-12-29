import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years_dao.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/person_form_values.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_error.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_rights.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:collection/collection.dart';
import 'package:flutter/painting.dart' show Color;

class MeetingFormController extends AdvancedFormController {
  static const List<Gender> _gendersWidestFirst = [
    Gender.any,
    Gender.male,
    Gender.female,
  ];
  static const List<MeetingAudience> _audiencesWidestFirst = [
    MeetingAudience.personsAndServants,
    MeetingAudience.onlyPersons,
    MeetingAudience.onlyServants,
  ];

  final Meeting? savedMeeting;
  final Meeting initialMeeting;

  final MeetingEditRights _rights;
  final StudyYearsDAO _studyYearsDAO;

  late final List<StudyYear>? _onlyStudyYears = switch (serviceOfNewMeeting) {
    final service? => _rights.resolveStudyYearCreationRestriction(service),
    null => null,
  };

  late final name = AdvancedTextFieldController<MeetingEditError>(
    initialValue: initialMeeting.name,
    validator: filled(MeetingEditError.nameRequired),
  );
  late final studyYear = AdvancedFieldController<StudyYear?, MeetingEditError>(
    initialValue: initialMeeting.studyYear ?? _onlyStudyYears?.singleOrNull,
    validator: (studyYear) => mustChooseStudyYear && studyYear == null
        ? MeetingEditError.studyYearRequired
        : null,
  );
  late final AdvancedFieldController<Gender, MeetingEditError> gender =
      AdvancedFieldController(initialValue: _chooseAllowedGenderOrInitial());
  late final AdvancedFieldController<MeetingAudience?, MeetingEditError>
  audience = AdvancedFieldController(
    initialValue: _chooseAllowedAudienceOrInitial(),
  );
  late final color = AdvancedFieldController<Color?, MeetingEditError>(
    initialValue: initialMeeting.color,
  );
  late final showsCommunionCheckbox =
      AdvancedBooleanFieldController<MeetingEditError>(
        initialValue: initialMeeting.showKodasCheckbox,
      );

  Gender? _genderBeforeNarrowing;

  bool get isCreate => savedMeeting == null;

  Service? get serviceOfNewMeeting => isCreate ? initialMeeting.service : null;

  bool get mustChooseStudyYear => _onlyStudyYears != null;

  bool get wasModified => value.wasModified;

  MeetingFormController({
    required MeetingEditIntent intent,
    required this._rights,
    required this._studyYearsDAO,
  }) : savedMeeting = switch (intent) {
         UpdateMeeting(:final meeting) => meeting,
         CreateMeeting() => null,
       },
       initialMeeting = switch (intent) {
         UpdateMeeting(:final meeting) => meeting,
         CreateMeeting(:final blankMeeting) => blankMeeting,
       },
       super(
         debugName: 'meeting',
         validationMode: ValidationMode.onUserInteraction,
       ) {
    registerFields([
      name,
      audience,
      studyYear,
      gender,
      color,
      showsCommunionCheckbox,
    ]);
    if (serviceOfNewMeeting == null) return;

    addRelation(
      studyYear,
      (studyYear) => studyYear,
      (_) => _adjustGenderAndAudienceForRights(),
    );
    addRelation(
      gender,
      (gender) => gender,
      (_) {
        _genderBeforeNarrowing = null;
        _adjustAudienceForRights();
      },
    );
  }

  ViewableObjectListController<StudyYear> studyYearsMatching(
    Stream<String?> search,
  ) => ViewableObjectListController(
    objectsPaginatableStream: switch (_onlyStudyYears) {
      final studyYears? => PaginatableStream.simple(
        factory: (_) => Stream.value(
          PaginatableStreamResponse(data: studyYears),
        ),
      ),
      null => _studyYearsDAO.streamAll(
        where: Stream.value(_filtersToYearsOfService()),
      ),
    },
    filterStream: search,
  );

  bool mayChooseGender(Gender gender) =>
      MeetingAudience.values.any((audience) => _maySave(gender, audience));

  bool mayChooseAudience(MeetingAudience audience) =>
      _maySave(gender.fieldValue, audience);

  Meeting toMeeting() {
    final chosenStudyYear = studyYear.fieldValue;

    return initialMeeting.copyWith(
      name: PersonFormValues.text(initialMeeting.name, name.fieldValue),
      audience: audience.fieldValue ?? initialMeeting.audience,
      studyYear: chosenStudyYear,
      serviceStudyYear: chosenStudyYear?.order,
      serviceGender: gender.fieldValue,
      color: color.fieldValue,
      showKodasCheckbox: showsCommunionCheckbox.fieldValue,
    );
  }

  bool _maySave(Gender gender, MeetingAudience audience) =>
      switch ((studyYear.fieldValue, _onlyStudyYears)) {
        (null, final studyYears?) => studyYears,
        (final studyYear, _) => [studyYear],
      }.any(
        (studyYear) => _rights.maySave(
          initialMeeting.copyWith(
            audience: audience,
            serviceStudyYear: studyYear?.order,
            serviceGender: gender,
          ),
          saved: savedMeeting,
        ),
      );

  Gender _chooseAllowedGenderOrInitial({Gender? preferred}) => isCreate
      ? [?preferred, ..._gendersWidestFirst].firstWhereOrNull(
              mayChooseGender,
            ) ??
            initialMeeting.serviceGender
      : initialMeeting.serviceGender;

  MeetingAudience _chooseAllowedAudienceOrInitial({
    MeetingAudience? preferred,
  }) => isCreate
      ? [?preferred, ..._audiencesWidestFirst].firstWhereOrNull(
              mayChooseAudience,
            ) ??
            initialMeeting.audience
      : initialMeeting.audience;

  void _adjustGenderAndAudienceForRights() {
    final wanted = _genderBeforeNarrowing ?? gender.fieldValue;
    final allowed = _chooseAllowedGenderOrInitial(preferred: wanted);
    gender.setValue(allowed);
    _genderBeforeNarrowing = allowed == wanted ? null : wanted;
    _adjustAudienceForRights();
  }

  void _adjustAudienceForRights() => audience.setValue(
    _chooseAllowedAudienceOrInitial(preferred: audience.fieldValue),
  );

  List<Filter> _filtersToYearsOfService() => switch (initialMeeting.service) {
    Service(
      studyYearFrom: StudyYear(order: final from),
      studyYearTo: StudyYear(order: final to),
    ) =>
      [
        Filter(StudyYearFields().order, PrimitiveOperator.gte, from),
        Filter(StudyYearFields().order, PrimitiveOperator.lte, to),
      ],
    _ => const [],
  };
}
