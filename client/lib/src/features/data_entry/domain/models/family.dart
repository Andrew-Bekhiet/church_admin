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
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/spatial_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:church_admin/src/features/data_checks/domain/models/has_data_check.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address_detail_fields.dart';
import 'package:church_admin/src/features/data_entry/domain/models/church.dart';
import 'package:church_admin/src/features/data_entry/domain/models/functions_object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/martial_status.dart';
import 'package:church_admin/src/features/data_entry/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/relationships/families_families.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'family.freezed.dart';
part 'family.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'العائلات', extensible: true)
class Family extends ViewableWithIDAndImage
    with _$Family
    implements SerializableExtra, HasDataCheck {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField(label: 'الاسم')
  final String name;

  @QueryableField(label: 'تفاصيل العنوان')
  final Address? address;

  @JsonKey(defaultValue: MartialStatus.married)
  @QueryableField(label: 'الحالة الاجتماعية')
  final MartialStatus status;

  @LocalDateTimeConverter()
  @QueryableField(label: 'تاريخ الزواج')
  final DateTime? marriageDate;

  @QueryableField(label: 'اسم الزوج المتوفي')
  final String? deceasedSpouseName;

  @QueryableField(label: 'الكنيسة')
  final Church? church;

  @QueryableField(label: 'ملاحظات')
  final String? notes;

  @override
  @JsonKey(fromJson: colorFromInt, toJson: colorToInt)
  @QueryableField(label: 'اللون')
  final Color? color;

  @LocalDateTimeConverter()
  @QueryableField(label: 'أخر تحديث للصورة')
  final DateTime? photoUpdatedAt;

  @override
  final String? blurhash;

  @JsonKey(fromJson: familyChildrenFromJson, toJson: familyChildrenToJson)
  @QueryableField.manyToMany(through: FamiliesFamilies, select: 'child')
  final List<Family>? children;

  @JsonKey(fromJson: familyParentsFromJson, toJson: familyParentsToJson)
  @QueryableField.manyToMany(through: FamiliesFamilies, select: 'parent')
  final List<Family>? parents;

  @JsonKey(defaultValue: <FamilyPhoneContact>[])
  final List<FamilyPhoneContact> contacts;

  @QueryableField(label: 'أخر تحديث البيانات')
  final LastRecordedByInfo? lastEdit;

  @QueryableField(label: 'أخر افتقاد')
  final LastRecordedByInfo? lastVisit;

  @QueryableField(label: 'آخر افتقاد للأب الكاهن')
  final LastRecordedByInfo? lastFatherVisit;

  @override
  @QueryableField(label: 'اكتمال البيانات')
  final DataCheck? dataCheck;

  @override
  @JsonKey(includeToJson: false)
  final bool userCanEdit;

  @QueryableField(label: 'الموقع')
  Point? get geolocation => address?.geolocation;

  @override
  ObjectImageInfo get imageInfo =>
      FunctionsObjectImageInfo('families', id, lastUpdatedTime: photoUpdatedAt);

  @override
  String get typeName => AdvancedQueriesMetadata().family.name;

  const Family({
    required this.id,
    required this.name,
    this.status = MartialStatus.married,
    this.userCanEdit = false,
    this.contacts = const [],
    this.address,
    this.marriageDate,
    this.deceasedSpouseName,
    this.church,
    this.notes,
    this.color,
    this.photoUpdatedAt,
    this.blurhash,
    this.children,
    this.parents,
    this.lastEdit,
    this.lastVisit,
    this.lastFatherVisit,
    this.dataCheck,
  });

  factory Family.fromJson(Map<String, Object?> json) => _$FamilyFromJson(json);

  @override
  Json toJson() => _$FamilyToJson(this);

  Input_FamiliesInsertInput toInsertInput() => Input_FamiliesInsertInput(
    name: name,
    address: switch (address) {
      final address? => Input_AddressesObjRelInsertInput(
        data: address.copyWith(family: null).toInsertInput(),
      ),
      null => null,
    },
    status: status.name,
    marriageDate:
        status == MartialStatus.widowed ||
            status == MartialStatus.widowedWithoutChildren
        ? null
        : marriageDate,
    deceasedSpouseName:
        status == MartialStatus.widowed ||
            status == MartialStatus.widowedWithoutChildren
        ? deceasedSpouseName
        : null,
    churchId: church?.id.toUuid(),
    notes: notes,
    color: colorToInt(color),
    unclaimedContacts: Input_ContactsArrRelInsertInput(
      data: contacts.map((f) => f.toInsertInput()).toList(),
    ),
    visitHistory: Input_HistoryVisitHistoryArrRelInsertInput(
      data: [
        if (lastVisit case final lastVisit?)
          Input_HistoryVisitHistoryInsertInput(
            isFatherVisit: false,
            table: 'families',
            time: lastVisit.time,
          ),
        if (lastFatherVisit case final lastFatherVisit?)
          Input_HistoryVisitHistoryInsertInput(
            isFatherVisit: true,
            table: 'families',
            time: lastFatherVisit.time,
          ),
      ],
    ),
  );

  Input_FamiliesSetInput toUpdateInput(Family oldFamily) {
    Input_FamiliesSetInput result = Input_FamiliesSetInput();

    if (name != oldFamily.name) {
      result = result.copyWith(
        name: name,
      );
    }

    if (notes != oldFamily.notes) {
      result = result.copyWith(
        notes: notes,
      );
    }

    if (church?.id != oldFamily.church?.id) {
      result = result.copyWith(
        churchId: church?.id.toUuid(),
      );
    }

    if (color != oldFamily.color) {
      result = result.copyWith(
        color: colorToInt(color),
      );
    }

    if (marriageDate != oldFamily.marriageDate) {
      result = result.copyWith(
        marriageDate: marriageDate,
      );
    }

    if (deceasedSpouseName != oldFamily.deceasedSpouseName) {
      result = result.copyWith(
        deceasedSpouseName: deceasedSpouseName,
      );
    }

    if (status != oldFamily.status) {
      result = result.copyWith(
        status: status.name,
        marriageDate:
            status == MartialStatus.widowed ||
                status == MartialStatus.widowedWithoutChildren
            ? null
            : marriageDate,
        deceasedSpouseName:
            status == MartialStatus.widowed ||
                status == MartialStatus.widowedWithoutChildren
            ? deceasedSpouseName
            : null,
      );
    }

    return result;
  }
}

class FamilyFields extends _FamilyFields with AddressDetailFields {
  @override
  FieldMetadata<Point> get geolocation =>
      address.redirectTo(AddressFields().geolocation, isExpandable: false);

  @override
  List<FieldMetadata<Object>> get allFields =>
      withAddressDetailFields(super.allFields);

  @override
  Map<String, FieldMetadata<Object>> get allFieldsByName =>
      withAddressDetailFieldsByName(super.allFieldsByName);

  FamilyFields();
}

List<Family>? familyChildrenFromJson(List<dynamic>? data) => data
    ?.map((e) => Family.fromJson((e as Map)['child'] as Map<String, Object?>))
    .toList();
List<Json>? familyChildrenToJson(List<Family>? hobbies) =>
    hobbies?.map((e) => {'child': e.toJson()}).toList();

List<Family>? familyParentsFromJson(List<dynamic>? data) => data
    ?.map((e) => Family.fromJson((e as Map)['parent'] as Map<String, Object?>))
    .toList();
List<Json>? familyParentsToJson(List<Family>? hobbies) =>
    hobbies?.map((e) => {'parent': e.toJson()}).toList();
