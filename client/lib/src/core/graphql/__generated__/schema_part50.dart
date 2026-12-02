// Part 50 of the schema
part of "schema.graphql.dart";

abstract class CopyWith_Input_StoreFilterId<TRes> {
  factory CopyWith_Input_StoreFilterId(
    Input_StoreFilterId instance,
    TRes Function(Input_StoreFilterId) then,
  ) = _CopyWithImpl_Input_StoreFilterId;

  factory CopyWith_Input_StoreFilterId.stub(TRes res) =
      _CopyWithStubImpl_Input_StoreFilterId;

  TRes call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
  });
}

class _CopyWithImpl_Input_StoreFilterId<TRes>
    implements CopyWith_Input_StoreFilterId<TRes> {
  _CopyWithImpl_Input_StoreFilterId(this._instance, this._then);

  final Input_StoreFilterId _instance;

  final TRes Function(Input_StoreFilterId) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? isNil = _undefined,
    Object? eq = _undefined,
    Object? notEq = _undefined,
    Object? $in = _undefined,
    Object? lessThan = _undefined,
    Object? greaterThan = _undefined,
    Object? lessThanOrEqual = _undefined,
    Object? greaterThanOrEqual = _undefined,
    Object? isDistinctFrom = _undefined,
    Object? isNotDistinctFrom = _undefined,
  }) => _then(
    Input_StoreFilterId._({
      ..._instance._$data,
      if (isNil != _undefined) 'isNil': (isNil as bool?),
      if (eq != _undefined) 'eq': (eq as String?),
      if (notEq != _undefined) 'notEq': (notEq as String?),
      if ($in != _undefined) 'in': ($in as List<String>?),
      if (lessThan != _undefined) 'lessThan': (lessThan as String?),
      if (greaterThan != _undefined) 'greaterThan': (greaterThan as String?),
      if (lessThanOrEqual != _undefined)
        'lessThanOrEqual': (lessThanOrEqual as String?),
      if (greaterThanOrEqual != _undefined)
        'greaterThanOrEqual': (greaterThanOrEqual as String?),
      if (isDistinctFrom != _undefined)
        'isDistinctFrom': (isDistinctFrom as String?),
      if (isNotDistinctFrom != _undefined)
        'isNotDistinctFrom': (isNotDistinctFrom as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_StoreFilterId<TRes>
    implements CopyWith_Input_StoreFilterId<TRes> {
  _CopyWithStubImpl_Input_StoreFilterId(this._res);

  TRes _res;

  call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
  }) => _res;
}

class Input_StoreFilterInput {
  factory Input_StoreFilterInput({
    List<Input_StoreFilterInput>? and,
    List<Input_StoreFilterInput>? or,
    List<Input_StoreFilterInput>? not,
    Input_StoreFilterId? id,
    Input_StoreFilterName? name,
    Input_StoreFilterAdminFamilyId? adminFamilyId,
    Input_StoreFilterColor? color,
    Input_StoreFilterPhotoUpdatedAt? photoUpdatedAt,
    Input_StoreFilterBlurhash? blurhash,
    Input_FamilyFilterInput? adminFamily,
    Input_AddressFilterInput? address,
    Input_LatestEditFilterInput? latestEdit,
    Input_EditFilterInput? edits,
    Input_LatestVisitFilterInput? latestVisit,
    Input_VisitFilterInput? visits,
    Input_StoreFilterAddressAreaName? addressAreaName,
    Input_StoreFilterAddressStreetName? addressStreetName,
    Input_StoreFilterAddressDistrictName? addressDistrictName,
    Input_StoreFilterAddressFullAddressText? addressFullAddressText,
    Input_StoreFilterAddressHouseCode? addressHouseCode,
    Input_StoreFilterAddressSubstreetName? addressSubstreetName,
    Input_StoreFilterAddressSpecialLandmark? addressSpecialLandmark,
    Input_StoreFilterAddressStoreyNumber? addressStoreyNumber,
    Input_StoreFilterAddressApartmentNumber? addressApartmentNumber,
    Input_StoreFilterAddressGeolocation? addressGeolocation,
    Input_StoreFilterAddressFamilyName? addressFamilyName,
    Input_StoreFilterAddressStoreName? addressStoreName,
    Input_StoreFilterAdminFamilyName? adminFamilyName,
    Input_StoreFilterLastEdit? lastEdit,
    Input_StoreFilterLastEditUserName? lastEditUserName,
    Input_StoreFilterUserCanEdit? userCanEdit,
    Input_StoreFilterWithinPolygon? withinPolygon,
  }) => Input_StoreFilterInput._({
    if (and != null) r'and': and,
    if (or != null) r'or': or,
    if (not != null) r'not': not,
    if (id != null) r'id': id,
    if (name != null) r'name': name,
    if (adminFamilyId != null) r'adminFamilyId': adminFamilyId,
    if (color != null) r'color': color,
    if (photoUpdatedAt != null) r'photoUpdatedAt': photoUpdatedAt,
    if (blurhash != null) r'blurhash': blurhash,
    if (adminFamily != null) r'adminFamily': adminFamily,
    if (address != null) r'address': address,
    if (latestEdit != null) r'latestEdit': latestEdit,
    if (edits != null) r'edits': edits,
    if (latestVisit != null) r'latestVisit': latestVisit,
    if (visits != null) r'visits': visits,
    if (addressAreaName != null) r'addressAreaName': addressAreaName,
    if (addressStreetName != null) r'addressStreetName': addressStreetName,
    if (addressDistrictName != null)
      r'addressDistrictName': addressDistrictName,
    if (addressFullAddressText != null)
      r'addressFullAddressText': addressFullAddressText,
    if (addressHouseCode != null) r'addressHouseCode': addressHouseCode,
    if (addressSubstreetName != null)
      r'addressSubstreetName': addressSubstreetName,
    if (addressSpecialLandmark != null)
      r'addressSpecialLandmark': addressSpecialLandmark,
    if (addressStoreyNumber != null)
      r'addressStoreyNumber': addressStoreyNumber,
    if (addressApartmentNumber != null)
      r'addressApartmentNumber': addressApartmentNumber,
    if (addressGeolocation != null) r'addressGeolocation': addressGeolocation,
    if (addressFamilyName != null) r'addressFamilyName': addressFamilyName,
    if (addressStoreName != null) r'addressStoreName': addressStoreName,
    if (adminFamilyName != null) r'adminFamilyName': adminFamilyName,
    if (lastEdit != null) r'lastEdit': lastEdit,
    if (lastEditUserName != null) r'lastEditUserName': lastEditUserName,
    if (userCanEdit != null) r'userCanEdit': userCanEdit,
    if (withinPolygon != null) r'withinPolygon': withinPolygon,
  });

  Input_StoreFilterInput._(this._$data);

  factory Input_StoreFilterInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('and')) {
      final l$and = data['and'];
      result$data['and'] = (l$and as List<dynamic>?)
          ?.map(
            (e) => Input_StoreFilterInput.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
    }
    if (data.containsKey('or')) {
      final l$or = data['or'];
      result$data['or'] = (l$or as List<dynamic>?)
          ?.map(
            (e) => Input_StoreFilterInput.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
    }
    if (data.containsKey('not')) {
      final l$not = data['not'];
      result$data['not'] = (l$not as List<dynamic>?)
          ?.map(
            (e) => Input_StoreFilterInput.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
    }
    if (data.containsKey('id')) {
      final l$id = data['id'];
      result$data['id'] = l$id == null
          ? null
          : Input_StoreFilterId.fromJson((l$id as Map<String, dynamic>));
    }
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = l$name == null
          ? null
          : Input_StoreFilterName.fromJson((l$name as Map<String, dynamic>));
    }
    if (data.containsKey('adminFamilyId')) {
      final l$adminFamilyId = data['adminFamilyId'];
      result$data['adminFamilyId'] = l$adminFamilyId == null
          ? null
          : Input_StoreFilterAdminFamilyId.fromJson(
              (l$adminFamilyId as Map<String, dynamic>),
            );
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = l$color == null
          ? null
          : Input_StoreFilterColor.fromJson((l$color as Map<String, dynamic>));
    }
    if (data.containsKey('photoUpdatedAt')) {
      final l$photoUpdatedAt = data['photoUpdatedAt'];
      result$data['photoUpdatedAt'] = l$photoUpdatedAt == null
          ? null
          : Input_StoreFilterPhotoUpdatedAt.fromJson(
              (l$photoUpdatedAt as Map<String, dynamic>),
            );
    }
    if (data.containsKey('blurhash')) {
      final l$blurhash = data['blurhash'];
      result$data['blurhash'] = l$blurhash == null
          ? null
          : Input_StoreFilterBlurhash.fromJson(
              (l$blurhash as Map<String, dynamic>),
            );
    }
    if (data.containsKey('adminFamily')) {
      final l$adminFamily = data['adminFamily'];
      result$data['adminFamily'] = l$adminFamily == null
          ? null
          : Input_FamilyFilterInput.fromJson(
              (l$adminFamily as Map<String, dynamic>),
            );
    }
    if (data.containsKey('address')) {
      final l$address = data['address'];
      result$data['address'] = l$address == null
          ? null
          : Input_AddressFilterInput.fromJson(
              (l$address as Map<String, dynamic>),
            );
    }
    if (data.containsKey('latestEdit')) {
      final l$latestEdit = data['latestEdit'];
      result$data['latestEdit'] = l$latestEdit == null
          ? null
          : Input_LatestEditFilterInput.fromJson(
              (l$latestEdit as Map<String, dynamic>),
            );
    }
    if (data.containsKey('edits')) {
      final l$edits = data['edits'];
      result$data['edits'] = l$edits == null
          ? null
          : Input_EditFilterInput.fromJson((l$edits as Map<String, dynamic>));
    }
    if (data.containsKey('latestVisit')) {
      final l$latestVisit = data['latestVisit'];
      result$data['latestVisit'] = l$latestVisit == null
          ? null
          : Input_LatestVisitFilterInput.fromJson(
              (l$latestVisit as Map<String, dynamic>),
            );
    }
    if (data.containsKey('visits')) {
      final l$visits = data['visits'];
      result$data['visits'] = l$visits == null
          ? null
          : Input_VisitFilterInput.fromJson((l$visits as Map<String, dynamic>));
    }
    if (data.containsKey('addressAreaName')) {
      final l$addressAreaName = data['addressAreaName'];
      result$data['addressAreaName'] = l$addressAreaName == null
          ? null
          : Input_StoreFilterAddressAreaName.fromJson(
              (l$addressAreaName as Map<String, dynamic>),
            );
    }
    if (data.containsKey('addressStreetName')) {
      final l$addressStreetName = data['addressStreetName'];
      result$data['addressStreetName'] = l$addressStreetName == null
          ? null
          : Input_StoreFilterAddressStreetName.fromJson(
              (l$addressStreetName as Map<String, dynamic>),
            );
    }
    if (data.containsKey('addressDistrictName')) {
      final l$addressDistrictName = data['addressDistrictName'];
      result$data['addressDistrictName'] = l$addressDistrictName == null
          ? null
          : Input_StoreFilterAddressDistrictName.fromJson(
              (l$addressDistrictName as Map<String, dynamic>),
            );
    }
    if (data.containsKey('addressFullAddressText')) {
      final l$addressFullAddressText = data['addressFullAddressText'];
      result$data['addressFullAddressText'] = l$addressFullAddressText == null
          ? null
          : Input_StoreFilterAddressFullAddressText.fromJson(
              (l$addressFullAddressText as Map<String, dynamic>),
            );
    }
    if (data.containsKey('addressHouseCode')) {
      final l$addressHouseCode = data['addressHouseCode'];
      result$data['addressHouseCode'] = l$addressHouseCode == null
          ? null
          : Input_StoreFilterAddressHouseCode.fromJson(
              (l$addressHouseCode as Map<String, dynamic>),
            );
    }
    if (data.containsKey('addressSubstreetName')) {
      final l$addressSubstreetName = data['addressSubstreetName'];
      result$data['addressSubstreetName'] = l$addressSubstreetName == null
          ? null
          : Input_StoreFilterAddressSubstreetName.fromJson(
              (l$addressSubstreetName as Map<String, dynamic>),
            );
    }
    if (data.containsKey('addressSpecialLandmark')) {
      final l$addressSpecialLandmark = data['addressSpecialLandmark'];
      result$data['addressSpecialLandmark'] = l$addressSpecialLandmark == null
          ? null
          : Input_StoreFilterAddressSpecialLandmark.fromJson(
              (l$addressSpecialLandmark as Map<String, dynamic>),
            );
    }
    if (data.containsKey('addressStoreyNumber')) {
      final l$addressStoreyNumber = data['addressStoreyNumber'];
      result$data['addressStoreyNumber'] = l$addressStoreyNumber == null
          ? null
          : Input_StoreFilterAddressStoreyNumber.fromJson(
              (l$addressStoreyNumber as Map<String, dynamic>),
            );
    }
    if (data.containsKey('addressApartmentNumber')) {
      final l$addressApartmentNumber = data['addressApartmentNumber'];
      result$data['addressApartmentNumber'] = l$addressApartmentNumber == null
          ? null
          : Input_StoreFilterAddressApartmentNumber.fromJson(
              (l$addressApartmentNumber as Map<String, dynamic>),
            );
    }
    if (data.containsKey('addressGeolocation')) {
      final l$addressGeolocation = data['addressGeolocation'];
      result$data['addressGeolocation'] = l$addressGeolocation == null
          ? null
          : Input_StoreFilterAddressGeolocation.fromJson(
              (l$addressGeolocation as Map<String, dynamic>),
            );
    }
    if (data.containsKey('addressFamilyName')) {
      final l$addressFamilyName = data['addressFamilyName'];
      result$data['addressFamilyName'] = l$addressFamilyName == null
          ? null
          : Input_StoreFilterAddressFamilyName.fromJson(
              (l$addressFamilyName as Map<String, dynamic>),
            );
    }
    if (data.containsKey('addressStoreName')) {
      final l$addressStoreName = data['addressStoreName'];
      result$data['addressStoreName'] = l$addressStoreName == null
          ? null
          : Input_StoreFilterAddressStoreName.fromJson(
              (l$addressStoreName as Map<String, dynamic>),
            );
    }
    if (data.containsKey('adminFamilyName')) {
      final l$adminFamilyName = data['adminFamilyName'];
      result$data['adminFamilyName'] = l$adminFamilyName == null
          ? null
          : Input_StoreFilterAdminFamilyName.fromJson(
              (l$adminFamilyName as Map<String, dynamic>),
            );
    }
    if (data.containsKey('lastEdit')) {
      final l$lastEdit = data['lastEdit'];
      result$data['lastEdit'] = l$lastEdit == null
          ? null
          : Input_StoreFilterLastEdit.fromJson(
              (l$lastEdit as Map<String, dynamic>),
            );
    }
    if (data.containsKey('lastEditUserName')) {
      final l$lastEditUserName = data['lastEditUserName'];
      result$data['lastEditUserName'] = l$lastEditUserName == null
          ? null
          : Input_StoreFilterLastEditUserName.fromJson(
              (l$lastEditUserName as Map<String, dynamic>),
            );
    }
    if (data.containsKey('userCanEdit')) {
      final l$userCanEdit = data['userCanEdit'];
      result$data['userCanEdit'] = l$userCanEdit == null
          ? null
          : Input_StoreFilterUserCanEdit.fromJson(
              (l$userCanEdit as Map<String, dynamic>),
            );
    }
    if (data.containsKey('withinPolygon')) {
      final l$withinPolygon = data['withinPolygon'];
      result$data['withinPolygon'] = l$withinPolygon == null
          ? null
          : Input_StoreFilterWithinPolygon.fromJson(
              (l$withinPolygon as Map<String, dynamic>),
            );
    }
    return Input_StoreFilterInput._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_StoreFilterInput>? get and =>
      (_$data['and'] as List<Input_StoreFilterInput>?);

  List<Input_StoreFilterInput>? get or =>
      (_$data['or'] as List<Input_StoreFilterInput>?);

  List<Input_StoreFilterInput>? get not =>
      (_$data['not'] as List<Input_StoreFilterInput>?);

  Input_StoreFilterId? get id => (_$data['id'] as Input_StoreFilterId?);

  Input_StoreFilterName? get name => (_$data['name'] as Input_StoreFilterName?);

  Input_StoreFilterAdminFamilyId? get adminFamilyId =>
      (_$data['adminFamilyId'] as Input_StoreFilterAdminFamilyId?);

  Input_StoreFilterColor? get color =>
      (_$data['color'] as Input_StoreFilterColor?);

  Input_StoreFilterPhotoUpdatedAt? get photoUpdatedAt =>
      (_$data['photoUpdatedAt'] as Input_StoreFilterPhotoUpdatedAt?);

  Input_StoreFilterBlurhash? get blurhash =>
      (_$data['blurhash'] as Input_StoreFilterBlurhash?);

  Input_FamilyFilterInput? get adminFamily =>
      (_$data['adminFamily'] as Input_FamilyFilterInput?);

  Input_AddressFilterInput? get address =>
      (_$data['address'] as Input_AddressFilterInput?);

  Input_LatestEditFilterInput? get latestEdit =>
      (_$data['latestEdit'] as Input_LatestEditFilterInput?);

  Input_EditFilterInput? get edits =>
      (_$data['edits'] as Input_EditFilterInput?);

  Input_LatestVisitFilterInput? get latestVisit =>
      (_$data['latestVisit'] as Input_LatestVisitFilterInput?);

  Input_VisitFilterInput? get visits =>
      (_$data['visits'] as Input_VisitFilterInput?);

  Input_StoreFilterAddressAreaName? get addressAreaName =>
      (_$data['addressAreaName'] as Input_StoreFilterAddressAreaName?);

  Input_StoreFilterAddressStreetName? get addressStreetName =>
      (_$data['addressStreetName'] as Input_StoreFilterAddressStreetName?);

  Input_StoreFilterAddressDistrictName? get addressDistrictName =>
      (_$data['addressDistrictName'] as Input_StoreFilterAddressDistrictName?);

  Input_StoreFilterAddressFullAddressText? get addressFullAddressText =>
      (_$data['addressFullAddressText']
          as Input_StoreFilterAddressFullAddressText?);

  Input_StoreFilterAddressHouseCode? get addressHouseCode =>
      (_$data['addressHouseCode'] as Input_StoreFilterAddressHouseCode?);

  Input_StoreFilterAddressSubstreetName? get addressSubstreetName =>
      (_$data['addressSubstreetName']
          as Input_StoreFilterAddressSubstreetName?);

  Input_StoreFilterAddressSpecialLandmark? get addressSpecialLandmark =>
      (_$data['addressSpecialLandmark']
          as Input_StoreFilterAddressSpecialLandmark?);

  Input_StoreFilterAddressStoreyNumber? get addressStoreyNumber =>
      (_$data['addressStoreyNumber'] as Input_StoreFilterAddressStoreyNumber?);

  Input_StoreFilterAddressApartmentNumber? get addressApartmentNumber =>
      (_$data['addressApartmentNumber']
          as Input_StoreFilterAddressApartmentNumber?);

  Input_StoreFilterAddressGeolocation? get addressGeolocation =>
      (_$data['addressGeolocation'] as Input_StoreFilterAddressGeolocation?);

  Input_StoreFilterAddressFamilyName? get addressFamilyName =>
      (_$data['addressFamilyName'] as Input_StoreFilterAddressFamilyName?);

  Input_StoreFilterAddressStoreName? get addressStoreName =>
      (_$data['addressStoreName'] as Input_StoreFilterAddressStoreName?);

  Input_StoreFilterAdminFamilyName? get adminFamilyName =>
      (_$data['adminFamilyName'] as Input_StoreFilterAdminFamilyName?);

  Input_StoreFilterLastEdit? get lastEdit =>
      (_$data['lastEdit'] as Input_StoreFilterLastEdit?);

  Input_StoreFilterLastEditUserName? get lastEditUserName =>
      (_$data['lastEditUserName'] as Input_StoreFilterLastEditUserName?);

  Input_StoreFilterUserCanEdit? get userCanEdit =>
      (_$data['userCanEdit'] as Input_StoreFilterUserCanEdit?);

  Input_StoreFilterWithinPolygon? get withinPolygon =>
      (_$data['withinPolygon'] as Input_StoreFilterWithinPolygon?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('and')) {
      final l$and = and;
      result$data['and'] = l$and?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('or')) {
      final l$or = or;
      result$data['or'] = l$or?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('not')) {
      final l$not = not;
      result$data['not'] = l$not?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('id')) {
      final l$id = id;
      result$data['id'] = l$id?.toJson();
    }
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name?.toJson();
    }
    if (_$data.containsKey('adminFamilyId')) {
      final l$adminFamilyId = adminFamilyId;
      result$data['adminFamilyId'] = l$adminFamilyId?.toJson();
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color?.toJson();
    }
    if (_$data.containsKey('photoUpdatedAt')) {
      final l$photoUpdatedAt = photoUpdatedAt;
      result$data['photoUpdatedAt'] = l$photoUpdatedAt?.toJson();
    }
    if (_$data.containsKey('blurhash')) {
      final l$blurhash = blurhash;
      result$data['blurhash'] = l$blurhash?.toJson();
    }
    if (_$data.containsKey('adminFamily')) {
      final l$adminFamily = adminFamily;
      result$data['adminFamily'] = l$adminFamily?.toJson();
    }
    if (_$data.containsKey('address')) {
      final l$address = address;
      result$data['address'] = l$address?.toJson();
    }
    if (_$data.containsKey('latestEdit')) {
      final l$latestEdit = latestEdit;
      result$data['latestEdit'] = l$latestEdit?.toJson();
    }
    if (_$data.containsKey('edits')) {
      final l$edits = edits;
      result$data['edits'] = l$edits?.toJson();
    }
    if (_$data.containsKey('latestVisit')) {
      final l$latestVisit = latestVisit;
      result$data['latestVisit'] = l$latestVisit?.toJson();
    }
    if (_$data.containsKey('visits')) {
      final l$visits = visits;
      result$data['visits'] = l$visits?.toJson();
    }
    if (_$data.containsKey('addressAreaName')) {
      final l$addressAreaName = addressAreaName;
      result$data['addressAreaName'] = l$addressAreaName?.toJson();
    }
    if (_$data.containsKey('addressStreetName')) {
      final l$addressStreetName = addressStreetName;
      result$data['addressStreetName'] = l$addressStreetName?.toJson();
    }
    if (_$data.containsKey('addressDistrictName')) {
      final l$addressDistrictName = addressDistrictName;
      result$data['addressDistrictName'] = l$addressDistrictName?.toJson();
    }
    if (_$data.containsKey('addressFullAddressText')) {
      final l$addressFullAddressText = addressFullAddressText;
      result$data['addressFullAddressText'] = l$addressFullAddressText
          ?.toJson();
    }
    if (_$data.containsKey('addressHouseCode')) {
      final l$addressHouseCode = addressHouseCode;
      result$data['addressHouseCode'] = l$addressHouseCode?.toJson();
    }
    if (_$data.containsKey('addressSubstreetName')) {
      final l$addressSubstreetName = addressSubstreetName;
      result$data['addressSubstreetName'] = l$addressSubstreetName?.toJson();
    }
    if (_$data.containsKey('addressSpecialLandmark')) {
      final l$addressSpecialLandmark = addressSpecialLandmark;
      result$data['addressSpecialLandmark'] = l$addressSpecialLandmark
          ?.toJson();
    }
    if (_$data.containsKey('addressStoreyNumber')) {
      final l$addressStoreyNumber = addressStoreyNumber;
      result$data['addressStoreyNumber'] = l$addressStoreyNumber?.toJson();
    }
    if (_$data.containsKey('addressApartmentNumber')) {
      final l$addressApartmentNumber = addressApartmentNumber;
      result$data['addressApartmentNumber'] = l$addressApartmentNumber
          ?.toJson();
    }
    if (_$data.containsKey('addressGeolocation')) {
      final l$addressGeolocation = addressGeolocation;
      result$data['addressGeolocation'] = l$addressGeolocation?.toJson();
    }
    if (_$data.containsKey('addressFamilyName')) {
      final l$addressFamilyName = addressFamilyName;
      result$data['addressFamilyName'] = l$addressFamilyName?.toJson();
    }
    if (_$data.containsKey('addressStoreName')) {
      final l$addressStoreName = addressStoreName;
      result$data['addressStoreName'] = l$addressStoreName?.toJson();
    }
    if (_$data.containsKey('adminFamilyName')) {
      final l$adminFamilyName = adminFamilyName;
      result$data['adminFamilyName'] = l$adminFamilyName?.toJson();
    }
    if (_$data.containsKey('lastEdit')) {
      final l$lastEdit = lastEdit;
      result$data['lastEdit'] = l$lastEdit?.toJson();
    }
    if (_$data.containsKey('lastEditUserName')) {
      final l$lastEditUserName = lastEditUserName;
      result$data['lastEditUserName'] = l$lastEditUserName?.toJson();
    }
    if (_$data.containsKey('userCanEdit')) {
      final l$userCanEdit = userCanEdit;
      result$data['userCanEdit'] = l$userCanEdit?.toJson();
    }
    if (_$data.containsKey('withinPolygon')) {
      final l$withinPolygon = withinPolygon;
      result$data['withinPolygon'] = l$withinPolygon?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_StoreFilterInput<Input_StoreFilterInput> get copyWith =>
      CopyWith_Input_StoreFilterInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_StoreFilterInput || runtimeType != other.runtimeType) {
      return false;
    }
    final l$and = and;
    final lOther$and = other.and;
    if (_$data.containsKey('and') != other._$data.containsKey('and')) {
      return false;
    }
    if (l$and != null && lOther$and != null) {
      if (l$and.length != lOther$and.length) {
        return false;
      }
      for (int i = 0; i < l$and.length; i++) {
        final l$and$entry = l$and[i];
        final lOther$and$entry = lOther$and[i];
        if (l$and$entry != lOther$and$entry) {
          return false;
        }
      }
    } else if (l$and != lOther$and) {
      return false;
    }
    final l$or = or;
    final lOther$or = other.or;
    if (_$data.containsKey('or') != other._$data.containsKey('or')) {
      return false;
    }
    if (l$or != null && lOther$or != null) {
      if (l$or.length != lOther$or.length) {
        return false;
      }
      for (int i = 0; i < l$or.length; i++) {
        final l$or$entry = l$or[i];
        final lOther$or$entry = lOther$or[i];
        if (l$or$entry != lOther$or$entry) {
          return false;
        }
      }
    } else if (l$or != lOther$or) {
      return false;
    }
    final l$not = not;
    final lOther$not = other.not;
    if (_$data.containsKey('not') != other._$data.containsKey('not')) {
      return false;
    }
    if (l$not != null && lOther$not != null) {
      if (l$not.length != lOther$not.length) {
        return false;
      }
      for (int i = 0; i < l$not.length; i++) {
        final l$not$entry = l$not[i];
        final lOther$not$entry = lOther$not[i];
        if (l$not$entry != lOther$not$entry) {
          return false;
        }
      }
    } else if (l$not != lOther$not) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (_$data.containsKey('id') != other._$data.containsKey('id')) {
      return false;
    }
    if (l$id != lOther$id) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (_$data.containsKey('name') != other._$data.containsKey('name')) {
      return false;
    }
    if (l$name != lOther$name) {
      return false;
    }
    final l$adminFamilyId = adminFamilyId;
    final lOther$adminFamilyId = other.adminFamilyId;
    if (_$data.containsKey('adminFamilyId') !=
        other._$data.containsKey('adminFamilyId')) {
      return false;
    }
    if (l$adminFamilyId != lOther$adminFamilyId) {
      return false;
    }
    final l$color = color;
    final lOther$color = other.color;
    if (_$data.containsKey('color') != other._$data.containsKey('color')) {
      return false;
    }
    if (l$color != lOther$color) {
      return false;
    }
    final l$photoUpdatedAt = photoUpdatedAt;
    final lOther$photoUpdatedAt = other.photoUpdatedAt;
    if (_$data.containsKey('photoUpdatedAt') !=
        other._$data.containsKey('photoUpdatedAt')) {
      return false;
    }
    if (l$photoUpdatedAt != lOther$photoUpdatedAt) {
      return false;
    }
    final l$blurhash = blurhash;
    final lOther$blurhash = other.blurhash;
    if (_$data.containsKey('blurhash') !=
        other._$data.containsKey('blurhash')) {
      return false;
    }
    if (l$blurhash != lOther$blurhash) {
      return false;
    }
    final l$adminFamily = adminFamily;
    final lOther$adminFamily = other.adminFamily;
    if (_$data.containsKey('adminFamily') !=
        other._$data.containsKey('adminFamily')) {
      return false;
    }
    if (l$adminFamily != lOther$adminFamily) {
      return false;
    }
    final l$address = address;
    final lOther$address = other.address;
    if (_$data.containsKey('address') != other._$data.containsKey('address')) {
      return false;
    }
    if (l$address != lOther$address) {
      return false;
    }
    final l$latestEdit = latestEdit;
    final lOther$latestEdit = other.latestEdit;
    if (_$data.containsKey('latestEdit') !=
        other._$data.containsKey('latestEdit')) {
      return false;
    }
    if (l$latestEdit != lOther$latestEdit) {
      return false;
    }
    final l$edits = edits;
    final lOther$edits = other.edits;
    if (_$data.containsKey('edits') != other._$data.containsKey('edits')) {
      return false;
    }
    if (l$edits != lOther$edits) {
      return false;
    }
    final l$latestVisit = latestVisit;
    final lOther$latestVisit = other.latestVisit;
    if (_$data.containsKey('latestVisit') !=
        other._$data.containsKey('latestVisit')) {
      return false;
    }
    if (l$latestVisit != lOther$latestVisit) {
      return false;
    }
    final l$visits = visits;
    final lOther$visits = other.visits;
    if (_$data.containsKey('visits') != other._$data.containsKey('visits')) {
      return false;
    }
    if (l$visits != lOther$visits) {
      return false;
    }
    final l$addressAreaName = addressAreaName;
    final lOther$addressAreaName = other.addressAreaName;
    if (_$data.containsKey('addressAreaName') !=
        other._$data.containsKey('addressAreaName')) {
      return false;
    }
    if (l$addressAreaName != lOther$addressAreaName) {
      return false;
    }
    final l$addressStreetName = addressStreetName;
    final lOther$addressStreetName = other.addressStreetName;
    if (_$data.containsKey('addressStreetName') !=
        other._$data.containsKey('addressStreetName')) {
      return false;
    }
    if (l$addressStreetName != lOther$addressStreetName) {
      return false;
    }
    final l$addressDistrictName = addressDistrictName;
    final lOther$addressDistrictName = other.addressDistrictName;
    if (_$data.containsKey('addressDistrictName') !=
        other._$data.containsKey('addressDistrictName')) {
      return false;
    }
    if (l$addressDistrictName != lOther$addressDistrictName) {
      return false;
    }
    final l$addressFullAddressText = addressFullAddressText;
    final lOther$addressFullAddressText = other.addressFullAddressText;
    if (_$data.containsKey('addressFullAddressText') !=
        other._$data.containsKey('addressFullAddressText')) {
      return false;
    }
    if (l$addressFullAddressText != lOther$addressFullAddressText) {
      return false;
    }
    final l$addressHouseCode = addressHouseCode;
    final lOther$addressHouseCode = other.addressHouseCode;
    if (_$data.containsKey('addressHouseCode') !=
        other._$data.containsKey('addressHouseCode')) {
      return false;
    }
    if (l$addressHouseCode != lOther$addressHouseCode) {
      return false;
    }
    final l$addressSubstreetName = addressSubstreetName;
    final lOther$addressSubstreetName = other.addressSubstreetName;
    if (_$data.containsKey('addressSubstreetName') !=
        other._$data.containsKey('addressSubstreetName')) {
      return false;
    }
    if (l$addressSubstreetName != lOther$addressSubstreetName) {
      return false;
    }
    final l$addressSpecialLandmark = addressSpecialLandmark;
    final lOther$addressSpecialLandmark = other.addressSpecialLandmark;
    if (_$data.containsKey('addressSpecialLandmark') !=
        other._$data.containsKey('addressSpecialLandmark')) {
      return false;
    }
    if (l$addressSpecialLandmark != lOther$addressSpecialLandmark) {
      return false;
    }
    final l$addressStoreyNumber = addressStoreyNumber;
    final lOther$addressStoreyNumber = other.addressStoreyNumber;
    if (_$data.containsKey('addressStoreyNumber') !=
        other._$data.containsKey('addressStoreyNumber')) {
      return false;
    }
    if (l$addressStoreyNumber != lOther$addressStoreyNumber) {
      return false;
    }
    final l$addressApartmentNumber = addressApartmentNumber;
    final lOther$addressApartmentNumber = other.addressApartmentNumber;
    if (_$data.containsKey('addressApartmentNumber') !=
        other._$data.containsKey('addressApartmentNumber')) {
      return false;
    }
    if (l$addressApartmentNumber != lOther$addressApartmentNumber) {
      return false;
    }
    final l$addressGeolocation = addressGeolocation;
    final lOther$addressGeolocation = other.addressGeolocation;
    if (_$data.containsKey('addressGeolocation') !=
        other._$data.containsKey('addressGeolocation')) {
      return false;
    }
    if (l$addressGeolocation != lOther$addressGeolocation) {
      return false;
    }
    final l$addressFamilyName = addressFamilyName;
    final lOther$addressFamilyName = other.addressFamilyName;
    if (_$data.containsKey('addressFamilyName') !=
        other._$data.containsKey('addressFamilyName')) {
      return false;
    }
    if (l$addressFamilyName != lOther$addressFamilyName) {
      return false;
    }
    final l$addressStoreName = addressStoreName;
    final lOther$addressStoreName = other.addressStoreName;
    if (_$data.containsKey('addressStoreName') !=
        other._$data.containsKey('addressStoreName')) {
      return false;
    }
    if (l$addressStoreName != lOther$addressStoreName) {
      return false;
    }
    final l$adminFamilyName = adminFamilyName;
    final lOther$adminFamilyName = other.adminFamilyName;
    if (_$data.containsKey('adminFamilyName') !=
        other._$data.containsKey('adminFamilyName')) {
      return false;
    }
    if (l$adminFamilyName != lOther$adminFamilyName) {
      return false;
    }
    final l$lastEdit = lastEdit;
    final lOther$lastEdit = other.lastEdit;
    if (_$data.containsKey('lastEdit') !=
        other._$data.containsKey('lastEdit')) {
      return false;
    }
    if (l$lastEdit != lOther$lastEdit) {
      return false;
    }
    final l$lastEditUserName = lastEditUserName;
    final lOther$lastEditUserName = other.lastEditUserName;
    if (_$data.containsKey('lastEditUserName') !=
        other._$data.containsKey('lastEditUserName')) {
      return false;
    }
    if (l$lastEditUserName != lOther$lastEditUserName) {
      return false;
    }
    final l$userCanEdit = userCanEdit;
    final lOther$userCanEdit = other.userCanEdit;
    if (_$data.containsKey('userCanEdit') !=
        other._$data.containsKey('userCanEdit')) {
      return false;
    }
    if (l$userCanEdit != lOther$userCanEdit) {
      return false;
    }
    final l$withinPolygon = withinPolygon;
    final lOther$withinPolygon = other.withinPolygon;
    if (_$data.containsKey('withinPolygon') !=
        other._$data.containsKey('withinPolygon')) {
      return false;
    }
    if (l$withinPolygon != lOther$withinPolygon) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$and = and;
    final l$or = or;
    final l$not = not;
    final l$id = id;
    final l$name = name;
    final l$adminFamilyId = adminFamilyId;
    final l$color = color;
    final l$photoUpdatedAt = photoUpdatedAt;
    final l$blurhash = blurhash;
    final l$adminFamily = adminFamily;
    final l$address = address;
    final l$latestEdit = latestEdit;
    final l$edits = edits;
    final l$latestVisit = latestVisit;
    final l$visits = visits;
    final l$addressAreaName = addressAreaName;
    final l$addressStreetName = addressStreetName;
    final l$addressDistrictName = addressDistrictName;
    final l$addressFullAddressText = addressFullAddressText;
    final l$addressHouseCode = addressHouseCode;
    final l$addressSubstreetName = addressSubstreetName;
    final l$addressSpecialLandmark = addressSpecialLandmark;
    final l$addressStoreyNumber = addressStoreyNumber;
    final l$addressApartmentNumber = addressApartmentNumber;
    final l$addressGeolocation = addressGeolocation;
    final l$addressFamilyName = addressFamilyName;
    final l$addressStoreName = addressStoreName;
    final l$adminFamilyName = adminFamilyName;
    final l$lastEdit = lastEdit;
    final l$lastEditUserName = lastEditUserName;
    final l$userCanEdit = userCanEdit;
    final l$withinPolygon = withinPolygon;
    return Object.hashAll([
      _$data.containsKey('and')
          ? l$and == null
                ? null
                : Object.hashAll(l$and.map((v) => v))
          : const {},
      _$data.containsKey('or')
          ? l$or == null
                ? null
                : Object.hashAll(l$or.map((v) => v))
          : const {},
      _$data.containsKey('not')
          ? l$not == null
                ? null
                : Object.hashAll(l$not.map((v) => v))
          : const {},
      _$data.containsKey('id') ? l$id : const {},
      _$data.containsKey('name') ? l$name : const {},
      _$data.containsKey('adminFamilyId') ? l$adminFamilyId : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('photoUpdatedAt') ? l$photoUpdatedAt : const {},
      _$data.containsKey('blurhash') ? l$blurhash : const {},
      _$data.containsKey('adminFamily') ? l$adminFamily : const {},
      _$data.containsKey('address') ? l$address : const {},
      _$data.containsKey('latestEdit') ? l$latestEdit : const {},
      _$data.containsKey('edits') ? l$edits : const {},
      _$data.containsKey('latestVisit') ? l$latestVisit : const {},
      _$data.containsKey('visits') ? l$visits : const {},
      _$data.containsKey('addressAreaName') ? l$addressAreaName : const {},
      _$data.containsKey('addressStreetName') ? l$addressStreetName : const {},
      _$data.containsKey('addressDistrictName')
          ? l$addressDistrictName
          : const {},
      _$data.containsKey('addressFullAddressText')
          ? l$addressFullAddressText
          : const {},
      _$data.containsKey('addressHouseCode') ? l$addressHouseCode : const {},
      _$data.containsKey('addressSubstreetName')
          ? l$addressSubstreetName
          : const {},
      _$data.containsKey('addressSpecialLandmark')
          ? l$addressSpecialLandmark
          : const {},
      _$data.containsKey('addressStoreyNumber')
          ? l$addressStoreyNumber
          : const {},
      _$data.containsKey('addressApartmentNumber')
          ? l$addressApartmentNumber
          : const {},
      _$data.containsKey('addressGeolocation')
          ? l$addressGeolocation
          : const {},
      _$data.containsKey('addressFamilyName') ? l$addressFamilyName : const {},
      _$data.containsKey('addressStoreName') ? l$addressStoreName : const {},
      _$data.containsKey('adminFamilyName') ? l$adminFamilyName : const {},
      _$data.containsKey('lastEdit') ? l$lastEdit : const {},
      _$data.containsKey('lastEditUserName') ? l$lastEditUserName : const {},
      _$data.containsKey('userCanEdit') ? l$userCanEdit : const {},
      _$data.containsKey('withinPolygon') ? l$withinPolygon : const {},
    ]);
  }
}

abstract class CopyWith_Input_StoreFilterInput<TRes> {
  factory CopyWith_Input_StoreFilterInput(
    Input_StoreFilterInput instance,
    TRes Function(Input_StoreFilterInput) then,
  ) = _CopyWithImpl_Input_StoreFilterInput;

  factory CopyWith_Input_StoreFilterInput.stub(TRes res) =
      _CopyWithStubImpl_Input_StoreFilterInput;

  TRes call({
    List<Input_StoreFilterInput>? and,
    List<Input_StoreFilterInput>? or,
    List<Input_StoreFilterInput>? not,
    Input_StoreFilterId? id,
    Input_StoreFilterName? name,
    Input_StoreFilterAdminFamilyId? adminFamilyId,
    Input_StoreFilterColor? color,
    Input_StoreFilterPhotoUpdatedAt? photoUpdatedAt,
    Input_StoreFilterBlurhash? blurhash,
    Input_FamilyFilterInput? adminFamily,
    Input_AddressFilterInput? address,
    Input_LatestEditFilterInput? latestEdit,
    Input_EditFilterInput? edits,
    Input_LatestVisitFilterInput? latestVisit,
    Input_VisitFilterInput? visits,
    Input_StoreFilterAddressAreaName? addressAreaName,
    Input_StoreFilterAddressStreetName? addressStreetName,
    Input_StoreFilterAddressDistrictName? addressDistrictName,
    Input_StoreFilterAddressFullAddressText? addressFullAddressText,
    Input_StoreFilterAddressHouseCode? addressHouseCode,
    Input_StoreFilterAddressSubstreetName? addressSubstreetName,
    Input_StoreFilterAddressSpecialLandmark? addressSpecialLandmark,
    Input_StoreFilterAddressStoreyNumber? addressStoreyNumber,
    Input_StoreFilterAddressApartmentNumber? addressApartmentNumber,
    Input_StoreFilterAddressGeolocation? addressGeolocation,
    Input_StoreFilterAddressFamilyName? addressFamilyName,
    Input_StoreFilterAddressStoreName? addressStoreName,
    Input_StoreFilterAdminFamilyName? adminFamilyName,
    Input_StoreFilterLastEdit? lastEdit,
    Input_StoreFilterLastEditUserName? lastEditUserName,
    Input_StoreFilterUserCanEdit? userCanEdit,
    Input_StoreFilterWithinPolygon? withinPolygon,
  });
  TRes and(
    Iterable<Input_StoreFilterInput>? Function(
      Iterable<CopyWith_Input_StoreFilterInput<Input_StoreFilterInput>>?,
    )
    _fn,
  );
  TRes or(
    Iterable<Input_StoreFilterInput>? Function(
      Iterable<CopyWith_Input_StoreFilterInput<Input_StoreFilterInput>>?,
    )
    _fn,
  );
  TRes not(
    Iterable<Input_StoreFilterInput>? Function(
      Iterable<CopyWith_Input_StoreFilterInput<Input_StoreFilterInput>>?,
    )
    _fn,
  );
  CopyWith_Input_StoreFilterId<TRes> get id;
  CopyWith_Input_StoreFilterName<TRes> get name;
  CopyWith_Input_StoreFilterAdminFamilyId<TRes> get adminFamilyId;
  CopyWith_Input_StoreFilterColor<TRes> get color;
  CopyWith_Input_StoreFilterPhotoUpdatedAt<TRes> get photoUpdatedAt;
  CopyWith_Input_StoreFilterBlurhash<TRes> get blurhash;
  CopyWith_Input_FamilyFilterInput<TRes> get adminFamily;
  CopyWith_Input_AddressFilterInput<TRes> get address;
  CopyWith_Input_LatestEditFilterInput<TRes> get latestEdit;
  CopyWith_Input_EditFilterInput<TRes> get edits;
  CopyWith_Input_LatestVisitFilterInput<TRes> get latestVisit;
  CopyWith_Input_VisitFilterInput<TRes> get visits;
  CopyWith_Input_StoreFilterAddressAreaName<TRes> get addressAreaName;
  CopyWith_Input_StoreFilterAddressStreetName<TRes> get addressStreetName;
  CopyWith_Input_StoreFilterAddressDistrictName<TRes> get addressDistrictName;
  CopyWith_Input_StoreFilterAddressFullAddressText<TRes>
  get addressFullAddressText;
  CopyWith_Input_StoreFilterAddressHouseCode<TRes> get addressHouseCode;
  CopyWith_Input_StoreFilterAddressSubstreetName<TRes> get addressSubstreetName;
  CopyWith_Input_StoreFilterAddressSpecialLandmark<TRes>
  get addressSpecialLandmark;
  CopyWith_Input_StoreFilterAddressStoreyNumber<TRes> get addressStoreyNumber;
  CopyWith_Input_StoreFilterAddressApartmentNumber<TRes>
  get addressApartmentNumber;
  CopyWith_Input_StoreFilterAddressGeolocation<TRes> get addressGeolocation;
  CopyWith_Input_StoreFilterAddressFamilyName<TRes> get addressFamilyName;
  CopyWith_Input_StoreFilterAddressStoreName<TRes> get addressStoreName;
  CopyWith_Input_StoreFilterAdminFamilyName<TRes> get adminFamilyName;
  CopyWith_Input_StoreFilterLastEdit<TRes> get lastEdit;
  CopyWith_Input_StoreFilterLastEditUserName<TRes> get lastEditUserName;
  CopyWith_Input_StoreFilterUserCanEdit<TRes> get userCanEdit;
  CopyWith_Input_StoreFilterWithinPolygon<TRes> get withinPolygon;
}

class _CopyWithImpl_Input_StoreFilterInput<TRes>
    implements CopyWith_Input_StoreFilterInput<TRes> {
  _CopyWithImpl_Input_StoreFilterInput(this._instance, this._then);

  final Input_StoreFilterInput _instance;

  final TRes Function(Input_StoreFilterInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? and = _undefined,
    Object? or = _undefined,
    Object? not = _undefined,
    Object? id = _undefined,
    Object? name = _undefined,
    Object? adminFamilyId = _undefined,
    Object? color = _undefined,
    Object? photoUpdatedAt = _undefined,
    Object? blurhash = _undefined,
    Object? adminFamily = _undefined,
    Object? address = _undefined,
    Object? latestEdit = _undefined,
    Object? edits = _undefined,
    Object? latestVisit = _undefined,
    Object? visits = _undefined,
    Object? addressAreaName = _undefined,
    Object? addressStreetName = _undefined,
    Object? addressDistrictName = _undefined,
    Object? addressFullAddressText = _undefined,
    Object? addressHouseCode = _undefined,
    Object? addressSubstreetName = _undefined,
    Object? addressSpecialLandmark = _undefined,
    Object? addressStoreyNumber = _undefined,
    Object? addressApartmentNumber = _undefined,
    Object? addressGeolocation = _undefined,
    Object? addressFamilyName = _undefined,
    Object? addressStoreName = _undefined,
    Object? adminFamilyName = _undefined,
    Object? lastEdit = _undefined,
    Object? lastEditUserName = _undefined,
    Object? userCanEdit = _undefined,
    Object? withinPolygon = _undefined,
  }) => _then(
    Input_StoreFilterInput._({
      ..._instance._$data,
      if (and != _undefined) 'and': (and as List<Input_StoreFilterInput>?),
      if (or != _undefined) 'or': (or as List<Input_StoreFilterInput>?),
      if (not != _undefined) 'not': (not as List<Input_StoreFilterInput>?),
      if (id != _undefined) 'id': (id as Input_StoreFilterId?),
      if (name != _undefined) 'name': (name as Input_StoreFilterName?),
      if (adminFamilyId != _undefined)
        'adminFamilyId': (adminFamilyId as Input_StoreFilterAdminFamilyId?),
      if (color != _undefined) 'color': (color as Input_StoreFilterColor?),
      if (photoUpdatedAt != _undefined)
        'photoUpdatedAt': (photoUpdatedAt as Input_StoreFilterPhotoUpdatedAt?),
      if (blurhash != _undefined)
        'blurhash': (blurhash as Input_StoreFilterBlurhash?),
      if (adminFamily != _undefined)
        'adminFamily': (adminFamily as Input_FamilyFilterInput?),
      if (address != _undefined)
        'address': (address as Input_AddressFilterInput?),
      if (latestEdit != _undefined)
        'latestEdit': (latestEdit as Input_LatestEditFilterInput?),
      if (edits != _undefined) 'edits': (edits as Input_EditFilterInput?),
      if (latestVisit != _undefined)
        'latestVisit': (latestVisit as Input_LatestVisitFilterInput?),
      if (visits != _undefined) 'visits': (visits as Input_VisitFilterInput?),
      if (addressAreaName != _undefined)
        'addressAreaName':
            (addressAreaName as Input_StoreFilterAddressAreaName?),
      if (addressStreetName != _undefined)
        'addressStreetName':
            (addressStreetName as Input_StoreFilterAddressStreetName?),
      if (addressDistrictName != _undefined)
        'addressDistrictName':
            (addressDistrictName as Input_StoreFilterAddressDistrictName?),
      if (addressFullAddressText != _undefined)
        'addressFullAddressText':
            (addressFullAddressText
                as Input_StoreFilterAddressFullAddressText?),
      if (addressHouseCode != _undefined)
        'addressHouseCode':
            (addressHouseCode as Input_StoreFilterAddressHouseCode?),
      if (addressSubstreetName != _undefined)
        'addressSubstreetName':
            (addressSubstreetName as Input_StoreFilterAddressSubstreetName?),
      if (addressSpecialLandmark != _undefined)
        'addressSpecialLandmark':
            (addressSpecialLandmark
                as Input_StoreFilterAddressSpecialLandmark?),
      if (addressStoreyNumber != _undefined)
        'addressStoreyNumber':
            (addressStoreyNumber as Input_StoreFilterAddressStoreyNumber?),
      if (addressApartmentNumber != _undefined)
        'addressApartmentNumber':
            (addressApartmentNumber
                as Input_StoreFilterAddressApartmentNumber?),
      if (addressGeolocation != _undefined)
        'addressGeolocation':
            (addressGeolocation as Input_StoreFilterAddressGeolocation?),
      if (addressFamilyName != _undefined)
        'addressFamilyName':
            (addressFamilyName as Input_StoreFilterAddressFamilyName?),
      if (addressStoreName != _undefined)
        'addressStoreName':
            (addressStoreName as Input_StoreFilterAddressStoreName?),
      if (adminFamilyName != _undefined)
        'adminFamilyName':
            (adminFamilyName as Input_StoreFilterAdminFamilyName?),
      if (lastEdit != _undefined)
        'lastEdit': (lastEdit as Input_StoreFilterLastEdit?),
      if (lastEditUserName != _undefined)
        'lastEditUserName':
            (lastEditUserName as Input_StoreFilterLastEditUserName?),
      if (userCanEdit != _undefined)
        'userCanEdit': (userCanEdit as Input_StoreFilterUserCanEdit?),
      if (withinPolygon != _undefined)
        'withinPolygon': (withinPolygon as Input_StoreFilterWithinPolygon?),
    }),
  );

  TRes and(
    Iterable<Input_StoreFilterInput>? Function(
      Iterable<CopyWith_Input_StoreFilterInput<Input_StoreFilterInput>>?,
    )
    _fn,
  ) => call(
    and: _fn(
      _instance.and?.map((e) => CopyWith_Input_StoreFilterInput(e, (i) => i)),
    )?.toList(),
  );

  TRes or(
    Iterable<Input_StoreFilterInput>? Function(
      Iterable<CopyWith_Input_StoreFilterInput<Input_StoreFilterInput>>?,
    )
    _fn,
  ) => call(
    or: _fn(
      _instance.or?.map((e) => CopyWith_Input_StoreFilterInput(e, (i) => i)),
    )?.toList(),
  );

  TRes not(
    Iterable<Input_StoreFilterInput>? Function(
      Iterable<CopyWith_Input_StoreFilterInput<Input_StoreFilterInput>>?,
    )
    _fn,
  ) => call(
    not: _fn(
      _instance.not?.map((e) => CopyWith_Input_StoreFilterInput(e, (i) => i)),
    )?.toList(),
  );

  CopyWith_Input_StoreFilterId<TRes> get id {
    final local$id = _instance.id;
    return local$id == null
        ? CopyWith_Input_StoreFilterId.stub(_then(_instance))
        : CopyWith_Input_StoreFilterId(local$id, (e) => call(id: e));
  }

  CopyWith_Input_StoreFilterName<TRes> get name {
    final local$name = _instance.name;
    return local$name == null
        ? CopyWith_Input_StoreFilterName.stub(_then(_instance))
        : CopyWith_Input_StoreFilterName(local$name, (e) => call(name: e));
  }

  CopyWith_Input_StoreFilterAdminFamilyId<TRes> get adminFamilyId {
    final local$adminFamilyId = _instance.adminFamilyId;
    return local$adminFamilyId == null
        ? CopyWith_Input_StoreFilterAdminFamilyId.stub(_then(_instance))
        : CopyWith_Input_StoreFilterAdminFamilyId(
            local$adminFamilyId,
            (e) => call(adminFamilyId: e),
          );
  }

  CopyWith_Input_StoreFilterColor<TRes> get color {
    final local$color = _instance.color;
    return local$color == null
        ? CopyWith_Input_StoreFilterColor.stub(_then(_instance))
        : CopyWith_Input_StoreFilterColor(local$color, (e) => call(color: e));
  }

  CopyWith_Input_StoreFilterPhotoUpdatedAt<TRes> get photoUpdatedAt {
    final local$photoUpdatedAt = _instance.photoUpdatedAt;
    return local$photoUpdatedAt == null
        ? CopyWith_Input_StoreFilterPhotoUpdatedAt.stub(_then(_instance))
        : CopyWith_Input_StoreFilterPhotoUpdatedAt(
            local$photoUpdatedAt,
            (e) => call(photoUpdatedAt: e),
          );
  }

  CopyWith_Input_StoreFilterBlurhash<TRes> get blurhash {
    final local$blurhash = _instance.blurhash;
    return local$blurhash == null
        ? CopyWith_Input_StoreFilterBlurhash.stub(_then(_instance))
        : CopyWith_Input_StoreFilterBlurhash(
            local$blurhash,
            (e) => call(blurhash: e),
          );
  }

  CopyWith_Input_FamilyFilterInput<TRes> get adminFamily {
    final local$adminFamily = _instance.adminFamily;
    return local$adminFamily == null
        ? CopyWith_Input_FamilyFilterInput.stub(_then(_instance))
        : CopyWith_Input_FamilyFilterInput(
            local$adminFamily,
            (e) => call(adminFamily: e),
          );
  }

  CopyWith_Input_AddressFilterInput<TRes> get address {
    final local$address = _instance.address;
    return local$address == null
        ? CopyWith_Input_AddressFilterInput.stub(_then(_instance))
        : CopyWith_Input_AddressFilterInput(
            local$address,
            (e) => call(address: e),
          );
  }

  CopyWith_Input_LatestEditFilterInput<TRes> get latestEdit {
    final local$latestEdit = _instance.latestEdit;
    return local$latestEdit == null
        ? CopyWith_Input_LatestEditFilterInput.stub(_then(_instance))
        : CopyWith_Input_LatestEditFilterInput(
            local$latestEdit,
            (e) => call(latestEdit: e),
          );
  }

  CopyWith_Input_EditFilterInput<TRes> get edits {
    final local$edits = _instance.edits;
    return local$edits == null
        ? CopyWith_Input_EditFilterInput.stub(_then(_instance))
        : CopyWith_Input_EditFilterInput(local$edits, (e) => call(edits: e));
  }

  CopyWith_Input_LatestVisitFilterInput<TRes> get latestVisit {
    final local$latestVisit = _instance.latestVisit;
    return local$latestVisit == null
        ? CopyWith_Input_LatestVisitFilterInput.stub(_then(_instance))
        : CopyWith_Input_LatestVisitFilterInput(
            local$latestVisit,
            (e) => call(latestVisit: e),
          );
  }

  CopyWith_Input_VisitFilterInput<TRes> get visits {
    final local$visits = _instance.visits;
    return local$visits == null
        ? CopyWith_Input_VisitFilterInput.stub(_then(_instance))
        : CopyWith_Input_VisitFilterInput(local$visits, (e) => call(visits: e));
  }

  CopyWith_Input_StoreFilterAddressAreaName<TRes> get addressAreaName {
    final local$addressAreaName = _instance.addressAreaName;
    return local$addressAreaName == null
        ? CopyWith_Input_StoreFilterAddressAreaName.stub(_then(_instance))
        : CopyWith_Input_StoreFilterAddressAreaName(
            local$addressAreaName,
            (e) => call(addressAreaName: e),
          );
  }

  CopyWith_Input_StoreFilterAddressStreetName<TRes> get addressStreetName {
    final local$addressStreetName = _instance.addressStreetName;
    return local$addressStreetName == null
        ? CopyWith_Input_StoreFilterAddressStreetName.stub(_then(_instance))
        : CopyWith_Input_StoreFilterAddressStreetName(
            local$addressStreetName,
            (e) => call(addressStreetName: e),
          );
  }

  CopyWith_Input_StoreFilterAddressDistrictName<TRes> get addressDistrictName {
    final local$addressDistrictName = _instance.addressDistrictName;
    return local$addressDistrictName == null
        ? CopyWith_Input_StoreFilterAddressDistrictName.stub(_then(_instance))
        : CopyWith_Input_StoreFilterAddressDistrictName(
            local$addressDistrictName,
            (e) => call(addressDistrictName: e),
          );
  }

  CopyWith_Input_StoreFilterAddressFullAddressText<TRes>
  get addressFullAddressText {
    final local$addressFullAddressText = _instance.addressFullAddressText;
    return local$addressFullAddressText == null
        ? CopyWith_Input_StoreFilterAddressFullAddressText.stub(
            _then(_instance),
          )
        : CopyWith_Input_StoreFilterAddressFullAddressText(
            local$addressFullAddressText,
            (e) => call(addressFullAddressText: e),
          );
  }

  CopyWith_Input_StoreFilterAddressHouseCode<TRes> get addressHouseCode {
    final local$addressHouseCode = _instance.addressHouseCode;
    return local$addressHouseCode == null
        ? CopyWith_Input_StoreFilterAddressHouseCode.stub(_then(_instance))
        : CopyWith_Input_StoreFilterAddressHouseCode(
            local$addressHouseCode,
            (e) => call(addressHouseCode: e),
          );
  }

  CopyWith_Input_StoreFilterAddressSubstreetName<TRes>
  get addressSubstreetName {
    final local$addressSubstreetName = _instance.addressSubstreetName;
    return local$addressSubstreetName == null
        ? CopyWith_Input_StoreFilterAddressSubstreetName.stub(_then(_instance))
        : CopyWith_Input_StoreFilterAddressSubstreetName(
            local$addressSubstreetName,
            (e) => call(addressSubstreetName: e),
          );
  }

  CopyWith_Input_StoreFilterAddressSpecialLandmark<TRes>
  get addressSpecialLandmark {
    final local$addressSpecialLandmark = _instance.addressSpecialLandmark;
    return local$addressSpecialLandmark == null
        ? CopyWith_Input_StoreFilterAddressSpecialLandmark.stub(
            _then(_instance),
          )
        : CopyWith_Input_StoreFilterAddressSpecialLandmark(
            local$addressSpecialLandmark,
            (e) => call(addressSpecialLandmark: e),
          );
  }

  CopyWith_Input_StoreFilterAddressStoreyNumber<TRes> get addressStoreyNumber {
    final local$addressStoreyNumber = _instance.addressStoreyNumber;
    return local$addressStoreyNumber == null
        ? CopyWith_Input_StoreFilterAddressStoreyNumber.stub(_then(_instance))
        : CopyWith_Input_StoreFilterAddressStoreyNumber(
            local$addressStoreyNumber,
            (e) => call(addressStoreyNumber: e),
          );
  }

  CopyWith_Input_StoreFilterAddressApartmentNumber<TRes>
  get addressApartmentNumber {
    final local$addressApartmentNumber = _instance.addressApartmentNumber;
    return local$addressApartmentNumber == null
        ? CopyWith_Input_StoreFilterAddressApartmentNumber.stub(
            _then(_instance),
          )
        : CopyWith_Input_StoreFilterAddressApartmentNumber(
            local$addressApartmentNumber,
            (e) => call(addressApartmentNumber: e),
          );
  }

  CopyWith_Input_StoreFilterAddressGeolocation<TRes> get addressGeolocation {
    final local$addressGeolocation = _instance.addressGeolocation;
    return local$addressGeolocation == null
        ? CopyWith_Input_StoreFilterAddressGeolocation.stub(_then(_instance))
        : CopyWith_Input_StoreFilterAddressGeolocation(
            local$addressGeolocation,
            (e) => call(addressGeolocation: e),
          );
  }

  CopyWith_Input_StoreFilterAddressFamilyName<TRes> get addressFamilyName {
    final local$addressFamilyName = _instance.addressFamilyName;
    return local$addressFamilyName == null
        ? CopyWith_Input_StoreFilterAddressFamilyName.stub(_then(_instance))
        : CopyWith_Input_StoreFilterAddressFamilyName(
            local$addressFamilyName,
            (e) => call(addressFamilyName: e),
          );
  }

  CopyWith_Input_StoreFilterAddressStoreName<TRes> get addressStoreName {
    final local$addressStoreName = _instance.addressStoreName;
    return local$addressStoreName == null
        ? CopyWith_Input_StoreFilterAddressStoreName.stub(_then(_instance))
        : CopyWith_Input_StoreFilterAddressStoreName(
            local$addressStoreName,
            (e) => call(addressStoreName: e),
          );
  }

  CopyWith_Input_StoreFilterAdminFamilyName<TRes> get adminFamilyName {
    final local$adminFamilyName = _instance.adminFamilyName;
    return local$adminFamilyName == null
        ? CopyWith_Input_StoreFilterAdminFamilyName.stub(_then(_instance))
        : CopyWith_Input_StoreFilterAdminFamilyName(
            local$adminFamilyName,
            (e) => call(adminFamilyName: e),
          );
  }

  CopyWith_Input_StoreFilterLastEdit<TRes> get lastEdit {
    final local$lastEdit = _instance.lastEdit;
    return local$lastEdit == null
        ? CopyWith_Input_StoreFilterLastEdit.stub(_then(_instance))
        : CopyWith_Input_StoreFilterLastEdit(
            local$lastEdit,
            (e) => call(lastEdit: e),
          );
  }

  CopyWith_Input_StoreFilterLastEditUserName<TRes> get lastEditUserName {
    final local$lastEditUserName = _instance.lastEditUserName;
    return local$lastEditUserName == null
        ? CopyWith_Input_StoreFilterLastEditUserName.stub(_then(_instance))
        : CopyWith_Input_StoreFilterLastEditUserName(
            local$lastEditUserName,
            (e) => call(lastEditUserName: e),
          );
  }

  CopyWith_Input_StoreFilterUserCanEdit<TRes> get userCanEdit {
    final local$userCanEdit = _instance.userCanEdit;
    return local$userCanEdit == null
        ? CopyWith_Input_StoreFilterUserCanEdit.stub(_then(_instance))
        : CopyWith_Input_StoreFilterUserCanEdit(
            local$userCanEdit,
            (e) => call(userCanEdit: e),
          );
  }

  CopyWith_Input_StoreFilterWithinPolygon<TRes> get withinPolygon {
    final local$withinPolygon = _instance.withinPolygon;
    return local$withinPolygon == null
        ? CopyWith_Input_StoreFilterWithinPolygon.stub(_then(_instance))
        : CopyWith_Input_StoreFilterWithinPolygon(
            local$withinPolygon,
            (e) => call(withinPolygon: e),
          );
  }
}

class _CopyWithStubImpl_Input_StoreFilterInput<TRes>
    implements CopyWith_Input_StoreFilterInput<TRes> {
  _CopyWithStubImpl_Input_StoreFilterInput(this._res);

  TRes _res;

  call({
    List<Input_StoreFilterInput>? and,
    List<Input_StoreFilterInput>? or,
    List<Input_StoreFilterInput>? not,
    Input_StoreFilterId? id,
    Input_StoreFilterName? name,
    Input_StoreFilterAdminFamilyId? adminFamilyId,
    Input_StoreFilterColor? color,
    Input_StoreFilterPhotoUpdatedAt? photoUpdatedAt,
    Input_StoreFilterBlurhash? blurhash,
    Input_FamilyFilterInput? adminFamily,
    Input_AddressFilterInput? address,
    Input_LatestEditFilterInput? latestEdit,
    Input_EditFilterInput? edits,
    Input_LatestVisitFilterInput? latestVisit,
    Input_VisitFilterInput? visits,
    Input_StoreFilterAddressAreaName? addressAreaName,
    Input_StoreFilterAddressStreetName? addressStreetName,
    Input_StoreFilterAddressDistrictName? addressDistrictName,
    Input_StoreFilterAddressFullAddressText? addressFullAddressText,
    Input_StoreFilterAddressHouseCode? addressHouseCode,
    Input_StoreFilterAddressSubstreetName? addressSubstreetName,
    Input_StoreFilterAddressSpecialLandmark? addressSpecialLandmark,
    Input_StoreFilterAddressStoreyNumber? addressStoreyNumber,
    Input_StoreFilterAddressApartmentNumber? addressApartmentNumber,
    Input_StoreFilterAddressGeolocation? addressGeolocation,
    Input_StoreFilterAddressFamilyName? addressFamilyName,
    Input_StoreFilterAddressStoreName? addressStoreName,
    Input_StoreFilterAdminFamilyName? adminFamilyName,
    Input_StoreFilterLastEdit? lastEdit,
    Input_StoreFilterLastEditUserName? lastEditUserName,
    Input_StoreFilterUserCanEdit? userCanEdit,
    Input_StoreFilterWithinPolygon? withinPolygon,
  }) => _res;

  and(_fn) => _res;

  or(_fn) => _res;

  not(_fn) => _res;

  CopyWith_Input_StoreFilterId<TRes> get id =>
      CopyWith_Input_StoreFilterId.stub(_res);

  CopyWith_Input_StoreFilterName<TRes> get name =>
      CopyWith_Input_StoreFilterName.stub(_res);

  CopyWith_Input_StoreFilterAdminFamilyId<TRes> get adminFamilyId =>
      CopyWith_Input_StoreFilterAdminFamilyId.stub(_res);

  CopyWith_Input_StoreFilterColor<TRes> get color =>
      CopyWith_Input_StoreFilterColor.stub(_res);

  CopyWith_Input_StoreFilterPhotoUpdatedAt<TRes> get photoUpdatedAt =>
      CopyWith_Input_StoreFilterPhotoUpdatedAt.stub(_res);

  CopyWith_Input_StoreFilterBlurhash<TRes> get blurhash =>
      CopyWith_Input_StoreFilterBlurhash.stub(_res);

  CopyWith_Input_FamilyFilterInput<TRes> get adminFamily =>
      CopyWith_Input_FamilyFilterInput.stub(_res);

  CopyWith_Input_AddressFilterInput<TRes> get address =>
      CopyWith_Input_AddressFilterInput.stub(_res);

  CopyWith_Input_LatestEditFilterInput<TRes> get latestEdit =>
      CopyWith_Input_LatestEditFilterInput.stub(_res);

  CopyWith_Input_EditFilterInput<TRes> get edits =>
      CopyWith_Input_EditFilterInput.stub(_res);

  CopyWith_Input_LatestVisitFilterInput<TRes> get latestVisit =>
      CopyWith_Input_LatestVisitFilterInput.stub(_res);

  CopyWith_Input_VisitFilterInput<TRes> get visits =>
      CopyWith_Input_VisitFilterInput.stub(_res);

  CopyWith_Input_StoreFilterAddressAreaName<TRes> get addressAreaName =>
      CopyWith_Input_StoreFilterAddressAreaName.stub(_res);

  CopyWith_Input_StoreFilterAddressStreetName<TRes> get addressStreetName =>
      CopyWith_Input_StoreFilterAddressStreetName.stub(_res);

  CopyWith_Input_StoreFilterAddressDistrictName<TRes> get addressDistrictName =>
      CopyWith_Input_StoreFilterAddressDistrictName.stub(_res);

  CopyWith_Input_StoreFilterAddressFullAddressText<TRes>
  get addressFullAddressText =>
      CopyWith_Input_StoreFilterAddressFullAddressText.stub(_res);

  CopyWith_Input_StoreFilterAddressHouseCode<TRes> get addressHouseCode =>
      CopyWith_Input_StoreFilterAddressHouseCode.stub(_res);

  CopyWith_Input_StoreFilterAddressSubstreetName<TRes>
  get addressSubstreetName =>
      CopyWith_Input_StoreFilterAddressSubstreetName.stub(_res);

  CopyWith_Input_StoreFilterAddressSpecialLandmark<TRes>
  get addressSpecialLandmark =>
      CopyWith_Input_StoreFilterAddressSpecialLandmark.stub(_res);

  CopyWith_Input_StoreFilterAddressStoreyNumber<TRes> get addressStoreyNumber =>
      CopyWith_Input_StoreFilterAddressStoreyNumber.stub(_res);

  CopyWith_Input_StoreFilterAddressApartmentNumber<TRes>
  get addressApartmentNumber =>
      CopyWith_Input_StoreFilterAddressApartmentNumber.stub(_res);

  CopyWith_Input_StoreFilterAddressGeolocation<TRes> get addressGeolocation =>
      CopyWith_Input_StoreFilterAddressGeolocation.stub(_res);

  CopyWith_Input_StoreFilterAddressFamilyName<TRes> get addressFamilyName =>
      CopyWith_Input_StoreFilterAddressFamilyName.stub(_res);

  CopyWith_Input_StoreFilterAddressStoreName<TRes> get addressStoreName =>
      CopyWith_Input_StoreFilterAddressStoreName.stub(_res);

  CopyWith_Input_StoreFilterAdminFamilyName<TRes> get adminFamilyName =>
      CopyWith_Input_StoreFilterAdminFamilyName.stub(_res);

  CopyWith_Input_StoreFilterLastEdit<TRes> get lastEdit =>
      CopyWith_Input_StoreFilterLastEdit.stub(_res);

  CopyWith_Input_StoreFilterLastEditUserName<TRes> get lastEditUserName =>
      CopyWith_Input_StoreFilterLastEditUserName.stub(_res);

  CopyWith_Input_StoreFilterUserCanEdit<TRes> get userCanEdit =>
      CopyWith_Input_StoreFilterUserCanEdit.stub(_res);

  CopyWith_Input_StoreFilterWithinPolygon<TRes> get withinPolygon =>
      CopyWith_Input_StoreFilterWithinPolygon.stub(_res);
}

class Input_StoreSortInput {
  factory Input_StoreSortInput({
    Enum_SortOrder? order,
    required Enum_StoreSortField field,
    Input_StoreWithinPolygonFieldInput? withinPolygonInput,
  }) => Input_StoreSortInput._({
    if (order != null) r'order': order,
    r'field': field,
    if (withinPolygonInput != null) r'withinPolygonInput': withinPolygonInput,
  });

  Input_StoreSortInput._(this._$data);

  factory Input_StoreSortInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('order')) {
      final l$order = data['order'];
      result$data['order'] = l$order == null
          ? null
          : fromJson_Enum_SortOrder((l$order as String));
    }
    final l$field = data['field'];
    result$data['field'] = fromJson_Enum_StoreSortField((l$field as String));
    if (data.containsKey('withinPolygonInput')) {
      final l$withinPolygonInput = data['withinPolygonInput'];
      result$data['withinPolygonInput'] = l$withinPolygonInput == null
          ? null
          : Input_StoreWithinPolygonFieldInput.fromJson(
              (l$withinPolygonInput as Map<String, dynamic>),
            );
    }
    return Input_StoreSortInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_SortOrder? get order => (_$data['order'] as Enum_SortOrder?);

  Enum_StoreSortField get field => (_$data['field'] as Enum_StoreSortField);

  Input_StoreWithinPolygonFieldInput? get withinPolygonInput =>
      (_$data['withinPolygonInput'] as Input_StoreWithinPolygonFieldInput?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('order')) {
      final l$order = order;
      result$data['order'] = l$order == null
          ? null
          : toJson_Enum_SortOrder(l$order);
    }
    final l$field = field;
    result$data['field'] = toJson_Enum_StoreSortField(l$field);
    if (_$data.containsKey('withinPolygonInput')) {
      final l$withinPolygonInput = withinPolygonInput;
      result$data['withinPolygonInput'] = l$withinPolygonInput?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_StoreSortInput<Input_StoreSortInput> get copyWith =>
      CopyWith_Input_StoreSortInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_StoreSortInput || runtimeType != other.runtimeType) {
      return false;
    }
    final l$order = order;
    final lOther$order = other.order;
    if (_$data.containsKey('order') != other._$data.containsKey('order')) {
      return false;
    }
    if (l$order != lOther$order) {
      return false;
    }
    final l$field = field;
    final lOther$field = other.field;
    if (l$field != lOther$field) {
      return false;
    }
    final l$withinPolygonInput = withinPolygonInput;
    final lOther$withinPolygonInput = other.withinPolygonInput;
    if (_$data.containsKey('withinPolygonInput') !=
        other._$data.containsKey('withinPolygonInput')) {
      return false;
    }
    if (l$withinPolygonInput != lOther$withinPolygonInput) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$order = order;
    final l$field = field;
    final l$withinPolygonInput = withinPolygonInput;
    return Object.hashAll([
      _$data.containsKey('order') ? l$order : const {},
      l$field,
      _$data.containsKey('withinPolygonInput')
          ? l$withinPolygonInput
          : const {},
    ]);
  }
}

abstract class CopyWith_Input_StoreSortInput<TRes> {
  factory CopyWith_Input_StoreSortInput(
    Input_StoreSortInput instance,
    TRes Function(Input_StoreSortInput) then,
  ) = _CopyWithImpl_Input_StoreSortInput;

  factory CopyWith_Input_StoreSortInput.stub(TRes res) =
      _CopyWithStubImpl_Input_StoreSortInput;

  TRes call({
    Enum_SortOrder? order,
    Enum_StoreSortField? field,
    Input_StoreWithinPolygonFieldInput? withinPolygonInput,
  });
  CopyWith_Input_StoreWithinPolygonFieldInput<TRes> get withinPolygonInput;
}

class _CopyWithImpl_Input_StoreSortInput<TRes>
    implements CopyWith_Input_StoreSortInput<TRes> {
  _CopyWithImpl_Input_StoreSortInput(this._instance, this._then);

  final Input_StoreSortInput _instance;

  final TRes Function(Input_StoreSortInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? order = _undefined,
    Object? field = _undefined,
    Object? withinPolygonInput = _undefined,
  }) => _then(
    Input_StoreSortInput._({
      ..._instance._$data,
      if (order != _undefined) 'order': (order as Enum_SortOrder?),
      if (field != _undefined && field != null)
        'field': (field as Enum_StoreSortField),
      if (withinPolygonInput != _undefined)
        'withinPolygonInput':
            (withinPolygonInput as Input_StoreWithinPolygonFieldInput?),
    }),
  );

  CopyWith_Input_StoreWithinPolygonFieldInput<TRes> get withinPolygonInput {
    final local$withinPolygonInput = _instance.withinPolygonInput;
    return local$withinPolygonInput == null
        ? CopyWith_Input_StoreWithinPolygonFieldInput.stub(_then(_instance))
        : CopyWith_Input_StoreWithinPolygonFieldInput(
            local$withinPolygonInput,
            (e) => call(withinPolygonInput: e),
          );
  }
}

class _CopyWithStubImpl_Input_StoreSortInput<TRes>
    implements CopyWith_Input_StoreSortInput<TRes> {
  _CopyWithStubImpl_Input_StoreSortInput(this._res);

  TRes _res;

  call({
    Enum_SortOrder? order,
    Enum_StoreSortField? field,
    Input_StoreWithinPolygonFieldInput? withinPolygonInput,
  }) => _res;

  CopyWith_Input_StoreWithinPolygonFieldInput<TRes> get withinPolygonInput =>
      CopyWith_Input_StoreWithinPolygonFieldInput.stub(_res);
}

class Input_CreateDistrictInput {
  factory Input_CreateDistrictInput({required String name}) =>
      Input_CreateDistrictInput._({r'name': name});

  Input_CreateDistrictInput._(this._$data);

  factory Input_CreateDistrictInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$name = data['name'];
    result$data['name'] = (l$name as String);
    return Input_CreateDistrictInput._(result$data);
  }

  Map<String, dynamic> _$data;

  String get name => (_$data['name'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$name = name;
    result$data['name'] = l$name;
    return result$data;
  }

  CopyWith_Input_CreateDistrictInput<Input_CreateDistrictInput> get copyWith =>
      CopyWith_Input_CreateDistrictInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_CreateDistrictInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$name = name;
    return Object.hashAll([l$name]);
  }
}

abstract class CopyWith_Input_CreateDistrictInput<TRes> {
  factory CopyWith_Input_CreateDistrictInput(
    Input_CreateDistrictInput instance,
    TRes Function(Input_CreateDistrictInput) then,
  ) = _CopyWithImpl_Input_CreateDistrictInput;

  factory CopyWith_Input_CreateDistrictInput.stub(TRes res) =
      _CopyWithStubImpl_Input_CreateDistrictInput;

  TRes call({String? name});
}

class _CopyWithImpl_Input_CreateDistrictInput<TRes>
    implements CopyWith_Input_CreateDistrictInput<TRes> {
  _CopyWithImpl_Input_CreateDistrictInput(this._instance, this._then);

  final Input_CreateDistrictInput _instance;

  final TRes Function(Input_CreateDistrictInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? name = _undefined}) => _then(
    Input_CreateDistrictInput._({
      ..._instance._$data,
      if (name != _undefined && name != null) 'name': (name as String),
    }),
  );
}

class _CopyWithStubImpl_Input_CreateDistrictInput<TRes>
    implements CopyWith_Input_CreateDistrictInput<TRes> {
  _CopyWithStubImpl_Input_CreateDistrictInput(this._res);

  TRes _res;

  call({String? name}) => _res;
}

class Input_DistrictFilterName {
  factory Input_DistrictFilterName({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  }) => Input_DistrictFilterName._({
    if (isNil != null) r'isNil': isNil,
    if (eq != null) r'eq': eq,
    if (notEq != null) r'notEq': notEq,
    if ($in != null) r'in': $in,
    if (lessThan != null) r'lessThan': lessThan,
    if (greaterThan != null) r'greaterThan': greaterThan,
    if (lessThanOrEqual != null) r'lessThanOrEqual': lessThanOrEqual,
    if (greaterThanOrEqual != null) r'greaterThanOrEqual': greaterThanOrEqual,
    if (contains != null) r'contains': contains,
    if (isDistinctFrom != null) r'isDistinctFrom': isDistinctFrom,
    if (isNotDistinctFrom != null) r'isNotDistinctFrom': isNotDistinctFrom,
    if (stringEndsWith != null) r'stringEndsWith': stringEndsWith,
    if (stringStartsWith != null) r'stringStartsWith': stringStartsWith,
    if (like != null) r'like': like,
    if (ilike != null) r'ilike': ilike,
  });

  Input_DistrictFilterName._(this._$data);

  factory Input_DistrictFilterName.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('isNil')) {
      final l$isNil = data['isNil'];
      result$data['isNil'] = (l$isNil as bool?);
    }
    if (data.containsKey('eq')) {
      final l$eq = data['eq'];
      result$data['eq'] = (l$eq as String?);
    }
    if (data.containsKey('notEq')) {
      final l$notEq = data['notEq'];
      result$data['notEq'] = (l$notEq as String?);
    }
    if (data.containsKey('in')) {
      final l$$in = data['in'];
      result$data['in'] = (l$$in as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    if (data.containsKey('lessThan')) {
      final l$lessThan = data['lessThan'];
      result$data['lessThan'] = (l$lessThan as String?);
    }
    if (data.containsKey('greaterThan')) {
      final l$greaterThan = data['greaterThan'];
      result$data['greaterThan'] = (l$greaterThan as String?);
    }
    if (data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = data['lessThanOrEqual'];
      result$data['lessThanOrEqual'] = (l$lessThanOrEqual as String?);
    }
    if (data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = data['greaterThanOrEqual'];
      result$data['greaterThanOrEqual'] = (l$greaterThanOrEqual as String?);
    }
    if (data.containsKey('contains')) {
      final l$contains = data['contains'];
      result$data['contains'] = (l$contains as String?);
    }
    if (data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = data['isDistinctFrom'];
      result$data['isDistinctFrom'] = (l$isDistinctFrom as String?);
    }
    if (data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = data['isNotDistinctFrom'];
      result$data['isNotDistinctFrom'] = (l$isNotDistinctFrom as String?);
    }
    if (data.containsKey('stringEndsWith')) {
      final l$stringEndsWith = data['stringEndsWith'];
      result$data['stringEndsWith'] = (l$stringEndsWith as String?);
    }
    if (data.containsKey('stringStartsWith')) {
      final l$stringStartsWith = data['stringStartsWith'];
      result$data['stringStartsWith'] = (l$stringStartsWith as String?);
    }
    if (data.containsKey('like')) {
      final l$like = data['like'];
      result$data['like'] = (l$like as String?);
    }
    if (data.containsKey('ilike')) {
      final l$ilike = data['ilike'];
      result$data['ilike'] = (l$ilike as String?);
    }
    return Input_DistrictFilterName._(result$data);
  }

  Map<String, dynamic> _$data;

  bool? get isNil => (_$data['isNil'] as bool?);

  String? get eq => (_$data['eq'] as String?);

  String? get notEq => (_$data['notEq'] as String?);

  List<String>? get $in => (_$data['in'] as List<String>?);

  String? get lessThan => (_$data['lessThan'] as String?);

  String? get greaterThan => (_$data['greaterThan'] as String?);

  String? get lessThanOrEqual => (_$data['lessThanOrEqual'] as String?);

  String? get greaterThanOrEqual => (_$data['greaterThanOrEqual'] as String?);

  String? get contains => (_$data['contains'] as String?);

  String? get isDistinctFrom => (_$data['isDistinctFrom'] as String?);

  String? get isNotDistinctFrom => (_$data['isNotDistinctFrom'] as String?);

  String? get stringEndsWith => (_$data['stringEndsWith'] as String?);

  String? get stringStartsWith => (_$data['stringStartsWith'] as String?);

  String? get like => (_$data['like'] as String?);

  String? get ilike => (_$data['ilike'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('isNil')) {
      final l$isNil = isNil;
      result$data['isNil'] = l$isNil;
    }
    if (_$data.containsKey('eq')) {
      final l$eq = eq;
      result$data['eq'] = l$eq;
    }
    if (_$data.containsKey('notEq')) {
      final l$notEq = notEq;
      result$data['notEq'] = l$notEq;
    }
    if (_$data.containsKey('in')) {
      final l$$in = $in;
      result$data['in'] = l$$in?.map((e) => e).toList();
    }
    if (_$data.containsKey('lessThan')) {
      final l$lessThan = lessThan;
      result$data['lessThan'] = l$lessThan;
    }
    if (_$data.containsKey('greaterThan')) {
      final l$greaterThan = greaterThan;
      result$data['greaterThan'] = l$greaterThan;
    }
    if (_$data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = lessThanOrEqual;
      result$data['lessThanOrEqual'] = l$lessThanOrEqual;
    }
    if (_$data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = greaterThanOrEqual;
      result$data['greaterThanOrEqual'] = l$greaterThanOrEqual;
    }
    if (_$data.containsKey('contains')) {
      final l$contains = contains;
      result$data['contains'] = l$contains;
    }
    if (_$data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = isDistinctFrom;
      result$data['isDistinctFrom'] = l$isDistinctFrom;
    }
    if (_$data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = isNotDistinctFrom;
      result$data['isNotDistinctFrom'] = l$isNotDistinctFrom;
    }
    if (_$data.containsKey('stringEndsWith')) {
      final l$stringEndsWith = stringEndsWith;
      result$data['stringEndsWith'] = l$stringEndsWith;
    }
    if (_$data.containsKey('stringStartsWith')) {
      final l$stringStartsWith = stringStartsWith;
      result$data['stringStartsWith'] = l$stringStartsWith;
    }
    if (_$data.containsKey('like')) {
      final l$like = like;
      result$data['like'] = l$like;
    }
    if (_$data.containsKey('ilike')) {
      final l$ilike = ilike;
      result$data['ilike'] = l$ilike;
    }
    return result$data;
  }

  CopyWith_Input_DistrictFilterName<Input_DistrictFilterName> get copyWith =>
      CopyWith_Input_DistrictFilterName(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DistrictFilterName ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$isNil = isNil;
    final lOther$isNil = other.isNil;
    if (_$data.containsKey('isNil') != other._$data.containsKey('isNil')) {
      return false;
    }
    if (l$isNil != lOther$isNil) {
      return false;
    }
    final l$eq = eq;
    final lOther$eq = other.eq;
    if (_$data.containsKey('eq') != other._$data.containsKey('eq')) {
      return false;
    }
    if (l$eq != lOther$eq) {
      return false;
    }
    final l$notEq = notEq;
    final lOther$notEq = other.notEq;
    if (_$data.containsKey('notEq') != other._$data.containsKey('notEq')) {
      return false;
    }
    if (l$notEq != lOther$notEq) {
      return false;
    }
    final l$$in = $in;
    final lOther$$in = other.$in;
    if (_$data.containsKey('in') != other._$data.containsKey('in')) {
      return false;
    }
    if (l$$in != null && lOther$$in != null) {
      if (l$$in.length != lOther$$in.length) {
        return false;
      }
      for (int i = 0; i < l$$in.length; i++) {
        final l$$in$entry = l$$in[i];
        final lOther$$in$entry = lOther$$in[i];
        if (l$$in$entry != lOther$$in$entry) {
          return false;
        }
      }
    } else if (l$$in != lOther$$in) {
      return false;
    }
    final l$lessThan = lessThan;
    final lOther$lessThan = other.lessThan;
    if (_$data.containsKey('lessThan') !=
        other._$data.containsKey('lessThan')) {
      return false;
    }
    if (l$lessThan != lOther$lessThan) {
      return false;
    }
    final l$greaterThan = greaterThan;
    final lOther$greaterThan = other.greaterThan;
    if (_$data.containsKey('greaterThan') !=
        other._$data.containsKey('greaterThan')) {
      return false;
    }
    if (l$greaterThan != lOther$greaterThan) {
      return false;
    }
    final l$lessThanOrEqual = lessThanOrEqual;
    final lOther$lessThanOrEqual = other.lessThanOrEqual;
    if (_$data.containsKey('lessThanOrEqual') !=
        other._$data.containsKey('lessThanOrEqual')) {
      return false;
    }
    if (l$lessThanOrEqual != lOther$lessThanOrEqual) {
      return false;
    }
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final lOther$greaterThanOrEqual = other.greaterThanOrEqual;
    if (_$data.containsKey('greaterThanOrEqual') !=
        other._$data.containsKey('greaterThanOrEqual')) {
      return false;
    }
    if (l$greaterThanOrEqual != lOther$greaterThanOrEqual) {
      return false;
    }
    final l$contains = contains;
    final lOther$contains = other.contains;
    if (_$data.containsKey('contains') !=
        other._$data.containsKey('contains')) {
      return false;
    }
    if (l$contains != lOther$contains) {
      return false;
    }
    final l$isDistinctFrom = isDistinctFrom;
    final lOther$isDistinctFrom = other.isDistinctFrom;
    if (_$data.containsKey('isDistinctFrom') !=
        other._$data.containsKey('isDistinctFrom')) {
      return false;
    }
    if (l$isDistinctFrom != lOther$isDistinctFrom) {
      return false;
    }
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final lOther$isNotDistinctFrom = other.isNotDistinctFrom;
    if (_$data.containsKey('isNotDistinctFrom') !=
        other._$data.containsKey('isNotDistinctFrom')) {
      return false;
    }
    if (l$isNotDistinctFrom != lOther$isNotDistinctFrom) {
      return false;
    }
    final l$stringEndsWith = stringEndsWith;
    final lOther$stringEndsWith = other.stringEndsWith;
    if (_$data.containsKey('stringEndsWith') !=
        other._$data.containsKey('stringEndsWith')) {
      return false;
    }
    if (l$stringEndsWith != lOther$stringEndsWith) {
      return false;
    }
    final l$stringStartsWith = stringStartsWith;
    final lOther$stringStartsWith = other.stringStartsWith;
    if (_$data.containsKey('stringStartsWith') !=
        other._$data.containsKey('stringStartsWith')) {
      return false;
    }
    if (l$stringStartsWith != lOther$stringStartsWith) {
      return false;
    }
    final l$like = like;
    final lOther$like = other.like;
    if (_$data.containsKey('like') != other._$data.containsKey('like')) {
      return false;
    }
    if (l$like != lOther$like) {
      return false;
    }
    final l$ilike = ilike;
    final lOther$ilike = other.ilike;
    if (_$data.containsKey('ilike') != other._$data.containsKey('ilike')) {
      return false;
    }
    if (l$ilike != lOther$ilike) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$isNil = isNil;
    final l$eq = eq;
    final l$notEq = notEq;
    final l$$in = $in;
    final l$lessThan = lessThan;
    final l$greaterThan = greaterThan;
    final l$lessThanOrEqual = lessThanOrEqual;
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final l$contains = contains;
    final l$isDistinctFrom = isDistinctFrom;
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final l$stringEndsWith = stringEndsWith;
    final l$stringStartsWith = stringStartsWith;
    final l$like = like;
    final l$ilike = ilike;
    return Object.hashAll([
      _$data.containsKey('isNil') ? l$isNil : const {},
      _$data.containsKey('eq') ? l$eq : const {},
      _$data.containsKey('notEq') ? l$notEq : const {},
      _$data.containsKey('in')
          ? l$$in == null
                ? null
                : Object.hashAll(l$$in.map((v) => v))
          : const {},
      _$data.containsKey('lessThan') ? l$lessThan : const {},
      _$data.containsKey('greaterThan') ? l$greaterThan : const {},
      _$data.containsKey('lessThanOrEqual') ? l$lessThanOrEqual : const {},
      _$data.containsKey('greaterThanOrEqual')
          ? l$greaterThanOrEqual
          : const {},
      _$data.containsKey('contains') ? l$contains : const {},
      _$data.containsKey('isDistinctFrom') ? l$isDistinctFrom : const {},
      _$data.containsKey('isNotDistinctFrom') ? l$isNotDistinctFrom : const {},
      _$data.containsKey('stringEndsWith') ? l$stringEndsWith : const {},
      _$data.containsKey('stringStartsWith') ? l$stringStartsWith : const {},
      _$data.containsKey('like') ? l$like : const {},
      _$data.containsKey('ilike') ? l$ilike : const {},
    ]);
  }
}

abstract class CopyWith_Input_DistrictFilterName<TRes> {
  factory CopyWith_Input_DistrictFilterName(
    Input_DistrictFilterName instance,
    TRes Function(Input_DistrictFilterName) then,
  ) = _CopyWithImpl_Input_DistrictFilterName;

  factory CopyWith_Input_DistrictFilterName.stub(TRes res) =
      _CopyWithStubImpl_Input_DistrictFilterName;

  TRes call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  });
}

class _CopyWithImpl_Input_DistrictFilterName<TRes>
    implements CopyWith_Input_DistrictFilterName<TRes> {
  _CopyWithImpl_Input_DistrictFilterName(this._instance, this._then);

  final Input_DistrictFilterName _instance;

  final TRes Function(Input_DistrictFilterName) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? isNil = _undefined,
    Object? eq = _undefined,
    Object? notEq = _undefined,
    Object? $in = _undefined,
    Object? lessThan = _undefined,
    Object? greaterThan = _undefined,
    Object? lessThanOrEqual = _undefined,
    Object? greaterThanOrEqual = _undefined,
    Object? contains = _undefined,
    Object? isDistinctFrom = _undefined,
    Object? isNotDistinctFrom = _undefined,
    Object? stringEndsWith = _undefined,
    Object? stringStartsWith = _undefined,
    Object? like = _undefined,
    Object? ilike = _undefined,
  }) => _then(
    Input_DistrictFilterName._({
      ..._instance._$data,
      if (isNil != _undefined) 'isNil': (isNil as bool?),
      if (eq != _undefined) 'eq': (eq as String?),
      if (notEq != _undefined) 'notEq': (notEq as String?),
      if ($in != _undefined) 'in': ($in as List<String>?),
      if (lessThan != _undefined) 'lessThan': (lessThan as String?),
      if (greaterThan != _undefined) 'greaterThan': (greaterThan as String?),
      if (lessThanOrEqual != _undefined)
        'lessThanOrEqual': (lessThanOrEqual as String?),
      if (greaterThanOrEqual != _undefined)
        'greaterThanOrEqual': (greaterThanOrEqual as String?),
      if (contains != _undefined) 'contains': (contains as String?),
      if (isDistinctFrom != _undefined)
        'isDistinctFrom': (isDistinctFrom as String?),
      if (isNotDistinctFrom != _undefined)
        'isNotDistinctFrom': (isNotDistinctFrom as String?),
      if (stringEndsWith != _undefined)
        'stringEndsWith': (stringEndsWith as String?),
      if (stringStartsWith != _undefined)
        'stringStartsWith': (stringStartsWith as String?),
      if (like != _undefined) 'like': (like as String?),
      if (ilike != _undefined) 'ilike': (ilike as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_DistrictFilterName<TRes>
    implements CopyWith_Input_DistrictFilterName<TRes> {
  _CopyWithStubImpl_Input_DistrictFilterName(this._res);

  TRes _res;

  call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  }) => _res;
}

class Input_DistrictFilterId {
  factory Input_DistrictFilterId({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
  }) => Input_DistrictFilterId._({
    if (isNil != null) r'isNil': isNil,
    if (eq != null) r'eq': eq,
    if (notEq != null) r'notEq': notEq,
    if ($in != null) r'in': $in,
    if (lessThan != null) r'lessThan': lessThan,
    if (greaterThan != null) r'greaterThan': greaterThan,
    if (lessThanOrEqual != null) r'lessThanOrEqual': lessThanOrEqual,
    if (greaterThanOrEqual != null) r'greaterThanOrEqual': greaterThanOrEqual,
    if (isDistinctFrom != null) r'isDistinctFrom': isDistinctFrom,
    if (isNotDistinctFrom != null) r'isNotDistinctFrom': isNotDistinctFrom,
  });

  Input_DistrictFilterId._(this._$data);

  factory Input_DistrictFilterId.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('isNil')) {
      final l$isNil = data['isNil'];
      result$data['isNil'] = (l$isNil as bool?);
    }
    if (data.containsKey('eq')) {
      final l$eq = data['eq'];
      result$data['eq'] = (l$eq as String?);
    }
    if (data.containsKey('notEq')) {
      final l$notEq = data['notEq'];
      result$data['notEq'] = (l$notEq as String?);
    }
    if (data.containsKey('in')) {
      final l$$in = data['in'];
      result$data['in'] = (l$$in as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    if (data.containsKey('lessThan')) {
      final l$lessThan = data['lessThan'];
      result$data['lessThan'] = (l$lessThan as String?);
    }
    if (data.containsKey('greaterThan')) {
      final l$greaterThan = data['greaterThan'];
      result$data['greaterThan'] = (l$greaterThan as String?);
    }
    if (data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = data['lessThanOrEqual'];
      result$data['lessThanOrEqual'] = (l$lessThanOrEqual as String?);
    }
    if (data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = data['greaterThanOrEqual'];
      result$data['greaterThanOrEqual'] = (l$greaterThanOrEqual as String?);
    }
    if (data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = data['isDistinctFrom'];
      result$data['isDistinctFrom'] = (l$isDistinctFrom as String?);
    }
    if (data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = data['isNotDistinctFrom'];
      result$data['isNotDistinctFrom'] = (l$isNotDistinctFrom as String?);
    }
    return Input_DistrictFilterId._(result$data);
  }

  Map<String, dynamic> _$data;

  bool? get isNil => (_$data['isNil'] as bool?);

  String? get eq => (_$data['eq'] as String?);

  String? get notEq => (_$data['notEq'] as String?);

  List<String>? get $in => (_$data['in'] as List<String>?);

  String? get lessThan => (_$data['lessThan'] as String?);

  String? get greaterThan => (_$data['greaterThan'] as String?);

  String? get lessThanOrEqual => (_$data['lessThanOrEqual'] as String?);

  String? get greaterThanOrEqual => (_$data['greaterThanOrEqual'] as String?);

  String? get isDistinctFrom => (_$data['isDistinctFrom'] as String?);

  String? get isNotDistinctFrom => (_$data['isNotDistinctFrom'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('isNil')) {
      final l$isNil = isNil;
      result$data['isNil'] = l$isNil;
    }
    if (_$data.containsKey('eq')) {
      final l$eq = eq;
      result$data['eq'] = l$eq;
    }
    if (_$data.containsKey('notEq')) {
      final l$notEq = notEq;
      result$data['notEq'] = l$notEq;
    }
    if (_$data.containsKey('in')) {
      final l$$in = $in;
      result$data['in'] = l$$in?.map((e) => e).toList();
    }
    if (_$data.containsKey('lessThan')) {
      final l$lessThan = lessThan;
      result$data['lessThan'] = l$lessThan;
    }
    if (_$data.containsKey('greaterThan')) {
      final l$greaterThan = greaterThan;
      result$data['greaterThan'] = l$greaterThan;
    }
    if (_$data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = lessThanOrEqual;
      result$data['lessThanOrEqual'] = l$lessThanOrEqual;
    }
    if (_$data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = greaterThanOrEqual;
      result$data['greaterThanOrEqual'] = l$greaterThanOrEqual;
    }
    if (_$data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = isDistinctFrom;
      result$data['isDistinctFrom'] = l$isDistinctFrom;
    }
    if (_$data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = isNotDistinctFrom;
      result$data['isNotDistinctFrom'] = l$isNotDistinctFrom;
    }
    return result$data;
  }

  CopyWith_Input_DistrictFilterId<Input_DistrictFilterId> get copyWith =>
      CopyWith_Input_DistrictFilterId(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DistrictFilterId || runtimeType != other.runtimeType) {
      return false;
    }
    final l$isNil = isNil;
    final lOther$isNil = other.isNil;
    if (_$data.containsKey('isNil') != other._$data.containsKey('isNil')) {
      return false;
    }
    if (l$isNil != lOther$isNil) {
      return false;
    }
    final l$eq = eq;
    final lOther$eq = other.eq;
    if (_$data.containsKey('eq') != other._$data.containsKey('eq')) {
      return false;
    }
    if (l$eq != lOther$eq) {
      return false;
    }
    final l$notEq = notEq;
    final lOther$notEq = other.notEq;
    if (_$data.containsKey('notEq') != other._$data.containsKey('notEq')) {
      return false;
    }
    if (l$notEq != lOther$notEq) {
      return false;
    }
    final l$$in = $in;
    final lOther$$in = other.$in;
    if (_$data.containsKey('in') != other._$data.containsKey('in')) {
      return false;
    }
    if (l$$in != null && lOther$$in != null) {
      if (l$$in.length != lOther$$in.length) {
        return false;
      }
      for (int i = 0; i < l$$in.length; i++) {
        final l$$in$entry = l$$in[i];
        final lOther$$in$entry = lOther$$in[i];
        if (l$$in$entry != lOther$$in$entry) {
          return false;
        }
      }
    } else if (l$$in != lOther$$in) {
      return false;
    }
    final l$lessThan = lessThan;
    final lOther$lessThan = other.lessThan;
    if (_$data.containsKey('lessThan') !=
        other._$data.containsKey('lessThan')) {
      return false;
    }
    if (l$lessThan != lOther$lessThan) {
      return false;
    }
    final l$greaterThan = greaterThan;
    final lOther$greaterThan = other.greaterThan;
    if (_$data.containsKey('greaterThan') !=
        other._$data.containsKey('greaterThan')) {
      return false;
    }
    if (l$greaterThan != lOther$greaterThan) {
      return false;
    }
    final l$lessThanOrEqual = lessThanOrEqual;
    final lOther$lessThanOrEqual = other.lessThanOrEqual;
    if (_$data.containsKey('lessThanOrEqual') !=
        other._$data.containsKey('lessThanOrEqual')) {
      return false;
    }
    if (l$lessThanOrEqual != lOther$lessThanOrEqual) {
      return false;
    }
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final lOther$greaterThanOrEqual = other.greaterThanOrEqual;
    if (_$data.containsKey('greaterThanOrEqual') !=
        other._$data.containsKey('greaterThanOrEqual')) {
      return false;
    }
    if (l$greaterThanOrEqual != lOther$greaterThanOrEqual) {
      return false;
    }
    final l$isDistinctFrom = isDistinctFrom;
    final lOther$isDistinctFrom = other.isDistinctFrom;
    if (_$data.containsKey('isDistinctFrom') !=
        other._$data.containsKey('isDistinctFrom')) {
      return false;
    }
    if (l$isDistinctFrom != lOther$isDistinctFrom) {
      return false;
    }
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final lOther$isNotDistinctFrom = other.isNotDistinctFrom;
    if (_$data.containsKey('isNotDistinctFrom') !=
        other._$data.containsKey('isNotDistinctFrom')) {
      return false;
    }
    if (l$isNotDistinctFrom != lOther$isNotDistinctFrom) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$isNil = isNil;
    final l$eq = eq;
    final l$notEq = notEq;
    final l$$in = $in;
    final l$lessThan = lessThan;
    final l$greaterThan = greaterThan;
    final l$lessThanOrEqual = lessThanOrEqual;
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final l$isDistinctFrom = isDistinctFrom;
    final l$isNotDistinctFrom = isNotDistinctFrom;
    return Object.hashAll([
      _$data.containsKey('isNil') ? l$isNil : const {},
      _$data.containsKey('eq') ? l$eq : const {},
      _$data.containsKey('notEq') ? l$notEq : const {},
      _$data.containsKey('in')
          ? l$$in == null
                ? null
                : Object.hashAll(l$$in.map((v) => v))
          : const {},
      _$data.containsKey('lessThan') ? l$lessThan : const {},
      _$data.containsKey('greaterThan') ? l$greaterThan : const {},
      _$data.containsKey('lessThanOrEqual') ? l$lessThanOrEqual : const {},
      _$data.containsKey('greaterThanOrEqual')
          ? l$greaterThanOrEqual
          : const {},
      _$data.containsKey('isDistinctFrom') ? l$isDistinctFrom : const {},
      _$data.containsKey('isNotDistinctFrom') ? l$isNotDistinctFrom : const {},
    ]);
  }
}
