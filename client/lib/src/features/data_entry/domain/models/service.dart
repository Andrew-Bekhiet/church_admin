import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/models/local_date_time_converter.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/color_argb_value.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/color_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_range_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_time_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/functions_object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'service.freezed.dart';
part 'service.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'الخدمات')
class Service extends ViewableWithIDAndImage
    with _$Service
    implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField(label: 'الاسم')
  final String name;

  @QueryableField(label: 'السنة الدراسية: من')
  final StudyYear? studyYearFrom;

  @QueryableField(label: 'السنة الدراسية: إلى')
  final StudyYear? studyYearTo;

  final int? studyYearFromId;

  final int? studyYearToId;

  @QueryableField(label: 'الخدمة التالية')
  final Service? nextService;

  final String? nextServiceId;

  @QueryableField(label: 'الاجتماع الافتراضي')
  final Meeting? defaultMeeting;

  @override
  @JsonKey(fromJson: colorFromInt, toJson: colorToInt)
  @QueryableField(label: 'اللون')
  final Color? color;

  @LocalDateTimeConverter()
  @QueryableField(label: 'أخر تحديث للصورة')
  final DateTime? photoUpdatedAt;

  @override
  final String? blurhash;

  @QueryableField(label: 'الفصول')
  final List<Class>? classes;

  @QueryableField(label: 'المجموعات')
  final List<Group>? groups;

  @QueryableField(label: 'meetings')
  final List<Meeting>? meetings;

  @QueryableField(label: 'أخر تحديث البيانات')
  final LastRecordedByInfo? lastEdit;

  @JsonKey(fromJson: adminUsersFromJson, toJson: adminUsersToJson)
  @QueryableField.manyToMany(through: AdminOnData)
  final List<User>? adminUsers;

  @JsonKey(includeToJson: false)
  final bool userCanEdit;

  @override
  ObjectImageInfo get imageInfo =>
      FunctionsObjectImageInfo('services', id, lastUpdatedTime: photoUpdatedAt);

  @override
  String get typeName => AdvancedQueriesMetadata().service.name;

  const Service({
    required this.id,
    required this.name,
    this.userCanEdit = false,
    this.studyYearFrom,
    this.studyYearTo,
    this.studyYearFromId,
    this.studyYearToId,
    this.nextService,
    this.nextServiceId,
    this.defaultMeeting,
    this.color,
    this.photoUpdatedAt,
    this.blurhash,
    this.classes,
    this.groups,
    this.meetings,
    this.lastEdit,
    this.adminUsers,
  });

  factory Service.fromJson(Map<String, Object?> json) =>
      _$ServiceFromJson(json);

  @override
  Json toJson() => _$ServiceToJson(this);

  bool isOutsideStudyYearRangeOf(int grade) => switch (this) {
    Service(
      studyYearFrom: StudyYear(order: final minGrade),
      studyYearTo: StudyYear(order: final maxGrade),
    ) =>
      grade < minGrade || grade > maxGrade,
    Service(studyYearFrom: StudyYear(order: final minGrade)) =>
      grade < minGrade,
    Service(studyYearTo: StudyYear(order: final maxGrade)) => grade > maxGrade,
    _ => false,
  };

  Variables_Mutation_insertService toInsertInput() =>
      Variables_Mutation_insertService(
        newService: Input_ServicesInsertInput(
          name: name,
          studyYearFromId: studyYearFromId,
          studyYearToId: studyYearToId,
          nextServiceId: nextServiceId?.toUuid(),
          defaultMeeting: switch (defaultMeeting) {
            final meeting? => Input_HistoryMeetingsObjRelInsertInput(
              data: meeting.toInsertInput(),
            ),
            null => null,
          },
          color: color?.toARGB32(),
        ),
      );

  Variables_Mutation_updateService toUpdateInput(Service oldService) {
    Input_ServicesSetInput result = Input_ServicesSetInput();
    if (name != oldService.name) {
      result = result.copyWith(name: name);
    }
    if (studyYearFromId != oldService.studyYearFromId) {
      result = result.copyWith(studyYearFromId: studyYearFromId);
    }
    if (studyYearToId != oldService.studyYearToId) {
      result = result.copyWith(studyYearToId: studyYearToId);
    }
    if (nextServiceId != oldService.nextServiceId) {
      result = result.copyWith(nextServiceId: nextServiceId?.toUuid());
    }
    if (defaultMeeting?.id != oldService.defaultMeeting?.id) {
      result = result.copyWith(defaultMeetingId: defaultMeeting?.id.toUuid());
    }
    if (color != oldService.color) {
      result = result.copyWith(color: color?.toARGB32());
    }

    return Variables_Mutation_updateService(
      serviceId: id.toUuid(),
      newService: result,
    );
  }
}
