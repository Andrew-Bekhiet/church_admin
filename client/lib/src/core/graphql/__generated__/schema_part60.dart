// Part 60 of the schema
part of "schema.graphql.dart";

abstract class CopyWith_Input_MeetingDayFilterDay<TRes> {
  factory CopyWith_Input_MeetingDayFilterDay(
    Input_MeetingDayFilterDay instance,
    TRes Function(Input_MeetingDayFilterDay) then,
  ) = _CopyWithImpl_Input_MeetingDayFilterDay;

  factory CopyWith_Input_MeetingDayFilterDay.stub(TRes res) =
      _CopyWithStubImpl_Input_MeetingDayFilterDay;

  TRes call({
    bool? isNil,
    DateTime? eq,
    DateTime? notEq,
    List<DateTime>? $in,
    DateTime? lessThan,
    DateTime? greaterThan,
    DateTime? lessThanOrEqual,
    DateTime? greaterThanOrEqual,
    DateTime? isDistinctFrom,
    DateTime? isNotDistinctFrom,
  });
}

class _CopyWithImpl_Input_MeetingDayFilterDay<TRes>
    implements CopyWith_Input_MeetingDayFilterDay<TRes> {
  _CopyWithImpl_Input_MeetingDayFilterDay(this._instance, this._then);

  final Input_MeetingDayFilterDay _instance;

  final TRes Function(Input_MeetingDayFilterDay) _then;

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
    Input_MeetingDayFilterDay._({
      ..._instance._$data,
      if (isNil != _undefined) 'isNil': (isNil as bool?),
      if (eq != _undefined) 'eq': (eq as DateTime?),
      if (notEq != _undefined) 'notEq': (notEq as DateTime?),
      if ($in != _undefined) 'in': ($in as List<DateTime>?),
      if (lessThan != _undefined) 'lessThan': (lessThan as DateTime?),
      if (greaterThan != _undefined) 'greaterThan': (greaterThan as DateTime?),
      if (lessThanOrEqual != _undefined)
        'lessThanOrEqual': (lessThanOrEqual as DateTime?),
      if (greaterThanOrEqual != _undefined)
        'greaterThanOrEqual': (greaterThanOrEqual as DateTime?),
      if (isDistinctFrom != _undefined)
        'isDistinctFrom': (isDistinctFrom as DateTime?),
      if (isNotDistinctFrom != _undefined)
        'isNotDistinctFrom': (isNotDistinctFrom as DateTime?),
    }),
  );
}

class _CopyWithStubImpl_Input_MeetingDayFilterDay<TRes>
    implements CopyWith_Input_MeetingDayFilterDay<TRes> {
  _CopyWithStubImpl_Input_MeetingDayFilterDay(this._res);

  TRes _res;

  call({
    bool? isNil,
    DateTime? eq,
    DateTime? notEq,
    List<DateTime>? $in,
    DateTime? lessThan,
    DateTime? greaterThan,
    DateTime? lessThanOrEqual,
    DateTime? greaterThanOrEqual,
    DateTime? isDistinctFrom,
    DateTime? isNotDistinctFrom,
  }) => _res;
}

class Input_MeetingDayFilterMeetingId {
  factory Input_MeetingDayFilterMeetingId({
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
  }) => Input_MeetingDayFilterMeetingId._({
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

  Input_MeetingDayFilterMeetingId._(this._$data);

  factory Input_MeetingDayFilterMeetingId.fromJson(Map<String, dynamic> data) {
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
    return Input_MeetingDayFilterMeetingId._(result$data);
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

  CopyWith_Input_MeetingDayFilterMeetingId<Input_MeetingDayFilterMeetingId>
  get copyWith => CopyWith_Input_MeetingDayFilterMeetingId(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_MeetingDayFilterMeetingId ||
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

abstract class CopyWith_Input_MeetingDayFilterMeetingId<TRes> {
  factory CopyWith_Input_MeetingDayFilterMeetingId(
    Input_MeetingDayFilterMeetingId instance,
    TRes Function(Input_MeetingDayFilterMeetingId) then,
  ) = _CopyWithImpl_Input_MeetingDayFilterMeetingId;

  factory CopyWith_Input_MeetingDayFilterMeetingId.stub(TRes res) =
      _CopyWithStubImpl_Input_MeetingDayFilterMeetingId;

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

class _CopyWithImpl_Input_MeetingDayFilterMeetingId<TRes>
    implements CopyWith_Input_MeetingDayFilterMeetingId<TRes> {
  _CopyWithImpl_Input_MeetingDayFilterMeetingId(this._instance, this._then);

  final Input_MeetingDayFilterMeetingId _instance;

  final TRes Function(Input_MeetingDayFilterMeetingId) _then;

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
    Input_MeetingDayFilterMeetingId._({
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

class _CopyWithStubImpl_Input_MeetingDayFilterMeetingId<TRes>
    implements CopyWith_Input_MeetingDayFilterMeetingId<TRes> {
  _CopyWithStubImpl_Input_MeetingDayFilterMeetingId(this._res);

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

class Input_MeetingDayFilterInput {
  factory Input_MeetingDayFilterInput({
    List<Input_MeetingDayFilterInput>? and,
    List<Input_MeetingDayFilterInput>? or,
    List<Input_MeetingDayFilterInput>? not,
    Input_MeetingDayFilterMeetingId? meetingId,
    Input_MeetingDayFilterDay? day,
    Input_MeetingDayFilterStudyYearId? studyYearId,
    Input_MeetingDayFilterGender? gender,
    Input_MeetingDayFilterPersonsCount? personsCount,
    Input_MeetingDayFilterServantsCount? servantsCount,
    Input_MeetingDayFilterTotalCount? totalCount,
    Input_MeetingFilterInput? meeting,
    Input_StudyYearFilterInput? studyYear,
  }) => Input_MeetingDayFilterInput._({
    if (and != null) r'and': and,
    if (or != null) r'or': or,
    if (not != null) r'not': not,
    if (meetingId != null) r'meetingId': meetingId,
    if (day != null) r'day': day,
    if (studyYearId != null) r'studyYearId': studyYearId,
    if (gender != null) r'gender': gender,
    if (personsCount != null) r'personsCount': personsCount,
    if (servantsCount != null) r'servantsCount': servantsCount,
    if (totalCount != null) r'totalCount': totalCount,
    if (meeting != null) r'meeting': meeting,
    if (studyYear != null) r'studyYear': studyYear,
  });

  Input_MeetingDayFilterInput._(this._$data);

  factory Input_MeetingDayFilterInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('and')) {
      final l$and = data['and'];
      result$data['and'] = (l$and as List<dynamic>?)
          ?.map(
            (e) => Input_MeetingDayFilterInput.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('or')) {
      final l$or = data['or'];
      result$data['or'] = (l$or as List<dynamic>?)
          ?.map(
            (e) => Input_MeetingDayFilterInput.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('not')) {
      final l$not = data['not'];
      result$data['not'] = (l$not as List<dynamic>?)
          ?.map(
            (e) => Input_MeetingDayFilterInput.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('meetingId')) {
      final l$meetingId = data['meetingId'];
      result$data['meetingId'] = l$meetingId == null
          ? null
          : Input_MeetingDayFilterMeetingId.fromJson(
              (l$meetingId as Map<String, dynamic>),
            );
    }
    if (data.containsKey('day')) {
      final l$day = data['day'];
      result$data['day'] = l$day == null
          ? null
          : Input_MeetingDayFilterDay.fromJson((l$day as Map<String, dynamic>));
    }
    if (data.containsKey('studyYearId')) {
      final l$studyYearId = data['studyYearId'];
      result$data['studyYearId'] = l$studyYearId == null
          ? null
          : Input_MeetingDayFilterStudyYearId.fromJson(
              (l$studyYearId as Map<String, dynamic>),
            );
    }
    if (data.containsKey('gender')) {
      final l$gender = data['gender'];
      result$data['gender'] = l$gender == null
          ? null
          : Input_MeetingDayFilterGender.fromJson(
              (l$gender as Map<String, dynamic>),
            );
    }
    if (data.containsKey('personsCount')) {
      final l$personsCount = data['personsCount'];
      result$data['personsCount'] = l$personsCount == null
          ? null
          : Input_MeetingDayFilterPersonsCount.fromJson(
              (l$personsCount as Map<String, dynamic>),
            );
    }
    if (data.containsKey('servantsCount')) {
      final l$servantsCount = data['servantsCount'];
      result$data['servantsCount'] = l$servantsCount == null
          ? null
          : Input_MeetingDayFilterServantsCount.fromJson(
              (l$servantsCount as Map<String, dynamic>),
            );
    }
    if (data.containsKey('totalCount')) {
      final l$totalCount = data['totalCount'];
      result$data['totalCount'] = l$totalCount == null
          ? null
          : Input_MeetingDayFilterTotalCount.fromJson(
              (l$totalCount as Map<String, dynamic>),
            );
    }
    if (data.containsKey('meeting')) {
      final l$meeting = data['meeting'];
      result$data['meeting'] = l$meeting == null
          ? null
          : Input_MeetingFilterInput.fromJson(
              (l$meeting as Map<String, dynamic>),
            );
    }
    if (data.containsKey('studyYear')) {
      final l$studyYear = data['studyYear'];
      result$data['studyYear'] = l$studyYear == null
          ? null
          : Input_StudyYearFilterInput.fromJson(
              (l$studyYear as Map<String, dynamic>),
            );
    }
    return Input_MeetingDayFilterInput._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_MeetingDayFilterInput>? get and =>
      (_$data['and'] as List<Input_MeetingDayFilterInput>?);

  List<Input_MeetingDayFilterInput>? get or =>
      (_$data['or'] as List<Input_MeetingDayFilterInput>?);

  List<Input_MeetingDayFilterInput>? get not =>
      (_$data['not'] as List<Input_MeetingDayFilterInput>?);

  Input_MeetingDayFilterMeetingId? get meetingId =>
      (_$data['meetingId'] as Input_MeetingDayFilterMeetingId?);

  Input_MeetingDayFilterDay? get day =>
      (_$data['day'] as Input_MeetingDayFilterDay?);

  Input_MeetingDayFilterStudyYearId? get studyYearId =>
      (_$data['studyYearId'] as Input_MeetingDayFilterStudyYearId?);

  Input_MeetingDayFilterGender? get gender =>
      (_$data['gender'] as Input_MeetingDayFilterGender?);

  Input_MeetingDayFilterPersonsCount? get personsCount =>
      (_$data['personsCount'] as Input_MeetingDayFilterPersonsCount?);

  Input_MeetingDayFilterServantsCount? get servantsCount =>
      (_$data['servantsCount'] as Input_MeetingDayFilterServantsCount?);

  Input_MeetingDayFilterTotalCount? get totalCount =>
      (_$data['totalCount'] as Input_MeetingDayFilterTotalCount?);

  Input_MeetingFilterInput? get meeting =>
      (_$data['meeting'] as Input_MeetingFilterInput?);

  Input_StudyYearFilterInput? get studyYear =>
      (_$data['studyYear'] as Input_StudyYearFilterInput?);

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
    if (_$data.containsKey('meetingId')) {
      final l$meetingId = meetingId;
      result$data['meetingId'] = l$meetingId?.toJson();
    }
    if (_$data.containsKey('day')) {
      final l$day = day;
      result$data['day'] = l$day?.toJson();
    }
    if (_$data.containsKey('studyYearId')) {
      final l$studyYearId = studyYearId;
      result$data['studyYearId'] = l$studyYearId?.toJson();
    }
    if (_$data.containsKey('gender')) {
      final l$gender = gender;
      result$data['gender'] = l$gender?.toJson();
    }
    if (_$data.containsKey('personsCount')) {
      final l$personsCount = personsCount;
      result$data['personsCount'] = l$personsCount?.toJson();
    }
    if (_$data.containsKey('servantsCount')) {
      final l$servantsCount = servantsCount;
      result$data['servantsCount'] = l$servantsCount?.toJson();
    }
    if (_$data.containsKey('totalCount')) {
      final l$totalCount = totalCount;
      result$data['totalCount'] = l$totalCount?.toJson();
    }
    if (_$data.containsKey('meeting')) {
      final l$meeting = meeting;
      result$data['meeting'] = l$meeting?.toJson();
    }
    if (_$data.containsKey('studyYear')) {
      final l$studyYear = studyYear;
      result$data['studyYear'] = l$studyYear?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_MeetingDayFilterInput<Input_MeetingDayFilterInput>
  get copyWith => CopyWith_Input_MeetingDayFilterInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_MeetingDayFilterInput ||
        runtimeType != other.runtimeType) {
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
    final l$meetingId = meetingId;
    final lOther$meetingId = other.meetingId;
    if (_$data.containsKey('meetingId') !=
        other._$data.containsKey('meetingId')) {
      return false;
    }
    if (l$meetingId != lOther$meetingId) {
      return false;
    }
    final l$day = day;
    final lOther$day = other.day;
    if (_$data.containsKey('day') != other._$data.containsKey('day')) {
      return false;
    }
    if (l$day != lOther$day) {
      return false;
    }
    final l$studyYearId = studyYearId;
    final lOther$studyYearId = other.studyYearId;
    if (_$data.containsKey('studyYearId') !=
        other._$data.containsKey('studyYearId')) {
      return false;
    }
    if (l$studyYearId != lOther$studyYearId) {
      return false;
    }
    final l$gender = gender;
    final lOther$gender = other.gender;
    if (_$data.containsKey('gender') != other._$data.containsKey('gender')) {
      return false;
    }
    if (l$gender != lOther$gender) {
      return false;
    }
    final l$personsCount = personsCount;
    final lOther$personsCount = other.personsCount;
    if (_$data.containsKey('personsCount') !=
        other._$data.containsKey('personsCount')) {
      return false;
    }
    if (l$personsCount != lOther$personsCount) {
      return false;
    }
    final l$servantsCount = servantsCount;
    final lOther$servantsCount = other.servantsCount;
    if (_$data.containsKey('servantsCount') !=
        other._$data.containsKey('servantsCount')) {
      return false;
    }
    if (l$servantsCount != lOther$servantsCount) {
      return false;
    }
    final l$totalCount = totalCount;
    final lOther$totalCount = other.totalCount;
    if (_$data.containsKey('totalCount') !=
        other._$data.containsKey('totalCount')) {
      return false;
    }
    if (l$totalCount != lOther$totalCount) {
      return false;
    }
    final l$meeting = meeting;
    final lOther$meeting = other.meeting;
    if (_$data.containsKey('meeting') != other._$data.containsKey('meeting')) {
      return false;
    }
    if (l$meeting != lOther$meeting) {
      return false;
    }
    final l$studyYear = studyYear;
    final lOther$studyYear = other.studyYear;
    if (_$data.containsKey('studyYear') !=
        other._$data.containsKey('studyYear')) {
      return false;
    }
    if (l$studyYear != lOther$studyYear) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$and = and;
    final l$or = or;
    final l$not = not;
    final l$meetingId = meetingId;
    final l$day = day;
    final l$studyYearId = studyYearId;
    final l$gender = gender;
    final l$personsCount = personsCount;
    final l$servantsCount = servantsCount;
    final l$totalCount = totalCount;
    final l$meeting = meeting;
    final l$studyYear = studyYear;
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
      _$data.containsKey('meetingId') ? l$meetingId : const {},
      _$data.containsKey('day') ? l$day : const {},
      _$data.containsKey('studyYearId') ? l$studyYearId : const {},
      _$data.containsKey('gender') ? l$gender : const {},
      _$data.containsKey('personsCount') ? l$personsCount : const {},
      _$data.containsKey('servantsCount') ? l$servantsCount : const {},
      _$data.containsKey('totalCount') ? l$totalCount : const {},
      _$data.containsKey('meeting') ? l$meeting : const {},
      _$data.containsKey('studyYear') ? l$studyYear : const {},
    ]);
  }
}

abstract class CopyWith_Input_MeetingDayFilterInput<TRes> {
  factory CopyWith_Input_MeetingDayFilterInput(
    Input_MeetingDayFilterInput instance,
    TRes Function(Input_MeetingDayFilterInput) then,
  ) = _CopyWithImpl_Input_MeetingDayFilterInput;

  factory CopyWith_Input_MeetingDayFilterInput.stub(TRes res) =
      _CopyWithStubImpl_Input_MeetingDayFilterInput;

  TRes call({
    List<Input_MeetingDayFilterInput>? and,
    List<Input_MeetingDayFilterInput>? or,
    List<Input_MeetingDayFilterInput>? not,
    Input_MeetingDayFilterMeetingId? meetingId,
    Input_MeetingDayFilterDay? day,
    Input_MeetingDayFilterStudyYearId? studyYearId,
    Input_MeetingDayFilterGender? gender,
    Input_MeetingDayFilterPersonsCount? personsCount,
    Input_MeetingDayFilterServantsCount? servantsCount,
    Input_MeetingDayFilterTotalCount? totalCount,
    Input_MeetingFilterInput? meeting,
    Input_StudyYearFilterInput? studyYear,
  });
  TRes and(
    Iterable<Input_MeetingDayFilterInput>? Function(
      Iterable<
        CopyWith_Input_MeetingDayFilterInput<Input_MeetingDayFilterInput>
      >?,
    )
    _fn,
  );
  TRes or(
    Iterable<Input_MeetingDayFilterInput>? Function(
      Iterable<
        CopyWith_Input_MeetingDayFilterInput<Input_MeetingDayFilterInput>
      >?,
    )
    _fn,
  );
  TRes not(
    Iterable<Input_MeetingDayFilterInput>? Function(
      Iterable<
        CopyWith_Input_MeetingDayFilterInput<Input_MeetingDayFilterInput>
      >?,
    )
    _fn,
  );
  CopyWith_Input_MeetingDayFilterMeetingId<TRes> get meetingId;
  CopyWith_Input_MeetingDayFilterDay<TRes> get day;
  CopyWith_Input_MeetingDayFilterStudyYearId<TRes> get studyYearId;
  CopyWith_Input_MeetingDayFilterGender<TRes> get gender;
  CopyWith_Input_MeetingDayFilterPersonsCount<TRes> get personsCount;
  CopyWith_Input_MeetingDayFilterServantsCount<TRes> get servantsCount;
  CopyWith_Input_MeetingDayFilterTotalCount<TRes> get totalCount;
  CopyWith_Input_MeetingFilterInput<TRes> get meeting;
  CopyWith_Input_StudyYearFilterInput<TRes> get studyYear;
}

class _CopyWithImpl_Input_MeetingDayFilterInput<TRes>
    implements CopyWith_Input_MeetingDayFilterInput<TRes> {
  _CopyWithImpl_Input_MeetingDayFilterInput(this._instance, this._then);

  final Input_MeetingDayFilterInput _instance;

  final TRes Function(Input_MeetingDayFilterInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? and = _undefined,
    Object? or = _undefined,
    Object? not = _undefined,
    Object? meetingId = _undefined,
    Object? day = _undefined,
    Object? studyYearId = _undefined,
    Object? gender = _undefined,
    Object? personsCount = _undefined,
    Object? servantsCount = _undefined,
    Object? totalCount = _undefined,
    Object? meeting = _undefined,
    Object? studyYear = _undefined,
  }) => _then(
    Input_MeetingDayFilterInput._({
      ..._instance._$data,
      if (and != _undefined) 'and': (and as List<Input_MeetingDayFilterInput>?),
      if (or != _undefined) 'or': (or as List<Input_MeetingDayFilterInput>?),
      if (not != _undefined) 'not': (not as List<Input_MeetingDayFilterInput>?),
      if (meetingId != _undefined)
        'meetingId': (meetingId as Input_MeetingDayFilterMeetingId?),
      if (day != _undefined) 'day': (day as Input_MeetingDayFilterDay?),
      if (studyYearId != _undefined)
        'studyYearId': (studyYearId as Input_MeetingDayFilterStudyYearId?),
      if (gender != _undefined)
        'gender': (gender as Input_MeetingDayFilterGender?),
      if (personsCount != _undefined)
        'personsCount': (personsCount as Input_MeetingDayFilterPersonsCount?),
      if (servantsCount != _undefined)
        'servantsCount':
            (servantsCount as Input_MeetingDayFilterServantsCount?),
      if (totalCount != _undefined)
        'totalCount': (totalCount as Input_MeetingDayFilterTotalCount?),
      if (meeting != _undefined)
        'meeting': (meeting as Input_MeetingFilterInput?),
      if (studyYear != _undefined)
        'studyYear': (studyYear as Input_StudyYearFilterInput?),
    }),
  );

  TRes and(
    Iterable<Input_MeetingDayFilterInput>? Function(
      Iterable<
        CopyWith_Input_MeetingDayFilterInput<Input_MeetingDayFilterInput>
      >?,
    )
    _fn,
  ) => call(
    and: _fn(
      _instance.and?.map(
        (e) => CopyWith_Input_MeetingDayFilterInput(e, (i) => i),
      ),
    )?.toList(),
  );

  TRes or(
    Iterable<Input_MeetingDayFilterInput>? Function(
      Iterable<
        CopyWith_Input_MeetingDayFilterInput<Input_MeetingDayFilterInput>
      >?,
    )
    _fn,
  ) => call(
    or: _fn(
      _instance.or?.map(
        (e) => CopyWith_Input_MeetingDayFilterInput(e, (i) => i),
      ),
    )?.toList(),
  );

  TRes not(
    Iterable<Input_MeetingDayFilterInput>? Function(
      Iterable<
        CopyWith_Input_MeetingDayFilterInput<Input_MeetingDayFilterInput>
      >?,
    )
    _fn,
  ) => call(
    not: _fn(
      _instance.not?.map(
        (e) => CopyWith_Input_MeetingDayFilterInput(e, (i) => i),
      ),
    )?.toList(),
  );

  CopyWith_Input_MeetingDayFilterMeetingId<TRes> get meetingId {
    final local$meetingId = _instance.meetingId;
    return local$meetingId == null
        ? CopyWith_Input_MeetingDayFilterMeetingId.stub(_then(_instance))
        : CopyWith_Input_MeetingDayFilterMeetingId(
            local$meetingId,
            (e) => call(meetingId: e),
          );
  }

  CopyWith_Input_MeetingDayFilterDay<TRes> get day {
    final local$day = _instance.day;
    return local$day == null
        ? CopyWith_Input_MeetingDayFilterDay.stub(_then(_instance))
        : CopyWith_Input_MeetingDayFilterDay(local$day, (e) => call(day: e));
  }

  CopyWith_Input_MeetingDayFilterStudyYearId<TRes> get studyYearId {
    final local$studyYearId = _instance.studyYearId;
    return local$studyYearId == null
        ? CopyWith_Input_MeetingDayFilterStudyYearId.stub(_then(_instance))
        : CopyWith_Input_MeetingDayFilterStudyYearId(
            local$studyYearId,
            (e) => call(studyYearId: e),
          );
  }

  CopyWith_Input_MeetingDayFilterGender<TRes> get gender {
    final local$gender = _instance.gender;
    return local$gender == null
        ? CopyWith_Input_MeetingDayFilterGender.stub(_then(_instance))
        : CopyWith_Input_MeetingDayFilterGender(
            local$gender,
            (e) => call(gender: e),
          );
  }

  CopyWith_Input_MeetingDayFilterPersonsCount<TRes> get personsCount {
    final local$personsCount = _instance.personsCount;
    return local$personsCount == null
        ? CopyWith_Input_MeetingDayFilterPersonsCount.stub(_then(_instance))
        : CopyWith_Input_MeetingDayFilterPersonsCount(
            local$personsCount,
            (e) => call(personsCount: e),
          );
  }

  CopyWith_Input_MeetingDayFilterServantsCount<TRes> get servantsCount {
    final local$servantsCount = _instance.servantsCount;
    return local$servantsCount == null
        ? CopyWith_Input_MeetingDayFilterServantsCount.stub(_then(_instance))
        : CopyWith_Input_MeetingDayFilterServantsCount(
            local$servantsCount,
            (e) => call(servantsCount: e),
          );
  }

  CopyWith_Input_MeetingDayFilterTotalCount<TRes> get totalCount {
    final local$totalCount = _instance.totalCount;
    return local$totalCount == null
        ? CopyWith_Input_MeetingDayFilterTotalCount.stub(_then(_instance))
        : CopyWith_Input_MeetingDayFilterTotalCount(
            local$totalCount,
            (e) => call(totalCount: e),
          );
  }

  CopyWith_Input_MeetingFilterInput<TRes> get meeting {
    final local$meeting = _instance.meeting;
    return local$meeting == null
        ? CopyWith_Input_MeetingFilterInput.stub(_then(_instance))
        : CopyWith_Input_MeetingFilterInput(
            local$meeting,
            (e) => call(meeting: e),
          );
  }

  CopyWith_Input_StudyYearFilterInput<TRes> get studyYear {
    final local$studyYear = _instance.studyYear;
    return local$studyYear == null
        ? CopyWith_Input_StudyYearFilterInput.stub(_then(_instance))
        : CopyWith_Input_StudyYearFilterInput(
            local$studyYear,
            (e) => call(studyYear: e),
          );
  }
}

class _CopyWithStubImpl_Input_MeetingDayFilterInput<TRes>
    implements CopyWith_Input_MeetingDayFilterInput<TRes> {
  _CopyWithStubImpl_Input_MeetingDayFilterInput(this._res);

  TRes _res;

  call({
    List<Input_MeetingDayFilterInput>? and,
    List<Input_MeetingDayFilterInput>? or,
    List<Input_MeetingDayFilterInput>? not,
    Input_MeetingDayFilterMeetingId? meetingId,
    Input_MeetingDayFilterDay? day,
    Input_MeetingDayFilterStudyYearId? studyYearId,
    Input_MeetingDayFilterGender? gender,
    Input_MeetingDayFilterPersonsCount? personsCount,
    Input_MeetingDayFilterServantsCount? servantsCount,
    Input_MeetingDayFilterTotalCount? totalCount,
    Input_MeetingFilterInput? meeting,
    Input_StudyYearFilterInput? studyYear,
  }) => _res;

  and(_fn) => _res;

  or(_fn) => _res;

  not(_fn) => _res;

  CopyWith_Input_MeetingDayFilterMeetingId<TRes> get meetingId =>
      CopyWith_Input_MeetingDayFilterMeetingId.stub(_res);

  CopyWith_Input_MeetingDayFilterDay<TRes> get day =>
      CopyWith_Input_MeetingDayFilterDay.stub(_res);

  CopyWith_Input_MeetingDayFilterStudyYearId<TRes> get studyYearId =>
      CopyWith_Input_MeetingDayFilterStudyYearId.stub(_res);

  CopyWith_Input_MeetingDayFilterGender<TRes> get gender =>
      CopyWith_Input_MeetingDayFilterGender.stub(_res);

  CopyWith_Input_MeetingDayFilterPersonsCount<TRes> get personsCount =>
      CopyWith_Input_MeetingDayFilterPersonsCount.stub(_res);

  CopyWith_Input_MeetingDayFilterServantsCount<TRes> get servantsCount =>
      CopyWith_Input_MeetingDayFilterServantsCount.stub(_res);

  CopyWith_Input_MeetingDayFilterTotalCount<TRes> get totalCount =>
      CopyWith_Input_MeetingDayFilterTotalCount.stub(_res);

  CopyWith_Input_MeetingFilterInput<TRes> get meeting =>
      CopyWith_Input_MeetingFilterInput.stub(_res);

  CopyWith_Input_StudyYearFilterInput<TRes> get studyYear =>
      CopyWith_Input_StudyYearFilterInput.stub(_res);
}

class Input_MeetingDaySortInput {
  factory Input_MeetingDaySortInput({
    Enum_SortOrder? order,
    required Enum_MeetingDaySortField field,
  }) => Input_MeetingDaySortInput._({
    if (order != null) r'order': order,
    r'field': field,
  });

  Input_MeetingDaySortInput._(this._$data);

  factory Input_MeetingDaySortInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('order')) {
      final l$order = data['order'];
      result$data['order'] = l$order == null
          ? null
          : fromJson_Enum_SortOrder((l$order as String));
    }
    final l$field = data['field'];
    result$data['field'] = fromJson_Enum_MeetingDaySortField(
      (l$field as String),
    );
    return Input_MeetingDaySortInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_SortOrder? get order => (_$data['order'] as Enum_SortOrder?);

  Enum_MeetingDaySortField get field =>
      (_$data['field'] as Enum_MeetingDaySortField);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('order')) {
      final l$order = order;
      result$data['order'] = l$order == null
          ? null
          : toJson_Enum_SortOrder(l$order);
    }
    final l$field = field;
    result$data['field'] = toJson_Enum_MeetingDaySortField(l$field);
    return result$data;
  }

  CopyWith_Input_MeetingDaySortInput<Input_MeetingDaySortInput> get copyWith =>
      CopyWith_Input_MeetingDaySortInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_MeetingDaySortInput ||
        runtimeType != other.runtimeType) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$order = order;
    final l$field = field;
    return Object.hashAll([
      _$data.containsKey('order') ? l$order : const {},
      l$field,
    ]);
  }
}

abstract class CopyWith_Input_MeetingDaySortInput<TRes> {
  factory CopyWith_Input_MeetingDaySortInput(
    Input_MeetingDaySortInput instance,
    TRes Function(Input_MeetingDaySortInput) then,
  ) = _CopyWithImpl_Input_MeetingDaySortInput;

  factory CopyWith_Input_MeetingDaySortInput.stub(TRes res) =
      _CopyWithStubImpl_Input_MeetingDaySortInput;

  TRes call({Enum_SortOrder? order, Enum_MeetingDaySortField? field});
}

class _CopyWithImpl_Input_MeetingDaySortInput<TRes>
    implements CopyWith_Input_MeetingDaySortInput<TRes> {
  _CopyWithImpl_Input_MeetingDaySortInput(this._instance, this._then);

  final Input_MeetingDaySortInput _instance;

  final TRes Function(Input_MeetingDaySortInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? order = _undefined, Object? field = _undefined}) => _then(
    Input_MeetingDaySortInput._({
      ..._instance._$data,
      if (order != _undefined) 'order': (order as Enum_SortOrder?),
      if (field != _undefined && field != null)
        'field': (field as Enum_MeetingDaySortField),
    }),
  );
}

class _CopyWithStubImpl_Input_MeetingDaySortInput<TRes>
    implements CopyWith_Input_MeetingDaySortInput<TRes> {
  _CopyWithStubImpl_Input_MeetingDaySortInput(this._res);

  TRes _res;

  call({Enum_SortOrder? order, Enum_MeetingDaySortField? field}) => _res;
}

class Input_UpdateMeetingInput {
  factory Input_UpdateMeetingInput({
    String? name,
    Enum_MeetingAudience? audience,
    bool? isArchived,
    int? color,
    bool? showKodasCheckbox,
    int? autoAttendanceWeekday,
    DateTime? autoAttendanceStartTime,
    DateTime? autoAttendanceEndTime,
    DateTime? autoCommunionStartTime,
    DateTime? autoCommunionEndTime,
    bool? autoAttendanceRecordsServants,
  }) => Input_UpdateMeetingInput._({
    if (name != null) r'name': name,
    if (audience != null) r'audience': audience,
    if (isArchived != null) r'isArchived': isArchived,
    if (color != null) r'color': color,
    if (showKodasCheckbox != null) r'showKodasCheckbox': showKodasCheckbox,
    if (autoAttendanceWeekday != null)
      r'autoAttendanceWeekday': autoAttendanceWeekday,
    if (autoAttendanceStartTime != null)
      r'autoAttendanceStartTime': autoAttendanceStartTime,
    if (autoAttendanceEndTime != null)
      r'autoAttendanceEndTime': autoAttendanceEndTime,
    if (autoCommunionStartTime != null)
      r'autoCommunionStartTime': autoCommunionStartTime,
    if (autoCommunionEndTime != null)
      r'autoCommunionEndTime': autoCommunionEndTime,
    if (autoAttendanceRecordsServants != null)
      r'autoAttendanceRecordsServants': autoAttendanceRecordsServants,
  });

  Input_UpdateMeetingInput._(this._$data);

  factory Input_UpdateMeetingInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = (l$name as String?);
    }
    if (data.containsKey('audience')) {
      final l$audience = data['audience'];
      result$data['audience'] = l$audience == null
          ? null
          : fromJson_Enum_MeetingAudience((l$audience as String));
    }
    if (data.containsKey('isArchived')) {
      final l$isArchived = data['isArchived'];
      result$data['isArchived'] = (l$isArchived as bool?);
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = (l$color as int?);
    }
    if (data.containsKey('showKodasCheckbox')) {
      final l$showKodasCheckbox = data['showKodasCheckbox'];
      result$data['showKodasCheckbox'] = (l$showKodasCheckbox as bool?);
    }
    if (data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = data['autoAttendanceWeekday'];
      result$data['autoAttendanceWeekday'] = (l$autoAttendanceWeekday as int?);
    }
    if (data.containsKey('autoAttendanceStartTime')) {
      final l$autoAttendanceStartTime = data['autoAttendanceStartTime'];
      result$data['autoAttendanceStartTime'] = l$autoAttendanceStartTime == null
          ? null
          : timeFromString(l$autoAttendanceStartTime);
    }
    if (data.containsKey('autoAttendanceEndTime')) {
      final l$autoAttendanceEndTime = data['autoAttendanceEndTime'];
      result$data['autoAttendanceEndTime'] = l$autoAttendanceEndTime == null
          ? null
          : timeFromString(l$autoAttendanceEndTime);
    }
    if (data.containsKey('autoCommunionStartTime')) {
      final l$autoCommunionStartTime = data['autoCommunionStartTime'];
      result$data['autoCommunionStartTime'] = l$autoCommunionStartTime == null
          ? null
          : timeFromString(l$autoCommunionStartTime);
    }
    if (data.containsKey('autoCommunionEndTime')) {
      final l$autoCommunionEndTime = data['autoCommunionEndTime'];
      result$data['autoCommunionEndTime'] = l$autoCommunionEndTime == null
          ? null
          : timeFromString(l$autoCommunionEndTime);
    }
    if (data.containsKey('autoAttendanceRecordsServants')) {
      final l$autoAttendanceRecordsServants =
          data['autoAttendanceRecordsServants'];
      result$data['autoAttendanceRecordsServants'] =
          (l$autoAttendanceRecordsServants as bool?);
    }
    return Input_UpdateMeetingInput._(result$data);
  }

  Map<String, dynamic> _$data;

  String? get name => (_$data['name'] as String?);

  Enum_MeetingAudience? get audience =>
      (_$data['audience'] as Enum_MeetingAudience?);

  bool? get isArchived => (_$data['isArchived'] as bool?);

  int? get color => (_$data['color'] as int?);

  bool? get showKodasCheckbox => (_$data['showKodasCheckbox'] as bool?);

  int? get autoAttendanceWeekday => (_$data['autoAttendanceWeekday'] as int?);

  DateTime? get autoAttendanceStartTime =>
      (_$data['autoAttendanceStartTime'] as DateTime?);

  DateTime? get autoAttendanceEndTime =>
      (_$data['autoAttendanceEndTime'] as DateTime?);

  DateTime? get autoCommunionStartTime =>
      (_$data['autoCommunionStartTime'] as DateTime?);

  DateTime? get autoCommunionEndTime =>
      (_$data['autoCommunionEndTime'] as DateTime?);

  bool? get autoAttendanceRecordsServants =>
      (_$data['autoAttendanceRecordsServants'] as bool?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name;
    }
    if (_$data.containsKey('audience')) {
      final l$audience = audience;
      result$data['audience'] = l$audience == null
          ? null
          : toJson_Enum_MeetingAudience(l$audience);
    }
    if (_$data.containsKey('isArchived')) {
      final l$isArchived = isArchived;
      result$data['isArchived'] = l$isArchived;
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color;
    }
    if (_$data.containsKey('showKodasCheckbox')) {
      final l$showKodasCheckbox = showKodasCheckbox;
      result$data['showKodasCheckbox'] = l$showKodasCheckbox;
    }
    if (_$data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = autoAttendanceWeekday;
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday;
    }
    if (_$data.containsKey('autoAttendanceStartTime')) {
      final l$autoAttendanceStartTime = autoAttendanceStartTime;
      result$data['autoAttendanceStartTime'] = l$autoAttendanceStartTime == null
          ? null
          : timeToString(l$autoAttendanceStartTime);
    }
    if (_$data.containsKey('autoAttendanceEndTime')) {
      final l$autoAttendanceEndTime = autoAttendanceEndTime;
      result$data['autoAttendanceEndTime'] = l$autoAttendanceEndTime == null
          ? null
          : timeToString(l$autoAttendanceEndTime);
    }
    if (_$data.containsKey('autoCommunionStartTime')) {
      final l$autoCommunionStartTime = autoCommunionStartTime;
      result$data['autoCommunionStartTime'] = l$autoCommunionStartTime == null
          ? null
          : timeToString(l$autoCommunionStartTime);
    }
    if (_$data.containsKey('autoCommunionEndTime')) {
      final l$autoCommunionEndTime = autoCommunionEndTime;
      result$data['autoCommunionEndTime'] = l$autoCommunionEndTime == null
          ? null
          : timeToString(l$autoCommunionEndTime);
    }
    if (_$data.containsKey('autoAttendanceRecordsServants')) {
      final l$autoAttendanceRecordsServants = autoAttendanceRecordsServants;
      result$data['autoAttendanceRecordsServants'] =
          l$autoAttendanceRecordsServants;
    }
    return result$data;
  }

  CopyWith_Input_UpdateMeetingInput<Input_UpdateMeetingInput> get copyWith =>
      CopyWith_Input_UpdateMeetingInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UpdateMeetingInput ||
        runtimeType != other.runtimeType) {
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
    final l$audience = audience;
    final lOther$audience = other.audience;
    if (_$data.containsKey('audience') !=
        other._$data.containsKey('audience')) {
      return false;
    }
    if (l$audience != lOther$audience) {
      return false;
    }
    final l$isArchived = isArchived;
    final lOther$isArchived = other.isArchived;
    if (_$data.containsKey('isArchived') !=
        other._$data.containsKey('isArchived')) {
      return false;
    }
    if (l$isArchived != lOther$isArchived) {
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
    final l$showKodasCheckbox = showKodasCheckbox;
    final lOther$showKodasCheckbox = other.showKodasCheckbox;
    if (_$data.containsKey('showKodasCheckbox') !=
        other._$data.containsKey('showKodasCheckbox')) {
      return false;
    }
    if (l$showKodasCheckbox != lOther$showKodasCheckbox) {
      return false;
    }
    final l$autoAttendanceWeekday = autoAttendanceWeekday;
    final lOther$autoAttendanceWeekday = other.autoAttendanceWeekday;
    if (_$data.containsKey('autoAttendanceWeekday') !=
        other._$data.containsKey('autoAttendanceWeekday')) {
      return false;
    }
    if (l$autoAttendanceWeekday != lOther$autoAttendanceWeekday) {
      return false;
    }
    final l$autoAttendanceStartTime = autoAttendanceStartTime;
    final lOther$autoAttendanceStartTime = other.autoAttendanceStartTime;
    if (_$data.containsKey('autoAttendanceStartTime') !=
        other._$data.containsKey('autoAttendanceStartTime')) {
      return false;
    }
    if (l$autoAttendanceStartTime != lOther$autoAttendanceStartTime) {
      return false;
    }
    final l$autoAttendanceEndTime = autoAttendanceEndTime;
    final lOther$autoAttendanceEndTime = other.autoAttendanceEndTime;
    if (_$data.containsKey('autoAttendanceEndTime') !=
        other._$data.containsKey('autoAttendanceEndTime')) {
      return false;
    }
    if (l$autoAttendanceEndTime != lOther$autoAttendanceEndTime) {
      return false;
    }
    final l$autoCommunionStartTime = autoCommunionStartTime;
    final lOther$autoCommunionStartTime = other.autoCommunionStartTime;
    if (_$data.containsKey('autoCommunionStartTime') !=
        other._$data.containsKey('autoCommunionStartTime')) {
      return false;
    }
    if (l$autoCommunionStartTime != lOther$autoCommunionStartTime) {
      return false;
    }
    final l$autoCommunionEndTime = autoCommunionEndTime;
    final lOther$autoCommunionEndTime = other.autoCommunionEndTime;
    if (_$data.containsKey('autoCommunionEndTime') !=
        other._$data.containsKey('autoCommunionEndTime')) {
      return false;
    }
    if (l$autoCommunionEndTime != lOther$autoCommunionEndTime) {
      return false;
    }
    final l$autoAttendanceRecordsServants = autoAttendanceRecordsServants;
    final lOther$autoAttendanceRecordsServants =
        other.autoAttendanceRecordsServants;
    if (_$data.containsKey('autoAttendanceRecordsServants') !=
        other._$data.containsKey('autoAttendanceRecordsServants')) {
      return false;
    }
    if (l$autoAttendanceRecordsServants !=
        lOther$autoAttendanceRecordsServants) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$name = name;
    final l$audience = audience;
    final l$isArchived = isArchived;
    final l$color = color;
    final l$showKodasCheckbox = showKodasCheckbox;
    final l$autoAttendanceWeekday = autoAttendanceWeekday;
    final l$autoAttendanceStartTime = autoAttendanceStartTime;
    final l$autoAttendanceEndTime = autoAttendanceEndTime;
    final l$autoCommunionStartTime = autoCommunionStartTime;
    final l$autoCommunionEndTime = autoCommunionEndTime;
    final l$autoAttendanceRecordsServants = autoAttendanceRecordsServants;
    return Object.hashAll([
      _$data.containsKey('name') ? l$name : const {},
      _$data.containsKey('audience') ? l$audience : const {},
      _$data.containsKey('isArchived') ? l$isArchived : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('showKodasCheckbox') ? l$showKodasCheckbox : const {},
      _$data.containsKey('autoAttendanceWeekday')
          ? l$autoAttendanceWeekday
          : const {},
      _$data.containsKey('autoAttendanceStartTime')
          ? l$autoAttendanceStartTime
          : const {},
      _$data.containsKey('autoAttendanceEndTime')
          ? l$autoAttendanceEndTime
          : const {},
      _$data.containsKey('autoCommunionStartTime')
          ? l$autoCommunionStartTime
          : const {},
      _$data.containsKey('autoCommunionEndTime')
          ? l$autoCommunionEndTime
          : const {},
      _$data.containsKey('autoAttendanceRecordsServants')
          ? l$autoAttendanceRecordsServants
          : const {},
    ]);
  }
}

abstract class CopyWith_Input_UpdateMeetingInput<TRes> {
  factory CopyWith_Input_UpdateMeetingInput(
    Input_UpdateMeetingInput instance,
    TRes Function(Input_UpdateMeetingInput) then,
  ) = _CopyWithImpl_Input_UpdateMeetingInput;

  factory CopyWith_Input_UpdateMeetingInput.stub(TRes res) =
      _CopyWithStubImpl_Input_UpdateMeetingInput;

  TRes call({
    String? name,
    Enum_MeetingAudience? audience,
    bool? isArchived,
    int? color,
    bool? showKodasCheckbox,
    int? autoAttendanceWeekday,
    DateTime? autoAttendanceStartTime,
    DateTime? autoAttendanceEndTime,
    DateTime? autoCommunionStartTime,
    DateTime? autoCommunionEndTime,
    bool? autoAttendanceRecordsServants,
  });
}

class _CopyWithImpl_Input_UpdateMeetingInput<TRes>
    implements CopyWith_Input_UpdateMeetingInput<TRes> {
  _CopyWithImpl_Input_UpdateMeetingInput(this._instance, this._then);

  final Input_UpdateMeetingInput _instance;

  final TRes Function(Input_UpdateMeetingInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? name = _undefined,
    Object? audience = _undefined,
    Object? isArchived = _undefined,
    Object? color = _undefined,
    Object? showKodasCheckbox = _undefined,
    Object? autoAttendanceWeekday = _undefined,
    Object? autoAttendanceStartTime = _undefined,
    Object? autoAttendanceEndTime = _undefined,
    Object? autoCommunionStartTime = _undefined,
    Object? autoCommunionEndTime = _undefined,
    Object? autoAttendanceRecordsServants = _undefined,
  }) => _then(
    Input_UpdateMeetingInput._({
      ..._instance._$data,
      if (name != _undefined) 'name': (name as String?),
      if (audience != _undefined)
        'audience': (audience as Enum_MeetingAudience?),
      if (isArchived != _undefined) 'isArchived': (isArchived as bool?),
      if (color != _undefined) 'color': (color as int?),
      if (showKodasCheckbox != _undefined)
        'showKodasCheckbox': (showKodasCheckbox as bool?),
      if (autoAttendanceWeekday != _undefined)
        'autoAttendanceWeekday': (autoAttendanceWeekday as int?),
      if (autoAttendanceStartTime != _undefined)
        'autoAttendanceStartTime': (autoAttendanceStartTime as DateTime?),
      if (autoAttendanceEndTime != _undefined)
        'autoAttendanceEndTime': (autoAttendanceEndTime as DateTime?),
      if (autoCommunionStartTime != _undefined)
        'autoCommunionStartTime': (autoCommunionStartTime as DateTime?),
      if (autoCommunionEndTime != _undefined)
        'autoCommunionEndTime': (autoCommunionEndTime as DateTime?),
      if (autoAttendanceRecordsServants != _undefined)
        'autoAttendanceRecordsServants':
            (autoAttendanceRecordsServants as bool?),
    }),
  );
}

class _CopyWithStubImpl_Input_UpdateMeetingInput<TRes>
    implements CopyWith_Input_UpdateMeetingInput<TRes> {
  _CopyWithStubImpl_Input_UpdateMeetingInput(this._res);

  TRes _res;

  call({
    String? name,
    Enum_MeetingAudience? audience,
    bool? isArchived,
    int? color,
    bool? showKodasCheckbox,
    int? autoAttendanceWeekday,
    DateTime? autoAttendanceStartTime,
    DateTime? autoAttendanceEndTime,
    DateTime? autoCommunionStartTime,
    DateTime? autoCommunionEndTime,
    bool? autoAttendanceRecordsServants,
  }) => _res;
}

class Input_CreateMeetingInput {
  factory Input_CreateMeetingInput({
    required String name,
    String? serviceId,
    int? serviceStudyYear,
    bool? serviceGender,
    String? groupId,
    Enum_MeetingAudience? audience,
    bool? isArchived,
    int? color,
    bool? showKodasCheckbox,
    int? autoAttendanceWeekday,
    DateTime? autoAttendanceStartTime,
    DateTime? autoAttendanceEndTime,
    DateTime? autoCommunionStartTime,
    DateTime? autoCommunionEndTime,
    bool? autoAttendanceRecordsServants,
  }) => Input_CreateMeetingInput._({
    r'name': name,
    if (serviceId != null) r'serviceId': serviceId,
    if (serviceStudyYear != null) r'serviceStudyYear': serviceStudyYear,
    if (serviceGender != null) r'serviceGender': serviceGender,
    if (groupId != null) r'groupId': groupId,
    if (audience != null) r'audience': audience,
    if (isArchived != null) r'isArchived': isArchived,
    if (color != null) r'color': color,
    if (showKodasCheckbox != null) r'showKodasCheckbox': showKodasCheckbox,
    if (autoAttendanceWeekday != null)
      r'autoAttendanceWeekday': autoAttendanceWeekday,
    if (autoAttendanceStartTime != null)
      r'autoAttendanceStartTime': autoAttendanceStartTime,
    if (autoAttendanceEndTime != null)
      r'autoAttendanceEndTime': autoAttendanceEndTime,
    if (autoCommunionStartTime != null)
      r'autoCommunionStartTime': autoCommunionStartTime,
    if (autoCommunionEndTime != null)
      r'autoCommunionEndTime': autoCommunionEndTime,
    if (autoAttendanceRecordsServants != null)
      r'autoAttendanceRecordsServants': autoAttendanceRecordsServants,
  });

  Input_CreateMeetingInput._(this._$data);

  factory Input_CreateMeetingInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$name = data['name'];
    result$data['name'] = (l$name as String);
    if (data.containsKey('serviceId')) {
      final l$serviceId = data['serviceId'];
      result$data['serviceId'] = (l$serviceId as String?);
    }
    if (data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = data['serviceStudyYear'];
      result$data['serviceStudyYear'] = (l$serviceStudyYear as int?);
    }
    if (data.containsKey('serviceGender')) {
      final l$serviceGender = data['serviceGender'];
      result$data['serviceGender'] = (l$serviceGender as bool?);
    }
    if (data.containsKey('groupId')) {
      final l$groupId = data['groupId'];
      result$data['groupId'] = (l$groupId as String?);
    }
    if (data.containsKey('audience')) {
      final l$audience = data['audience'];
      result$data['audience'] = l$audience == null
          ? null
          : fromJson_Enum_MeetingAudience((l$audience as String));
    }
    if (data.containsKey('isArchived')) {
      final l$isArchived = data['isArchived'];
      result$data['isArchived'] = (l$isArchived as bool?);
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = (l$color as int?);
    }
    if (data.containsKey('showKodasCheckbox')) {
      final l$showKodasCheckbox = data['showKodasCheckbox'];
      result$data['showKodasCheckbox'] = (l$showKodasCheckbox as bool?);
    }
    if (data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = data['autoAttendanceWeekday'];
      result$data['autoAttendanceWeekday'] = (l$autoAttendanceWeekday as int?);
    }
    if (data.containsKey('autoAttendanceStartTime')) {
      final l$autoAttendanceStartTime = data['autoAttendanceStartTime'];
      result$data['autoAttendanceStartTime'] = l$autoAttendanceStartTime == null
          ? null
          : timeFromString(l$autoAttendanceStartTime);
    }
    if (data.containsKey('autoAttendanceEndTime')) {
      final l$autoAttendanceEndTime = data['autoAttendanceEndTime'];
      result$data['autoAttendanceEndTime'] = l$autoAttendanceEndTime == null
          ? null
          : timeFromString(l$autoAttendanceEndTime);
    }
    if (data.containsKey('autoCommunionStartTime')) {
      final l$autoCommunionStartTime = data['autoCommunionStartTime'];
      result$data['autoCommunionStartTime'] = l$autoCommunionStartTime == null
          ? null
          : timeFromString(l$autoCommunionStartTime);
    }
    if (data.containsKey('autoCommunionEndTime')) {
      final l$autoCommunionEndTime = data['autoCommunionEndTime'];
      result$data['autoCommunionEndTime'] = l$autoCommunionEndTime == null
          ? null
          : timeFromString(l$autoCommunionEndTime);
    }
    if (data.containsKey('autoAttendanceRecordsServants')) {
      final l$autoAttendanceRecordsServants =
          data['autoAttendanceRecordsServants'];
      result$data['autoAttendanceRecordsServants'] =
          (l$autoAttendanceRecordsServants as bool?);
    }
    return Input_CreateMeetingInput._(result$data);
  }

  Map<String, dynamic> _$data;

  String get name => (_$data['name'] as String);

  String? get serviceId => (_$data['serviceId'] as String?);

  int? get serviceStudyYear => (_$data['serviceStudyYear'] as int?);

  bool? get serviceGender => (_$data['serviceGender'] as bool?);

  String? get groupId => (_$data['groupId'] as String?);

  Enum_MeetingAudience? get audience =>
      (_$data['audience'] as Enum_MeetingAudience?);

  bool? get isArchived => (_$data['isArchived'] as bool?);

  int? get color => (_$data['color'] as int?);

  bool? get showKodasCheckbox => (_$data['showKodasCheckbox'] as bool?);

  int? get autoAttendanceWeekday => (_$data['autoAttendanceWeekday'] as int?);

  DateTime? get autoAttendanceStartTime =>
      (_$data['autoAttendanceStartTime'] as DateTime?);

  DateTime? get autoAttendanceEndTime =>
      (_$data['autoAttendanceEndTime'] as DateTime?);

  DateTime? get autoCommunionStartTime =>
      (_$data['autoCommunionStartTime'] as DateTime?);

  DateTime? get autoCommunionEndTime =>
      (_$data['autoCommunionEndTime'] as DateTime?);

  bool? get autoAttendanceRecordsServants =>
      (_$data['autoAttendanceRecordsServants'] as bool?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$name = name;
    result$data['name'] = l$name;
    if (_$data.containsKey('serviceId')) {
      final l$serviceId = serviceId;
      result$data['serviceId'] = l$serviceId;
    }
    if (_$data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = serviceStudyYear;
      result$data['serviceStudyYear'] = l$serviceStudyYear;
    }
    if (_$data.containsKey('serviceGender')) {
      final l$serviceGender = serviceGender;
      result$data['serviceGender'] = l$serviceGender;
    }
    if (_$data.containsKey('groupId')) {
      final l$groupId = groupId;
      result$data['groupId'] = l$groupId;
    }
    if (_$data.containsKey('audience')) {
      final l$audience = audience;
      result$data['audience'] = l$audience == null
          ? null
          : toJson_Enum_MeetingAudience(l$audience);
    }
    if (_$data.containsKey('isArchived')) {
      final l$isArchived = isArchived;
      result$data['isArchived'] = l$isArchived;
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color;
    }
    if (_$data.containsKey('showKodasCheckbox')) {
      final l$showKodasCheckbox = showKodasCheckbox;
      result$data['showKodasCheckbox'] = l$showKodasCheckbox;
    }
    if (_$data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = autoAttendanceWeekday;
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday;
    }
    if (_$data.containsKey('autoAttendanceStartTime')) {
      final l$autoAttendanceStartTime = autoAttendanceStartTime;
      result$data['autoAttendanceStartTime'] = l$autoAttendanceStartTime == null
          ? null
          : timeToString(l$autoAttendanceStartTime);
    }
    if (_$data.containsKey('autoAttendanceEndTime')) {
      final l$autoAttendanceEndTime = autoAttendanceEndTime;
      result$data['autoAttendanceEndTime'] = l$autoAttendanceEndTime == null
          ? null
          : timeToString(l$autoAttendanceEndTime);
    }
    if (_$data.containsKey('autoCommunionStartTime')) {
      final l$autoCommunionStartTime = autoCommunionStartTime;
      result$data['autoCommunionStartTime'] = l$autoCommunionStartTime == null
          ? null
          : timeToString(l$autoCommunionStartTime);
    }
    if (_$data.containsKey('autoCommunionEndTime')) {
      final l$autoCommunionEndTime = autoCommunionEndTime;
      result$data['autoCommunionEndTime'] = l$autoCommunionEndTime == null
          ? null
          : timeToString(l$autoCommunionEndTime);
    }
    if (_$data.containsKey('autoAttendanceRecordsServants')) {
      final l$autoAttendanceRecordsServants = autoAttendanceRecordsServants;
      result$data['autoAttendanceRecordsServants'] =
          l$autoAttendanceRecordsServants;
    }
    return result$data;
  }

  CopyWith_Input_CreateMeetingInput<Input_CreateMeetingInput> get copyWith =>
      CopyWith_Input_CreateMeetingInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_CreateMeetingInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    final l$serviceId = serviceId;
    final lOther$serviceId = other.serviceId;
    if (_$data.containsKey('serviceId') !=
        other._$data.containsKey('serviceId')) {
      return false;
    }
    if (l$serviceId != lOther$serviceId) {
      return false;
    }
    final l$serviceStudyYear = serviceStudyYear;
    final lOther$serviceStudyYear = other.serviceStudyYear;
    if (_$data.containsKey('serviceStudyYear') !=
        other._$data.containsKey('serviceStudyYear')) {
      return false;
    }
    if (l$serviceStudyYear != lOther$serviceStudyYear) {
      return false;
    }
    final l$serviceGender = serviceGender;
    final lOther$serviceGender = other.serviceGender;
    if (_$data.containsKey('serviceGender') !=
        other._$data.containsKey('serviceGender')) {
      return false;
    }
    if (l$serviceGender != lOther$serviceGender) {
      return false;
    }
    final l$groupId = groupId;
    final lOther$groupId = other.groupId;
    if (_$data.containsKey('groupId') != other._$data.containsKey('groupId')) {
      return false;
    }
    if (l$groupId != lOther$groupId) {
      return false;
    }
    final l$audience = audience;
    final lOther$audience = other.audience;
    if (_$data.containsKey('audience') !=
        other._$data.containsKey('audience')) {
      return false;
    }
    if (l$audience != lOther$audience) {
      return false;
    }
    final l$isArchived = isArchived;
    final lOther$isArchived = other.isArchived;
    if (_$data.containsKey('isArchived') !=
        other._$data.containsKey('isArchived')) {
      return false;
    }
    if (l$isArchived != lOther$isArchived) {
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
    final l$showKodasCheckbox = showKodasCheckbox;
    final lOther$showKodasCheckbox = other.showKodasCheckbox;
    if (_$data.containsKey('showKodasCheckbox') !=
        other._$data.containsKey('showKodasCheckbox')) {
      return false;
    }
    if (l$showKodasCheckbox != lOther$showKodasCheckbox) {
      return false;
    }
    final l$autoAttendanceWeekday = autoAttendanceWeekday;
    final lOther$autoAttendanceWeekday = other.autoAttendanceWeekday;
    if (_$data.containsKey('autoAttendanceWeekday') !=
        other._$data.containsKey('autoAttendanceWeekday')) {
      return false;
    }
    if (l$autoAttendanceWeekday != lOther$autoAttendanceWeekday) {
      return false;
    }
    final l$autoAttendanceStartTime = autoAttendanceStartTime;
    final lOther$autoAttendanceStartTime = other.autoAttendanceStartTime;
    if (_$data.containsKey('autoAttendanceStartTime') !=
        other._$data.containsKey('autoAttendanceStartTime')) {
      return false;
    }
    if (l$autoAttendanceStartTime != lOther$autoAttendanceStartTime) {
      return false;
    }
    final l$autoAttendanceEndTime = autoAttendanceEndTime;
    final lOther$autoAttendanceEndTime = other.autoAttendanceEndTime;
    if (_$data.containsKey('autoAttendanceEndTime') !=
        other._$data.containsKey('autoAttendanceEndTime')) {
      return false;
    }
    if (l$autoAttendanceEndTime != lOther$autoAttendanceEndTime) {
      return false;
    }
    final l$autoCommunionStartTime = autoCommunionStartTime;
    final lOther$autoCommunionStartTime = other.autoCommunionStartTime;
    if (_$data.containsKey('autoCommunionStartTime') !=
        other._$data.containsKey('autoCommunionStartTime')) {
      return false;
    }
    if (l$autoCommunionStartTime != lOther$autoCommunionStartTime) {
      return false;
    }
    final l$autoCommunionEndTime = autoCommunionEndTime;
    final lOther$autoCommunionEndTime = other.autoCommunionEndTime;
    if (_$data.containsKey('autoCommunionEndTime') !=
        other._$data.containsKey('autoCommunionEndTime')) {
      return false;
    }
    if (l$autoCommunionEndTime != lOther$autoCommunionEndTime) {
      return false;
    }
    final l$autoAttendanceRecordsServants = autoAttendanceRecordsServants;
    final lOther$autoAttendanceRecordsServants =
        other.autoAttendanceRecordsServants;
    if (_$data.containsKey('autoAttendanceRecordsServants') !=
        other._$data.containsKey('autoAttendanceRecordsServants')) {
      return false;
    }
    if (l$autoAttendanceRecordsServants !=
        lOther$autoAttendanceRecordsServants) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$name = name;
    final l$serviceId = serviceId;
    final l$serviceStudyYear = serviceStudyYear;
    final l$serviceGender = serviceGender;
    final l$groupId = groupId;
    final l$audience = audience;
    final l$isArchived = isArchived;
    final l$color = color;
    final l$showKodasCheckbox = showKodasCheckbox;
    final l$autoAttendanceWeekday = autoAttendanceWeekday;
    final l$autoAttendanceStartTime = autoAttendanceStartTime;
    final l$autoAttendanceEndTime = autoAttendanceEndTime;
    final l$autoCommunionStartTime = autoCommunionStartTime;
    final l$autoCommunionEndTime = autoCommunionEndTime;
    final l$autoAttendanceRecordsServants = autoAttendanceRecordsServants;
    return Object.hashAll([
      l$name,
      _$data.containsKey('serviceId') ? l$serviceId : const {},
      _$data.containsKey('serviceStudyYear') ? l$serviceStudyYear : const {},
      _$data.containsKey('serviceGender') ? l$serviceGender : const {},
      _$data.containsKey('groupId') ? l$groupId : const {},
      _$data.containsKey('audience') ? l$audience : const {},
      _$data.containsKey('isArchived') ? l$isArchived : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('showKodasCheckbox') ? l$showKodasCheckbox : const {},
      _$data.containsKey('autoAttendanceWeekday')
          ? l$autoAttendanceWeekday
          : const {},
      _$data.containsKey('autoAttendanceStartTime')
          ? l$autoAttendanceStartTime
          : const {},
      _$data.containsKey('autoAttendanceEndTime')
          ? l$autoAttendanceEndTime
          : const {},
      _$data.containsKey('autoCommunionStartTime')
          ? l$autoCommunionStartTime
          : const {},
      _$data.containsKey('autoCommunionEndTime')
          ? l$autoCommunionEndTime
          : const {},
      _$data.containsKey('autoAttendanceRecordsServants')
          ? l$autoAttendanceRecordsServants
          : const {},
    ]);
  }
}

abstract class CopyWith_Input_CreateMeetingInput<TRes> {
  factory CopyWith_Input_CreateMeetingInput(
    Input_CreateMeetingInput instance,
    TRes Function(Input_CreateMeetingInput) then,
  ) = _CopyWithImpl_Input_CreateMeetingInput;

  factory CopyWith_Input_CreateMeetingInput.stub(TRes res) =
      _CopyWithStubImpl_Input_CreateMeetingInput;

  TRes call({
    String? name,
    String? serviceId,
    int? serviceStudyYear,
    bool? serviceGender,
    String? groupId,
    Enum_MeetingAudience? audience,
    bool? isArchived,
    int? color,
    bool? showKodasCheckbox,
    int? autoAttendanceWeekday,
    DateTime? autoAttendanceStartTime,
    DateTime? autoAttendanceEndTime,
    DateTime? autoCommunionStartTime,
    DateTime? autoCommunionEndTime,
    bool? autoAttendanceRecordsServants,
  });
}

class _CopyWithImpl_Input_CreateMeetingInput<TRes>
    implements CopyWith_Input_CreateMeetingInput<TRes> {
  _CopyWithImpl_Input_CreateMeetingInput(this._instance, this._then);

  final Input_CreateMeetingInput _instance;

  final TRes Function(Input_CreateMeetingInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? name = _undefined,
    Object? serviceId = _undefined,
    Object? serviceStudyYear = _undefined,
    Object? serviceGender = _undefined,
    Object? groupId = _undefined,
    Object? audience = _undefined,
    Object? isArchived = _undefined,
    Object? color = _undefined,
    Object? showKodasCheckbox = _undefined,
    Object? autoAttendanceWeekday = _undefined,
    Object? autoAttendanceStartTime = _undefined,
    Object? autoAttendanceEndTime = _undefined,
    Object? autoCommunionStartTime = _undefined,
    Object? autoCommunionEndTime = _undefined,
    Object? autoAttendanceRecordsServants = _undefined,
  }) => _then(
    Input_CreateMeetingInput._({
      ..._instance._$data,
      if (name != _undefined && name != null) 'name': (name as String),
      if (serviceId != _undefined) 'serviceId': (serviceId as String?),
      if (serviceStudyYear != _undefined)
        'serviceStudyYear': (serviceStudyYear as int?),
      if (serviceGender != _undefined)
        'serviceGender': (serviceGender as bool?),
      if (groupId != _undefined) 'groupId': (groupId as String?),
      if (audience != _undefined)
        'audience': (audience as Enum_MeetingAudience?),
      if (isArchived != _undefined) 'isArchived': (isArchived as bool?),
      if (color != _undefined) 'color': (color as int?),
      if (showKodasCheckbox != _undefined)
        'showKodasCheckbox': (showKodasCheckbox as bool?),
      if (autoAttendanceWeekday != _undefined)
        'autoAttendanceWeekday': (autoAttendanceWeekday as int?),
      if (autoAttendanceStartTime != _undefined)
        'autoAttendanceStartTime': (autoAttendanceStartTime as DateTime?),
      if (autoAttendanceEndTime != _undefined)
        'autoAttendanceEndTime': (autoAttendanceEndTime as DateTime?),
      if (autoCommunionStartTime != _undefined)
        'autoCommunionStartTime': (autoCommunionStartTime as DateTime?),
      if (autoCommunionEndTime != _undefined)
        'autoCommunionEndTime': (autoCommunionEndTime as DateTime?),
      if (autoAttendanceRecordsServants != _undefined)
        'autoAttendanceRecordsServants':
            (autoAttendanceRecordsServants as bool?),
    }),
  );
}

class _CopyWithStubImpl_Input_CreateMeetingInput<TRes>
    implements CopyWith_Input_CreateMeetingInput<TRes> {
  _CopyWithStubImpl_Input_CreateMeetingInput(this._res);

  TRes _res;

  call({
    String? name,
    String? serviceId,
    int? serviceStudyYear,
    bool? serviceGender,
    String? groupId,
    Enum_MeetingAudience? audience,
    bool? isArchived,
    int? color,
    bool? showKodasCheckbox,
    int? autoAttendanceWeekday,
    DateTime? autoAttendanceStartTime,
    DateTime? autoAttendanceEndTime,
    DateTime? autoCommunionStartTime,
    DateTime? autoCommunionEndTime,
    bool? autoAttendanceRecordsServants,
  }) => _res;
}

class Input_MeetingFilterStudyYearOrder {
  factory Input_MeetingFilterStudyYearOrder({
    bool? isNil,
    int? eq,
    int? notEq,
    List<int?>? $in,
    int? lessThan,
    int? greaterThan,
    int? lessThanOrEqual,
    int? greaterThanOrEqual,
    int? isDistinctFrom,
    int? isNotDistinctFrom,
  }) => Input_MeetingFilterStudyYearOrder._({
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

  Input_MeetingFilterStudyYearOrder._(this._$data);

  factory Input_MeetingFilterStudyYearOrder.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('isNil')) {
      final l$isNil = data['isNil'];
      result$data['isNil'] = (l$isNil as bool?);
    }
    if (data.containsKey('eq')) {
      final l$eq = data['eq'];
      result$data['eq'] = (l$eq as int?);
    }
    if (data.containsKey('notEq')) {
      final l$notEq = data['notEq'];
      result$data['notEq'] = (l$notEq as int?);
    }
    if (data.containsKey('in')) {
      final l$$in = data['in'];
      result$data['in'] = (l$$in as List<dynamic>?)
          ?.map((e) => (e as int?))
          .toList();
    }
    if (data.containsKey('lessThan')) {
      final l$lessThan = data['lessThan'];
      result$data['lessThan'] = (l$lessThan as int?);
    }
    if (data.containsKey('greaterThan')) {
      final l$greaterThan = data['greaterThan'];
      result$data['greaterThan'] = (l$greaterThan as int?);
    }
    if (data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = data['lessThanOrEqual'];
      result$data['lessThanOrEqual'] = (l$lessThanOrEqual as int?);
    }
    if (data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = data['greaterThanOrEqual'];
      result$data['greaterThanOrEqual'] = (l$greaterThanOrEqual as int?);
    }
    if (data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = data['isDistinctFrom'];
      result$data['isDistinctFrom'] = (l$isDistinctFrom as int?);
    }
    if (data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = data['isNotDistinctFrom'];
      result$data['isNotDistinctFrom'] = (l$isNotDistinctFrom as int?);
    }
    return Input_MeetingFilterStudyYearOrder._(result$data);
  }

  Map<String, dynamic> _$data;

  bool? get isNil => (_$data['isNil'] as bool?);

  int? get eq => (_$data['eq'] as int?);

  int? get notEq => (_$data['notEq'] as int?);

  List<int?>? get $in => (_$data['in'] as List<int?>?);

  int? get lessThan => (_$data['lessThan'] as int?);

  int? get greaterThan => (_$data['greaterThan'] as int?);

  int? get lessThanOrEqual => (_$data['lessThanOrEqual'] as int?);

  int? get greaterThanOrEqual => (_$data['greaterThanOrEqual'] as int?);

  int? get isDistinctFrom => (_$data['isDistinctFrom'] as int?);

  int? get isNotDistinctFrom => (_$data['isNotDistinctFrom'] as int?);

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

  CopyWith_Input_MeetingFilterStudyYearOrder<Input_MeetingFilterStudyYearOrder>
  get copyWith => CopyWith_Input_MeetingFilterStudyYearOrder(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_MeetingFilterStudyYearOrder ||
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
