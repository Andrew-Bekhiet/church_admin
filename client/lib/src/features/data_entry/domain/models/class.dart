import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/models/local_date_time_converter.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/color_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_range_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_time_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/gender_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/functions_object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/gender.dart';
import 'package:church_admin/src/features/data_entry/domain/models/gender_is_male_converter.dart';
import 'package:church_admin/src/features/data_entry/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'class.freezed.dart';
part 'class.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'الفصول')
class Class extends ViewableWithIDAndImage
    with _$Class
    implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField(label: 'الاسم')
  final String name;

  @override
  @JsonKey(fromJson: colorFromInt, toJson: colorToInt)
  @QueryableField(label: 'اللون')
  final Color? color;

  @LocalDateTimeConverter()
  @QueryableField(label: 'أخر تحديث للصورة')
  final DateTime? photoUpdatedAt;

  @override
  final String? blurhash;

  @QueryableField(label: 'الخدمة')
  final Service? service;

  final String? serviceId;

  @QueryableField(label: 'السنة الدراسية')
  final StudyYear? studyYear;

  final int? serviceStudyYear;

  @QueryableField(label: 'السنة الدراسية: إلى')
  final StudyYear? studyYearTo;

  final int? serviceStudyYearTo;

  @GenderIsMaleConverter()
  @QueryableField(label: 'نوع المخدومين المسؤول عنهم')
  final Gender serviceGender;

  @QueryableField(label: 'أخر تحديث البيانات')
  final LastRecordedByInfo? lastEdit;

  @JsonKey(fromJson: adminUsersFromJson, toJson: adminUsersToJson)
  @QueryableField.manyToMany(through: AdminOnData)
  final List<User>? adminUsers;

  @JsonKey(includeToJson: false)
  final bool userCanEdit;

  @override
  ObjectImageInfo get imageInfo =>
      FunctionsObjectImageInfo('classes', id, lastUpdatedTime: photoUpdatedAt);

  @override
  String get typeName => AdvancedQueriesMetadata().$class.name;

  int? get studyYearFromOrder => studyYear?.order ?? serviceStudyYear;

  int? get studyYearToOrder =>
      studyYearTo?.order ?? serviceStudyYearTo ?? studyYearFromOrder;

  bool get spansStudyYearRange => studyYearFromOrder != studyYearToOrder;

  String? get studyYearRangeName => switch ((studyYear, studyYearTo)) {
    (final from?, final to?) when spansStudyYearRange =>
      '${from.name} - ${to.name}',
    (final from?, _) => from.name,
    _ => null,
  };

  const Class({
    required this.id,
    required this.name,
    this.userCanEdit = false,
    this.serviceGender = Gender.any,
    this.color,
    this.photoUpdatedAt,
    this.blurhash,
    this.service,
    this.serviceId,
    this.studyYear,
    this.serviceStudyYear,
    this.studyYearTo,
    this.serviceStudyYearTo,
    this.lastEdit,
    this.adminUsers,
  });

  factory Class.fromJson(Map<String, Object?> json) => _$ClassFromJson(json);

  @override
  Json toJson() => _$ClassToJson(this);

  Input_ClassesInsertInput toInsertInput() {
    return Input_ClassesInsertInput(
      name: name,
      color: colorToInt(color),
      serviceId: service?.id.toUuid() ?? serviceId?.toUuid(),
      serviceStudyYear: serviceStudyYear,
      serviceStudyYearTo: serviceStudyYearTo ?? serviceStudyYear,
      serviceGender: serviceGender.isMale,
    );
  }

  Input_ClassesSetInput toUpdateInput({
    required Class oldObject,
  }) {
    Input_ClassesSetInput result = Input_ClassesSetInput();

    if (name != oldObject.name) {
      result = result.copyWith(name: name);
    }

    if (color != oldObject.color) {
      result = result.copyWith(color: colorToInt(color));
    }

    if (service?.id != oldObject.service?.id) {
      result = result.copyWith(serviceId: service?.id.toUuid());
    }

    if (serviceStudyYear != oldObject.serviceStudyYear) {
      result = result.copyWith(serviceStudyYear: serviceStudyYear);
    }

    if (serviceStudyYearTo != oldObject.serviceStudyYearTo) {
      result = result.copyWith(serviceStudyYearTo: serviceStudyYearTo);
    }

    if (serviceGender != oldObject.serviceGender) {
      result = result.copyWith(serviceGender: serviceGender.isMale);
    }

    return result;
  }
}
