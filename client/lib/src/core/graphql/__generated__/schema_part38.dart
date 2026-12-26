// Part 38 of the schema
part of "schema.graphql.dart";

abstract class CopyWith_Input_HistoryMeetingsSetInput<TRes> {
  factory CopyWith_Input_HistoryMeetingsSetInput(
    Input_HistoryMeetingsSetInput instance,
    TRes Function(Input_HistoryMeetingsSetInput) then,
  ) = _CopyWithImpl_Input_HistoryMeetingsSetInput;

  factory CopyWith_Input_HistoryMeetingsSetInput.stub(TRes res) =
      _CopyWithStubImpl_Input_HistoryMeetingsSetInput;

  TRes call({
    String? audience,
    TimeOfDay? autoAttendanceEndTime,
    bool? autoAttendanceRecordsServants,
    TimeOfDay? autoAttendanceStartTime,
    int? autoAttendanceWeekday,
    TimeOfDay? autoCommunionEndTime,
    TimeOfDay? autoCommunionStartTime,
    int? color,
    bool? isArchived,
    String? name,
    bool? showKodasCheckbox,
  });
}

class _CopyWithImpl_Input_HistoryMeetingsSetInput<TRes>
    implements CopyWith_Input_HistoryMeetingsSetInput<TRes> {
  _CopyWithImpl_Input_HistoryMeetingsSetInput(this._instance, this._then);

  final Input_HistoryMeetingsSetInput _instance;

  final TRes Function(Input_HistoryMeetingsSetInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? audience = _undefined,
    Object? autoAttendanceEndTime = _undefined,
    Object? autoAttendanceRecordsServants = _undefined,
    Object? autoAttendanceStartTime = _undefined,
    Object? autoAttendanceWeekday = _undefined,
    Object? autoCommunionEndTime = _undefined,
    Object? autoCommunionStartTime = _undefined,
    Object? color = _undefined,
    Object? isArchived = _undefined,
    Object? name = _undefined,
    Object? showKodasCheckbox = _undefined,
  }) => _then(
    Input_HistoryMeetingsSetInput._({
      ..._instance._$data,
      if (audience != _undefined) 'audience': (audience as String?),
      if (autoAttendanceEndTime != _undefined)
        'autoAttendanceEndTime': (autoAttendanceEndTime as TimeOfDay?),
      if (autoAttendanceRecordsServants != _undefined)
        'autoAttendanceRecordsServants':
            (autoAttendanceRecordsServants as bool?),
      if (autoAttendanceStartTime != _undefined)
        'autoAttendanceStartTime': (autoAttendanceStartTime as TimeOfDay?),
      if (autoAttendanceWeekday != _undefined)
        'autoAttendanceWeekday': (autoAttendanceWeekday as int?),
      if (autoCommunionEndTime != _undefined)
        'autoCommunionEndTime': (autoCommunionEndTime as TimeOfDay?),
      if (autoCommunionStartTime != _undefined)
        'autoCommunionStartTime': (autoCommunionStartTime as TimeOfDay?),
      if (color != _undefined) 'color': (color as int?),
      if (isArchived != _undefined) 'isArchived': (isArchived as bool?),
      if (name != _undefined) 'name': (name as String?),
      if (showKodasCheckbox != _undefined)
        'showKodasCheckbox': (showKodasCheckbox as bool?),
    }),
  );
}

class _CopyWithStubImpl_Input_HistoryMeetingsSetInput<TRes>
    implements CopyWith_Input_HistoryMeetingsSetInput<TRes> {
  _CopyWithStubImpl_Input_HistoryMeetingsSetInput(this._res);

  TRes _res;

  call({
    String? audience,
    TimeOfDay? autoAttendanceEndTime,
    bool? autoAttendanceRecordsServants,
    TimeOfDay? autoAttendanceStartTime,
    int? autoAttendanceWeekday,
    TimeOfDay? autoCommunionEndTime,
    TimeOfDay? autoCommunionStartTime,
    int? color,
    bool? isArchived,
    String? name,
    bool? showKodasCheckbox,
  }) => _res;
}

class Input_HistoryMeetingsStddevOrderBy {
  factory Input_HistoryMeetingsStddevOrderBy({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => Input_HistoryMeetingsStddevOrderBy._({
    if (autoAttendanceWeekday != null)
      r'autoAttendanceWeekday': autoAttendanceWeekday,
    if (color != null) r'color': color,
    if (serviceStudyYear != null) r'serviceStudyYear': serviceStudyYear,
  });

  Input_HistoryMeetingsStddevOrderBy._(this._$data);

  factory Input_HistoryMeetingsStddevOrderBy.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = data['autoAttendanceWeekday'];
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : fromJson_Enum_OrderBy((l$autoAttendanceWeekday as String));
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = l$color == null
          ? null
          : fromJson_Enum_OrderBy((l$color as String));
    }
    if (data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = data['serviceStudyYear'];
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : fromJson_Enum_OrderBy((l$serviceStudyYear as String));
    }
    return Input_HistoryMeetingsStddevOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OrderBy? get autoAttendanceWeekday =>
      (_$data['autoAttendanceWeekday'] as Enum_OrderBy?);

  Enum_OrderBy? get color => (_$data['color'] as Enum_OrderBy?);

  Enum_OrderBy? get serviceStudyYear =>
      (_$data['serviceStudyYear'] as Enum_OrderBy?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = autoAttendanceWeekday;
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : toJson_Enum_OrderBy(l$autoAttendanceWeekday);
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color == null
          ? null
          : toJson_Enum_OrderBy(l$color);
    }
    if (_$data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = serviceStudyYear;
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : toJson_Enum_OrderBy(l$serviceStudyYear);
    }
    return result$data;
  }

  CopyWith_Input_HistoryMeetingsStddevOrderBy<
    Input_HistoryMeetingsStddevOrderBy
  >
  get copyWith => CopyWith_Input_HistoryMeetingsStddevOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_HistoryMeetingsStddevOrderBy ||
        runtimeType != other.runtimeType) {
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
    final l$color = color;
    final lOther$color = other.color;
    if (_$data.containsKey('color') != other._$data.containsKey('color')) {
      return false;
    }
    if (l$color != lOther$color) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$autoAttendanceWeekday = autoAttendanceWeekday;
    final l$color = color;
    final l$serviceStudyYear = serviceStudyYear;
    return Object.hashAll([
      _$data.containsKey('autoAttendanceWeekday')
          ? l$autoAttendanceWeekday
          : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('serviceStudyYear') ? l$serviceStudyYear : const {},
    ]);
  }
}

abstract class CopyWith_Input_HistoryMeetingsStddevOrderBy<TRes> {
  factory CopyWith_Input_HistoryMeetingsStddevOrderBy(
    Input_HistoryMeetingsStddevOrderBy instance,
    TRes Function(Input_HistoryMeetingsStddevOrderBy) then,
  ) = _CopyWithImpl_Input_HistoryMeetingsStddevOrderBy;

  factory CopyWith_Input_HistoryMeetingsStddevOrderBy.stub(TRes res) =
      _CopyWithStubImpl_Input_HistoryMeetingsStddevOrderBy;

  TRes call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  });
}

class _CopyWithImpl_Input_HistoryMeetingsStddevOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsStddevOrderBy<TRes> {
  _CopyWithImpl_Input_HistoryMeetingsStddevOrderBy(this._instance, this._then);

  final Input_HistoryMeetingsStddevOrderBy _instance;

  final TRes Function(Input_HistoryMeetingsStddevOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? autoAttendanceWeekday = _undefined,
    Object? color = _undefined,
    Object? serviceStudyYear = _undefined,
  }) => _then(
    Input_HistoryMeetingsStddevOrderBy._({
      ..._instance._$data,
      if (autoAttendanceWeekday != _undefined)
        'autoAttendanceWeekday': (autoAttendanceWeekday as Enum_OrderBy?),
      if (color != _undefined) 'color': (color as Enum_OrderBy?),
      if (serviceStudyYear != _undefined)
        'serviceStudyYear': (serviceStudyYear as Enum_OrderBy?),
    }),
  );
}

class _CopyWithStubImpl_Input_HistoryMeetingsStddevOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsStddevOrderBy<TRes> {
  _CopyWithStubImpl_Input_HistoryMeetingsStddevOrderBy(this._res);

  TRes _res;

  call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => _res;
}

class Input_HistoryMeetingsStddevPopOrderBy {
  factory Input_HistoryMeetingsStddevPopOrderBy({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => Input_HistoryMeetingsStddevPopOrderBy._({
    if (autoAttendanceWeekday != null)
      r'autoAttendanceWeekday': autoAttendanceWeekday,
    if (color != null) r'color': color,
    if (serviceStudyYear != null) r'serviceStudyYear': serviceStudyYear,
  });

  Input_HistoryMeetingsStddevPopOrderBy._(this._$data);

  factory Input_HistoryMeetingsStddevPopOrderBy.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = data['autoAttendanceWeekday'];
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : fromJson_Enum_OrderBy((l$autoAttendanceWeekday as String));
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = l$color == null
          ? null
          : fromJson_Enum_OrderBy((l$color as String));
    }
    if (data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = data['serviceStudyYear'];
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : fromJson_Enum_OrderBy((l$serviceStudyYear as String));
    }
    return Input_HistoryMeetingsStddevPopOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OrderBy? get autoAttendanceWeekday =>
      (_$data['autoAttendanceWeekday'] as Enum_OrderBy?);

  Enum_OrderBy? get color => (_$data['color'] as Enum_OrderBy?);

  Enum_OrderBy? get serviceStudyYear =>
      (_$data['serviceStudyYear'] as Enum_OrderBy?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = autoAttendanceWeekday;
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : toJson_Enum_OrderBy(l$autoAttendanceWeekday);
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color == null
          ? null
          : toJson_Enum_OrderBy(l$color);
    }
    if (_$data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = serviceStudyYear;
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : toJson_Enum_OrderBy(l$serviceStudyYear);
    }
    return result$data;
  }

  CopyWith_Input_HistoryMeetingsStddevPopOrderBy<
    Input_HistoryMeetingsStddevPopOrderBy
  >
  get copyWith =>
      CopyWith_Input_HistoryMeetingsStddevPopOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_HistoryMeetingsStddevPopOrderBy ||
        runtimeType != other.runtimeType) {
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
    final l$color = color;
    final lOther$color = other.color;
    if (_$data.containsKey('color') != other._$data.containsKey('color')) {
      return false;
    }
    if (l$color != lOther$color) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$autoAttendanceWeekday = autoAttendanceWeekday;
    final l$color = color;
    final l$serviceStudyYear = serviceStudyYear;
    return Object.hashAll([
      _$data.containsKey('autoAttendanceWeekday')
          ? l$autoAttendanceWeekday
          : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('serviceStudyYear') ? l$serviceStudyYear : const {},
    ]);
  }
}

abstract class CopyWith_Input_HistoryMeetingsStddevPopOrderBy<TRes> {
  factory CopyWith_Input_HistoryMeetingsStddevPopOrderBy(
    Input_HistoryMeetingsStddevPopOrderBy instance,
    TRes Function(Input_HistoryMeetingsStddevPopOrderBy) then,
  ) = _CopyWithImpl_Input_HistoryMeetingsStddevPopOrderBy;

  factory CopyWith_Input_HistoryMeetingsStddevPopOrderBy.stub(TRes res) =
      _CopyWithStubImpl_Input_HistoryMeetingsStddevPopOrderBy;

  TRes call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  });
}

class _CopyWithImpl_Input_HistoryMeetingsStddevPopOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsStddevPopOrderBy<TRes> {
  _CopyWithImpl_Input_HistoryMeetingsStddevPopOrderBy(
    this._instance,
    this._then,
  );

  final Input_HistoryMeetingsStddevPopOrderBy _instance;

  final TRes Function(Input_HistoryMeetingsStddevPopOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? autoAttendanceWeekday = _undefined,
    Object? color = _undefined,
    Object? serviceStudyYear = _undefined,
  }) => _then(
    Input_HistoryMeetingsStddevPopOrderBy._({
      ..._instance._$data,
      if (autoAttendanceWeekday != _undefined)
        'autoAttendanceWeekday': (autoAttendanceWeekday as Enum_OrderBy?),
      if (color != _undefined) 'color': (color as Enum_OrderBy?),
      if (serviceStudyYear != _undefined)
        'serviceStudyYear': (serviceStudyYear as Enum_OrderBy?),
    }),
  );
}

class _CopyWithStubImpl_Input_HistoryMeetingsStddevPopOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsStddevPopOrderBy<TRes> {
  _CopyWithStubImpl_Input_HistoryMeetingsStddevPopOrderBy(this._res);

  TRes _res;

  call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => _res;
}

class Input_HistoryMeetingsStddevSampOrderBy {
  factory Input_HistoryMeetingsStddevSampOrderBy({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => Input_HistoryMeetingsStddevSampOrderBy._({
    if (autoAttendanceWeekday != null)
      r'autoAttendanceWeekday': autoAttendanceWeekday,
    if (color != null) r'color': color,
    if (serviceStudyYear != null) r'serviceStudyYear': serviceStudyYear,
  });

  Input_HistoryMeetingsStddevSampOrderBy._(this._$data);

  factory Input_HistoryMeetingsStddevSampOrderBy.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = data['autoAttendanceWeekday'];
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : fromJson_Enum_OrderBy((l$autoAttendanceWeekday as String));
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = l$color == null
          ? null
          : fromJson_Enum_OrderBy((l$color as String));
    }
    if (data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = data['serviceStudyYear'];
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : fromJson_Enum_OrderBy((l$serviceStudyYear as String));
    }
    return Input_HistoryMeetingsStddevSampOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OrderBy? get autoAttendanceWeekday =>
      (_$data['autoAttendanceWeekday'] as Enum_OrderBy?);

  Enum_OrderBy? get color => (_$data['color'] as Enum_OrderBy?);

  Enum_OrderBy? get serviceStudyYear =>
      (_$data['serviceStudyYear'] as Enum_OrderBy?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = autoAttendanceWeekday;
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : toJson_Enum_OrderBy(l$autoAttendanceWeekday);
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color == null
          ? null
          : toJson_Enum_OrderBy(l$color);
    }
    if (_$data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = serviceStudyYear;
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : toJson_Enum_OrderBy(l$serviceStudyYear);
    }
    return result$data;
  }

  CopyWith_Input_HistoryMeetingsStddevSampOrderBy<
    Input_HistoryMeetingsStddevSampOrderBy
  >
  get copyWith =>
      CopyWith_Input_HistoryMeetingsStddevSampOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_HistoryMeetingsStddevSampOrderBy ||
        runtimeType != other.runtimeType) {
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
    final l$color = color;
    final lOther$color = other.color;
    if (_$data.containsKey('color') != other._$data.containsKey('color')) {
      return false;
    }
    if (l$color != lOther$color) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$autoAttendanceWeekday = autoAttendanceWeekday;
    final l$color = color;
    final l$serviceStudyYear = serviceStudyYear;
    return Object.hashAll([
      _$data.containsKey('autoAttendanceWeekday')
          ? l$autoAttendanceWeekday
          : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('serviceStudyYear') ? l$serviceStudyYear : const {},
    ]);
  }
}

abstract class CopyWith_Input_HistoryMeetingsStddevSampOrderBy<TRes> {
  factory CopyWith_Input_HistoryMeetingsStddevSampOrderBy(
    Input_HistoryMeetingsStddevSampOrderBy instance,
    TRes Function(Input_HistoryMeetingsStddevSampOrderBy) then,
  ) = _CopyWithImpl_Input_HistoryMeetingsStddevSampOrderBy;

  factory CopyWith_Input_HistoryMeetingsStddevSampOrderBy.stub(TRes res) =
      _CopyWithStubImpl_Input_HistoryMeetingsStddevSampOrderBy;

  TRes call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  });
}

class _CopyWithImpl_Input_HistoryMeetingsStddevSampOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsStddevSampOrderBy<TRes> {
  _CopyWithImpl_Input_HistoryMeetingsStddevSampOrderBy(
    this._instance,
    this._then,
  );

  final Input_HistoryMeetingsStddevSampOrderBy _instance;

  final TRes Function(Input_HistoryMeetingsStddevSampOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? autoAttendanceWeekday = _undefined,
    Object? color = _undefined,
    Object? serviceStudyYear = _undefined,
  }) => _then(
    Input_HistoryMeetingsStddevSampOrderBy._({
      ..._instance._$data,
      if (autoAttendanceWeekday != _undefined)
        'autoAttendanceWeekday': (autoAttendanceWeekday as Enum_OrderBy?),
      if (color != _undefined) 'color': (color as Enum_OrderBy?),
      if (serviceStudyYear != _undefined)
        'serviceStudyYear': (serviceStudyYear as Enum_OrderBy?),
    }),
  );
}

class _CopyWithStubImpl_Input_HistoryMeetingsStddevSampOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsStddevSampOrderBy<TRes> {
  _CopyWithStubImpl_Input_HistoryMeetingsStddevSampOrderBy(this._res);

  TRes _res;

  call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => _res;
}

class Input_HistoryMeetingsStreamCursorInput {
  factory Input_HistoryMeetingsStreamCursorInput({
    required Input_HistoryMeetingsStreamCursorValueInput initialValue,
    Enum_CursorOrdering? ordering,
  }) => Input_HistoryMeetingsStreamCursorInput._({
    r'initialValue': initialValue,
    if (ordering != null) r'ordering': ordering,
  });

  Input_HistoryMeetingsStreamCursorInput._(this._$data);

  factory Input_HistoryMeetingsStreamCursorInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$initialValue = data['initialValue'];
    result$data['initialValue'] =
        Input_HistoryMeetingsStreamCursorValueInput.fromJson(
          (l$initialValue as Map<String, dynamic>),
        );
    if (data.containsKey('ordering')) {
      final l$ordering = data['ordering'];
      result$data['ordering'] = l$ordering == null
          ? null
          : fromJson_Enum_CursorOrdering((l$ordering as String));
    }
    return Input_HistoryMeetingsStreamCursorInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_HistoryMeetingsStreamCursorValueInput get initialValue =>
      (_$data['initialValue'] as Input_HistoryMeetingsStreamCursorValueInput);

  Enum_CursorOrdering? get ordering =>
      (_$data['ordering'] as Enum_CursorOrdering?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$initialValue = initialValue;
    result$data['initialValue'] = l$initialValue.toJson();
    if (_$data.containsKey('ordering')) {
      final l$ordering = ordering;
      result$data['ordering'] = l$ordering == null
          ? null
          : toJson_Enum_CursorOrdering(l$ordering);
    }
    return result$data;
  }

  CopyWith_Input_HistoryMeetingsStreamCursorInput<
    Input_HistoryMeetingsStreamCursorInput
  >
  get copyWith =>
      CopyWith_Input_HistoryMeetingsStreamCursorInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_HistoryMeetingsStreamCursorInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$initialValue = initialValue;
    final lOther$initialValue = other.initialValue;
    if (l$initialValue != lOther$initialValue) {
      return false;
    }
    final l$ordering = ordering;
    final lOther$ordering = other.ordering;
    if (_$data.containsKey('ordering') !=
        other._$data.containsKey('ordering')) {
      return false;
    }
    if (l$ordering != lOther$ordering) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$initialValue = initialValue;
    final l$ordering = ordering;
    return Object.hashAll([
      l$initialValue,
      _$data.containsKey('ordering') ? l$ordering : const {},
    ]);
  }
}

abstract class CopyWith_Input_HistoryMeetingsStreamCursorInput<TRes> {
  factory CopyWith_Input_HistoryMeetingsStreamCursorInput(
    Input_HistoryMeetingsStreamCursorInput instance,
    TRes Function(Input_HistoryMeetingsStreamCursorInput) then,
  ) = _CopyWithImpl_Input_HistoryMeetingsStreamCursorInput;

  factory CopyWith_Input_HistoryMeetingsStreamCursorInput.stub(TRes res) =
      _CopyWithStubImpl_Input_HistoryMeetingsStreamCursorInput;

  TRes call({
    Input_HistoryMeetingsStreamCursorValueInput? initialValue,
    Enum_CursorOrdering? ordering,
  });
  CopyWith_Input_HistoryMeetingsStreamCursorValueInput<TRes> get initialValue;
}

class _CopyWithImpl_Input_HistoryMeetingsStreamCursorInput<TRes>
    implements CopyWith_Input_HistoryMeetingsStreamCursorInput<TRes> {
  _CopyWithImpl_Input_HistoryMeetingsStreamCursorInput(
    this._instance,
    this._then,
  );

  final Input_HistoryMeetingsStreamCursorInput _instance;

  final TRes Function(Input_HistoryMeetingsStreamCursorInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? initialValue = _undefined,
    Object? ordering = _undefined,
  }) => _then(
    Input_HistoryMeetingsStreamCursorInput._({
      ..._instance._$data,
      if (initialValue != _undefined && initialValue != null)
        'initialValue':
            (initialValue as Input_HistoryMeetingsStreamCursorValueInput),
      if (ordering != _undefined)
        'ordering': (ordering as Enum_CursorOrdering?),
    }),
  );

  CopyWith_Input_HistoryMeetingsStreamCursorValueInput<TRes> get initialValue {
    final local$initialValue = _instance.initialValue;
    return CopyWith_Input_HistoryMeetingsStreamCursorValueInput(
      local$initialValue,
      (e) => call(initialValue: e),
    );
  }
}

class _CopyWithStubImpl_Input_HistoryMeetingsStreamCursorInput<TRes>
    implements CopyWith_Input_HistoryMeetingsStreamCursorInput<TRes> {
  _CopyWithStubImpl_Input_HistoryMeetingsStreamCursorInput(this._res);

  TRes _res;

  call({
    Input_HistoryMeetingsStreamCursorValueInput? initialValue,
    Enum_CursorOrdering? ordering,
  }) => _res;

  CopyWith_Input_HistoryMeetingsStreamCursorValueInput<TRes> get initialValue =>
      CopyWith_Input_HistoryMeetingsStreamCursorValueInput.stub(_res);
}

class Input_HistoryMeetingsStreamCursorValueInput {
  factory Input_HistoryMeetingsStreamCursorValueInput({
    String? audience,
    TimeOfDay? autoAttendanceEndTime,
    bool? autoAttendanceRecordsServants,
    TimeOfDay? autoAttendanceStartTime,
    int? autoAttendanceWeekday,
    TimeOfDay? autoCommunionEndTime,
    TimeOfDay? autoCommunionStartTime,
    int? color,
    UuidValue? groupId,
    UuidValue? id,
    bool? isArchived,
    String? name,
    bool? serviceGender,
    UuidValue? serviceId,
    int? serviceStudyYear,
    bool? showKodasCheckbox,
  }) => Input_HistoryMeetingsStreamCursorValueInput._({
    if (audience != null) r'audience': audience,
    if (autoAttendanceEndTime != null)
      r'autoAttendanceEndTime': autoAttendanceEndTime,
    if (autoAttendanceRecordsServants != null)
      r'autoAttendanceRecordsServants': autoAttendanceRecordsServants,
    if (autoAttendanceStartTime != null)
      r'autoAttendanceStartTime': autoAttendanceStartTime,
    if (autoAttendanceWeekday != null)
      r'autoAttendanceWeekday': autoAttendanceWeekday,
    if (autoCommunionEndTime != null)
      r'autoCommunionEndTime': autoCommunionEndTime,
    if (autoCommunionStartTime != null)
      r'autoCommunionStartTime': autoCommunionStartTime,
    if (color != null) r'color': color,
    if (groupId != null) r'groupId': groupId,
    if (id != null) r'id': id,
    if (isArchived != null) r'isArchived': isArchived,
    if (name != null) r'name': name,
    if (serviceGender != null) r'serviceGender': serviceGender,
    if (serviceId != null) r'serviceId': serviceId,
    if (serviceStudyYear != null) r'serviceStudyYear': serviceStudyYear,
    if (showKodasCheckbox != null) r'showKodasCheckbox': showKodasCheckbox,
  });

  Input_HistoryMeetingsStreamCursorValueInput._(this._$data);

  factory Input_HistoryMeetingsStreamCursorValueInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('audience')) {
      final l$audience = data['audience'];
      result$data['audience'] = (l$audience as String?);
    }
    if (data.containsKey('autoAttendanceEndTime')) {
      final l$autoAttendanceEndTime = data['autoAttendanceEndTime'];
      result$data['autoAttendanceEndTime'] = l$autoAttendanceEndTime == null
          ? null
          : timeFromString(l$autoAttendanceEndTime);
    }
    if (data.containsKey('autoAttendanceRecordsServants')) {
      final l$autoAttendanceRecordsServants =
          data['autoAttendanceRecordsServants'];
      result$data['autoAttendanceRecordsServants'] =
          (l$autoAttendanceRecordsServants as bool?);
    }
    if (data.containsKey('autoAttendanceStartTime')) {
      final l$autoAttendanceStartTime = data['autoAttendanceStartTime'];
      result$data['autoAttendanceStartTime'] = l$autoAttendanceStartTime == null
          ? null
          : timeFromString(l$autoAttendanceStartTime);
    }
    if (data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = data['autoAttendanceWeekday'];
      result$data['autoAttendanceWeekday'] = (l$autoAttendanceWeekday as int?);
    }
    if (data.containsKey('autoCommunionEndTime')) {
      final l$autoCommunionEndTime = data['autoCommunionEndTime'];
      result$data['autoCommunionEndTime'] = l$autoCommunionEndTime == null
          ? null
          : timeFromString(l$autoCommunionEndTime);
    }
    if (data.containsKey('autoCommunionStartTime')) {
      final l$autoCommunionStartTime = data['autoCommunionStartTime'];
      result$data['autoCommunionStartTime'] = l$autoCommunionStartTime == null
          ? null
          : timeFromString(l$autoCommunionStartTime);
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = (l$color as int?);
    }
    if (data.containsKey('groupId')) {
      final l$groupId = data['groupId'];
      result$data['groupId'] = l$groupId == null
          ? null
          : stringToUuid(l$groupId);
    }
    if (data.containsKey('id')) {
      final l$id = data['id'];
      result$data['id'] = l$id == null ? null : stringToUuid(l$id);
    }
    if (data.containsKey('isArchived')) {
      final l$isArchived = data['isArchived'];
      result$data['isArchived'] = (l$isArchived as bool?);
    }
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = (l$name as String?);
    }
    if (data.containsKey('serviceGender')) {
      final l$serviceGender = data['serviceGender'];
      result$data['serviceGender'] = (l$serviceGender as bool?);
    }
    if (data.containsKey('serviceId')) {
      final l$serviceId = data['serviceId'];
      result$data['serviceId'] = l$serviceId == null
          ? null
          : stringToUuid(l$serviceId);
    }
    if (data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = data['serviceStudyYear'];
      result$data['serviceStudyYear'] = (l$serviceStudyYear as int?);
    }
    if (data.containsKey('showKodasCheckbox')) {
      final l$showKodasCheckbox = data['showKodasCheckbox'];
      result$data['showKodasCheckbox'] = (l$showKodasCheckbox as bool?);
    }
    return Input_HistoryMeetingsStreamCursorValueInput._(result$data);
  }

  Map<String, dynamic> _$data;

  String? get audience => (_$data['audience'] as String?);

  TimeOfDay? get autoAttendanceEndTime =>
      (_$data['autoAttendanceEndTime'] as TimeOfDay?);

  bool? get autoAttendanceRecordsServants =>
      (_$data['autoAttendanceRecordsServants'] as bool?);

  TimeOfDay? get autoAttendanceStartTime =>
      (_$data['autoAttendanceStartTime'] as TimeOfDay?);

  int? get autoAttendanceWeekday => (_$data['autoAttendanceWeekday'] as int?);

  TimeOfDay? get autoCommunionEndTime =>
      (_$data['autoCommunionEndTime'] as TimeOfDay?);

  TimeOfDay? get autoCommunionStartTime =>
      (_$data['autoCommunionStartTime'] as TimeOfDay?);

  int? get color => (_$data['color'] as int?);

  UuidValue? get groupId => (_$data['groupId'] as UuidValue?);

  UuidValue? get id => (_$data['id'] as UuidValue?);

  bool? get isArchived => (_$data['isArchived'] as bool?);

  String? get name => (_$data['name'] as String?);

  bool? get serviceGender => (_$data['serviceGender'] as bool?);

  UuidValue? get serviceId => (_$data['serviceId'] as UuidValue?);

  int? get serviceStudyYear => (_$data['serviceStudyYear'] as int?);

  bool? get showKodasCheckbox => (_$data['showKodasCheckbox'] as bool?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('audience')) {
      final l$audience = audience;
      result$data['audience'] = l$audience;
    }
    if (_$data.containsKey('autoAttendanceEndTime')) {
      final l$autoAttendanceEndTime = autoAttendanceEndTime;
      result$data['autoAttendanceEndTime'] = l$autoAttendanceEndTime == null
          ? null
          : timeToString(l$autoAttendanceEndTime);
    }
    if (_$data.containsKey('autoAttendanceRecordsServants')) {
      final l$autoAttendanceRecordsServants = autoAttendanceRecordsServants;
      result$data['autoAttendanceRecordsServants'] =
          l$autoAttendanceRecordsServants;
    }
    if (_$data.containsKey('autoAttendanceStartTime')) {
      final l$autoAttendanceStartTime = autoAttendanceStartTime;
      result$data['autoAttendanceStartTime'] = l$autoAttendanceStartTime == null
          ? null
          : timeToString(l$autoAttendanceStartTime);
    }
    if (_$data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = autoAttendanceWeekday;
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday;
    }
    if (_$data.containsKey('autoCommunionEndTime')) {
      final l$autoCommunionEndTime = autoCommunionEndTime;
      result$data['autoCommunionEndTime'] = l$autoCommunionEndTime == null
          ? null
          : timeToString(l$autoCommunionEndTime);
    }
    if (_$data.containsKey('autoCommunionStartTime')) {
      final l$autoCommunionStartTime = autoCommunionStartTime;
      result$data['autoCommunionStartTime'] = l$autoCommunionStartTime == null
          ? null
          : timeToString(l$autoCommunionStartTime);
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color;
    }
    if (_$data.containsKey('groupId')) {
      final l$groupId = groupId;
      result$data['groupId'] = l$groupId == null
          ? null
          : uuidToString(l$groupId);
    }
    if (_$data.containsKey('id')) {
      final l$id = id;
      result$data['id'] = l$id == null ? null : uuidToString(l$id);
    }
    if (_$data.containsKey('isArchived')) {
      final l$isArchived = isArchived;
      result$data['isArchived'] = l$isArchived;
    }
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name;
    }
    if (_$data.containsKey('serviceGender')) {
      final l$serviceGender = serviceGender;
      result$data['serviceGender'] = l$serviceGender;
    }
    if (_$data.containsKey('serviceId')) {
      final l$serviceId = serviceId;
      result$data['serviceId'] = l$serviceId == null
          ? null
          : uuidToString(l$serviceId);
    }
    if (_$data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = serviceStudyYear;
      result$data['serviceStudyYear'] = l$serviceStudyYear;
    }
    if (_$data.containsKey('showKodasCheckbox')) {
      final l$showKodasCheckbox = showKodasCheckbox;
      result$data['showKodasCheckbox'] = l$showKodasCheckbox;
    }
    return result$data;
  }

  CopyWith_Input_HistoryMeetingsStreamCursorValueInput<
    Input_HistoryMeetingsStreamCursorValueInput
  >
  get copyWith =>
      CopyWith_Input_HistoryMeetingsStreamCursorValueInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_HistoryMeetingsStreamCursorValueInput ||
        runtimeType != other.runtimeType) {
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
    final l$autoAttendanceEndTime = autoAttendanceEndTime;
    final lOther$autoAttendanceEndTime = other.autoAttendanceEndTime;
    if (_$data.containsKey('autoAttendanceEndTime') !=
        other._$data.containsKey('autoAttendanceEndTime')) {
      return false;
    }
    if (l$autoAttendanceEndTime != lOther$autoAttendanceEndTime) {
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
    final l$autoAttendanceStartTime = autoAttendanceStartTime;
    final lOther$autoAttendanceStartTime = other.autoAttendanceStartTime;
    if (_$data.containsKey('autoAttendanceStartTime') !=
        other._$data.containsKey('autoAttendanceStartTime')) {
      return false;
    }
    if (l$autoAttendanceStartTime != lOther$autoAttendanceStartTime) {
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
    final l$autoCommunionEndTime = autoCommunionEndTime;
    final lOther$autoCommunionEndTime = other.autoCommunionEndTime;
    if (_$data.containsKey('autoCommunionEndTime') !=
        other._$data.containsKey('autoCommunionEndTime')) {
      return false;
    }
    if (l$autoCommunionEndTime != lOther$autoCommunionEndTime) {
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
    final l$color = color;
    final lOther$color = other.color;
    if (_$data.containsKey('color') != other._$data.containsKey('color')) {
      return false;
    }
    if (l$color != lOther$color) {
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
    final l$id = id;
    final lOther$id = other.id;
    if (_$data.containsKey('id') != other._$data.containsKey('id')) {
      return false;
    }
    if (l$id != lOther$id) {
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
    final l$name = name;
    final lOther$name = other.name;
    if (_$data.containsKey('name') != other._$data.containsKey('name')) {
      return false;
    }
    if (l$name != lOther$name) {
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
    final l$showKodasCheckbox = showKodasCheckbox;
    final lOther$showKodasCheckbox = other.showKodasCheckbox;
    if (_$data.containsKey('showKodasCheckbox') !=
        other._$data.containsKey('showKodasCheckbox')) {
      return false;
    }
    if (l$showKodasCheckbox != lOther$showKodasCheckbox) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$audience = audience;
    final l$autoAttendanceEndTime = autoAttendanceEndTime;
    final l$autoAttendanceRecordsServants = autoAttendanceRecordsServants;
    final l$autoAttendanceStartTime = autoAttendanceStartTime;
    final l$autoAttendanceWeekday = autoAttendanceWeekday;
    final l$autoCommunionEndTime = autoCommunionEndTime;
    final l$autoCommunionStartTime = autoCommunionStartTime;
    final l$color = color;
    final l$groupId = groupId;
    final l$id = id;
    final l$isArchived = isArchived;
    final l$name = name;
    final l$serviceGender = serviceGender;
    final l$serviceId = serviceId;
    final l$serviceStudyYear = serviceStudyYear;
    final l$showKodasCheckbox = showKodasCheckbox;
    return Object.hashAll([
      _$data.containsKey('audience') ? l$audience : const {},
      _$data.containsKey('autoAttendanceEndTime')
          ? l$autoAttendanceEndTime
          : const {},
      _$data.containsKey('autoAttendanceRecordsServants')
          ? l$autoAttendanceRecordsServants
          : const {},
      _$data.containsKey('autoAttendanceStartTime')
          ? l$autoAttendanceStartTime
          : const {},
      _$data.containsKey('autoAttendanceWeekday')
          ? l$autoAttendanceWeekday
          : const {},
      _$data.containsKey('autoCommunionEndTime')
          ? l$autoCommunionEndTime
          : const {},
      _$data.containsKey('autoCommunionStartTime')
          ? l$autoCommunionStartTime
          : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('groupId') ? l$groupId : const {},
      _$data.containsKey('id') ? l$id : const {},
      _$data.containsKey('isArchived') ? l$isArchived : const {},
      _$data.containsKey('name') ? l$name : const {},
      _$data.containsKey('serviceGender') ? l$serviceGender : const {},
      _$data.containsKey('serviceId') ? l$serviceId : const {},
      _$data.containsKey('serviceStudyYear') ? l$serviceStudyYear : const {},
      _$data.containsKey('showKodasCheckbox') ? l$showKodasCheckbox : const {},
    ]);
  }
}

abstract class CopyWith_Input_HistoryMeetingsStreamCursorValueInput<TRes> {
  factory CopyWith_Input_HistoryMeetingsStreamCursorValueInput(
    Input_HistoryMeetingsStreamCursorValueInput instance,
    TRes Function(Input_HistoryMeetingsStreamCursorValueInput) then,
  ) = _CopyWithImpl_Input_HistoryMeetingsStreamCursorValueInput;

  factory CopyWith_Input_HistoryMeetingsStreamCursorValueInput.stub(TRes res) =
      _CopyWithStubImpl_Input_HistoryMeetingsStreamCursorValueInput;

  TRes call({
    String? audience,
    TimeOfDay? autoAttendanceEndTime,
    bool? autoAttendanceRecordsServants,
    TimeOfDay? autoAttendanceStartTime,
    int? autoAttendanceWeekday,
    TimeOfDay? autoCommunionEndTime,
    TimeOfDay? autoCommunionStartTime,
    int? color,
    UuidValue? groupId,
    UuidValue? id,
    bool? isArchived,
    String? name,
    bool? serviceGender,
    UuidValue? serviceId,
    int? serviceStudyYear,
    bool? showKodasCheckbox,
  });
}

class _CopyWithImpl_Input_HistoryMeetingsStreamCursorValueInput<TRes>
    implements CopyWith_Input_HistoryMeetingsStreamCursorValueInput<TRes> {
  _CopyWithImpl_Input_HistoryMeetingsStreamCursorValueInput(
    this._instance,
    this._then,
  );

  final Input_HistoryMeetingsStreamCursorValueInput _instance;

  final TRes Function(Input_HistoryMeetingsStreamCursorValueInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? audience = _undefined,
    Object? autoAttendanceEndTime = _undefined,
    Object? autoAttendanceRecordsServants = _undefined,
    Object? autoAttendanceStartTime = _undefined,
    Object? autoAttendanceWeekday = _undefined,
    Object? autoCommunionEndTime = _undefined,
    Object? autoCommunionStartTime = _undefined,
    Object? color = _undefined,
    Object? groupId = _undefined,
    Object? id = _undefined,
    Object? isArchived = _undefined,
    Object? name = _undefined,
    Object? serviceGender = _undefined,
    Object? serviceId = _undefined,
    Object? serviceStudyYear = _undefined,
    Object? showKodasCheckbox = _undefined,
  }) => _then(
    Input_HistoryMeetingsStreamCursorValueInput._({
      ..._instance._$data,
      if (audience != _undefined) 'audience': (audience as String?),
      if (autoAttendanceEndTime != _undefined)
        'autoAttendanceEndTime': (autoAttendanceEndTime as TimeOfDay?),
      if (autoAttendanceRecordsServants != _undefined)
        'autoAttendanceRecordsServants':
            (autoAttendanceRecordsServants as bool?),
      if (autoAttendanceStartTime != _undefined)
        'autoAttendanceStartTime': (autoAttendanceStartTime as TimeOfDay?),
      if (autoAttendanceWeekday != _undefined)
        'autoAttendanceWeekday': (autoAttendanceWeekday as int?),
      if (autoCommunionEndTime != _undefined)
        'autoCommunionEndTime': (autoCommunionEndTime as TimeOfDay?),
      if (autoCommunionStartTime != _undefined)
        'autoCommunionStartTime': (autoCommunionStartTime as TimeOfDay?),
      if (color != _undefined) 'color': (color as int?),
      if (groupId != _undefined) 'groupId': (groupId as UuidValue?),
      if (id != _undefined) 'id': (id as UuidValue?),
      if (isArchived != _undefined) 'isArchived': (isArchived as bool?),
      if (name != _undefined) 'name': (name as String?),
      if (serviceGender != _undefined)
        'serviceGender': (serviceGender as bool?),
      if (serviceId != _undefined) 'serviceId': (serviceId as UuidValue?),
      if (serviceStudyYear != _undefined)
        'serviceStudyYear': (serviceStudyYear as int?),
      if (showKodasCheckbox != _undefined)
        'showKodasCheckbox': (showKodasCheckbox as bool?),
    }),
  );
}

class _CopyWithStubImpl_Input_HistoryMeetingsStreamCursorValueInput<TRes>
    implements CopyWith_Input_HistoryMeetingsStreamCursorValueInput<TRes> {
  _CopyWithStubImpl_Input_HistoryMeetingsStreamCursorValueInput(this._res);

  TRes _res;

  call({
    String? audience,
    TimeOfDay? autoAttendanceEndTime,
    bool? autoAttendanceRecordsServants,
    TimeOfDay? autoAttendanceStartTime,
    int? autoAttendanceWeekday,
    TimeOfDay? autoCommunionEndTime,
    TimeOfDay? autoCommunionStartTime,
    int? color,
    UuidValue? groupId,
    UuidValue? id,
    bool? isArchived,
    String? name,
    bool? serviceGender,
    UuidValue? serviceId,
    int? serviceStudyYear,
    bool? showKodasCheckbox,
  }) => _res;
}

class Input_HistoryMeetingsSumOrderBy {
  factory Input_HistoryMeetingsSumOrderBy({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => Input_HistoryMeetingsSumOrderBy._({
    if (autoAttendanceWeekday != null)
      r'autoAttendanceWeekday': autoAttendanceWeekday,
    if (color != null) r'color': color,
    if (serviceStudyYear != null) r'serviceStudyYear': serviceStudyYear,
  });

  Input_HistoryMeetingsSumOrderBy._(this._$data);

  factory Input_HistoryMeetingsSumOrderBy.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = data['autoAttendanceWeekday'];
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : fromJson_Enum_OrderBy((l$autoAttendanceWeekday as String));
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = l$color == null
          ? null
          : fromJson_Enum_OrderBy((l$color as String));
    }
    if (data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = data['serviceStudyYear'];
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : fromJson_Enum_OrderBy((l$serviceStudyYear as String));
    }
    return Input_HistoryMeetingsSumOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OrderBy? get autoAttendanceWeekday =>
      (_$data['autoAttendanceWeekday'] as Enum_OrderBy?);

  Enum_OrderBy? get color => (_$data['color'] as Enum_OrderBy?);

  Enum_OrderBy? get serviceStudyYear =>
      (_$data['serviceStudyYear'] as Enum_OrderBy?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = autoAttendanceWeekday;
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : toJson_Enum_OrderBy(l$autoAttendanceWeekday);
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color == null
          ? null
          : toJson_Enum_OrderBy(l$color);
    }
    if (_$data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = serviceStudyYear;
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : toJson_Enum_OrderBy(l$serviceStudyYear);
    }
    return result$data;
  }

  CopyWith_Input_HistoryMeetingsSumOrderBy<Input_HistoryMeetingsSumOrderBy>
  get copyWith => CopyWith_Input_HistoryMeetingsSumOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_HistoryMeetingsSumOrderBy ||
        runtimeType != other.runtimeType) {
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
    final l$color = color;
    final lOther$color = other.color;
    if (_$data.containsKey('color') != other._$data.containsKey('color')) {
      return false;
    }
    if (l$color != lOther$color) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$autoAttendanceWeekday = autoAttendanceWeekday;
    final l$color = color;
    final l$serviceStudyYear = serviceStudyYear;
    return Object.hashAll([
      _$data.containsKey('autoAttendanceWeekday')
          ? l$autoAttendanceWeekday
          : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('serviceStudyYear') ? l$serviceStudyYear : const {},
    ]);
  }
}

abstract class CopyWith_Input_HistoryMeetingsSumOrderBy<TRes> {
  factory CopyWith_Input_HistoryMeetingsSumOrderBy(
    Input_HistoryMeetingsSumOrderBy instance,
    TRes Function(Input_HistoryMeetingsSumOrderBy) then,
  ) = _CopyWithImpl_Input_HistoryMeetingsSumOrderBy;

  factory CopyWith_Input_HistoryMeetingsSumOrderBy.stub(TRes res) =
      _CopyWithStubImpl_Input_HistoryMeetingsSumOrderBy;

  TRes call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  });
}

class _CopyWithImpl_Input_HistoryMeetingsSumOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsSumOrderBy<TRes> {
  _CopyWithImpl_Input_HistoryMeetingsSumOrderBy(this._instance, this._then);

  final Input_HistoryMeetingsSumOrderBy _instance;

  final TRes Function(Input_HistoryMeetingsSumOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? autoAttendanceWeekday = _undefined,
    Object? color = _undefined,
    Object? serviceStudyYear = _undefined,
  }) => _then(
    Input_HistoryMeetingsSumOrderBy._({
      ..._instance._$data,
      if (autoAttendanceWeekday != _undefined)
        'autoAttendanceWeekday': (autoAttendanceWeekday as Enum_OrderBy?),
      if (color != _undefined) 'color': (color as Enum_OrderBy?),
      if (serviceStudyYear != _undefined)
        'serviceStudyYear': (serviceStudyYear as Enum_OrderBy?),
    }),
  );
}

class _CopyWithStubImpl_Input_HistoryMeetingsSumOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsSumOrderBy<TRes> {
  _CopyWithStubImpl_Input_HistoryMeetingsSumOrderBy(this._res);

  TRes _res;

  call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => _res;
}

class Input_HistoryMeetingsUpdates {
  factory Input_HistoryMeetingsUpdates({
    Input_HistoryMeetingsIncInput? $_inc,
    Input_HistoryMeetingsSetInput? $_set,
    required Input_HistoryMeetingsBoolExp where,
  }) => Input_HistoryMeetingsUpdates._({
    if ($_inc != null) r'_inc': $_inc,
    if ($_set != null) r'_set': $_set,
    r'where': where,
  });

  Input_HistoryMeetingsUpdates._(this._$data);

  factory Input_HistoryMeetingsUpdates.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('_inc')) {
      final l$$_inc = data['_inc'];
      result$data['_inc'] = l$$_inc == null
          ? null
          : Input_HistoryMeetingsIncInput.fromJson(
              (l$$_inc as Map<String, dynamic>),
            );
    }
    if (data.containsKey('_set')) {
      final l$$_set = data['_set'];
      result$data['_set'] = l$$_set == null
          ? null
          : Input_HistoryMeetingsSetInput.fromJson(
              (l$$_set as Map<String, dynamic>),
            );
    }
    final l$where = data['where'];
    result$data['where'] = Input_HistoryMeetingsBoolExp.fromJson(
      (l$where as Map<String, dynamic>),
    );
    return Input_HistoryMeetingsUpdates._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_HistoryMeetingsIncInput? get $_inc =>
      (_$data['_inc'] as Input_HistoryMeetingsIncInput?);

  Input_HistoryMeetingsSetInput? get $_set =>
      (_$data['_set'] as Input_HistoryMeetingsSetInput?);

  Input_HistoryMeetingsBoolExp get where =>
      (_$data['where'] as Input_HistoryMeetingsBoolExp);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('_inc')) {
      final l$$_inc = $_inc;
      result$data['_inc'] = l$$_inc?.toJson();
    }
    if (_$data.containsKey('_set')) {
      final l$$_set = $_set;
      result$data['_set'] = l$$_set?.toJson();
    }
    final l$where = where;
    result$data['where'] = l$where.toJson();
    return result$data;
  }

  CopyWith_Input_HistoryMeetingsUpdates<Input_HistoryMeetingsUpdates>
  get copyWith => CopyWith_Input_HistoryMeetingsUpdates(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_HistoryMeetingsUpdates ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$$_inc = $_inc;
    final lOther$$_inc = other.$_inc;
    if (_$data.containsKey('_inc') != other._$data.containsKey('_inc')) {
      return false;
    }
    if (l$$_inc != lOther$$_inc) {
      return false;
    }
    final l$$_set = $_set;
    final lOther$$_set = other.$_set;
    if (_$data.containsKey('_set') != other._$data.containsKey('_set')) {
      return false;
    }
    if (l$$_set != lOther$$_set) {
      return false;
    }
    final l$where = where;
    final lOther$where = other.where;
    if (l$where != lOther$where) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$$_inc = $_inc;
    final l$$_set = $_set;
    final l$where = where;
    return Object.hashAll([
      _$data.containsKey('_inc') ? l$$_inc : const {},
      _$data.containsKey('_set') ? l$$_set : const {},
      l$where,
    ]);
  }
}

abstract class CopyWith_Input_HistoryMeetingsUpdates<TRes> {
  factory CopyWith_Input_HistoryMeetingsUpdates(
    Input_HistoryMeetingsUpdates instance,
    TRes Function(Input_HistoryMeetingsUpdates) then,
  ) = _CopyWithImpl_Input_HistoryMeetingsUpdates;

  factory CopyWith_Input_HistoryMeetingsUpdates.stub(TRes res) =
      _CopyWithStubImpl_Input_HistoryMeetingsUpdates;

  TRes call({
    Input_HistoryMeetingsIncInput? $_inc,
    Input_HistoryMeetingsSetInput? $_set,
    Input_HistoryMeetingsBoolExp? where,
  });
  CopyWith_Input_HistoryMeetingsIncInput<TRes> get $_inc;
  CopyWith_Input_HistoryMeetingsSetInput<TRes> get $_set;
  CopyWith_Input_HistoryMeetingsBoolExp<TRes> get where;
}

class _CopyWithImpl_Input_HistoryMeetingsUpdates<TRes>
    implements CopyWith_Input_HistoryMeetingsUpdates<TRes> {
  _CopyWithImpl_Input_HistoryMeetingsUpdates(this._instance, this._then);

  final Input_HistoryMeetingsUpdates _instance;

  final TRes Function(Input_HistoryMeetingsUpdates) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? $_inc = _undefined,
    Object? $_set = _undefined,
    Object? where = _undefined,
  }) => _then(
    Input_HistoryMeetingsUpdates._({
      ..._instance._$data,
      if ($_inc != _undefined)
        '_inc': ($_inc as Input_HistoryMeetingsIncInput?),
      if ($_set != _undefined)
        '_set': ($_set as Input_HistoryMeetingsSetInput?),
      if (where != _undefined && where != null)
        'where': (where as Input_HistoryMeetingsBoolExp),
    }),
  );

  CopyWith_Input_HistoryMeetingsIncInput<TRes> get $_inc {
    final local$$_inc = _instance.$_inc;
    return local$$_inc == null
        ? CopyWith_Input_HistoryMeetingsIncInput.stub(_then(_instance))
        : CopyWith_Input_HistoryMeetingsIncInput(
            local$$_inc,
            (e) => call($_inc: e),
          );
  }

  CopyWith_Input_HistoryMeetingsSetInput<TRes> get $_set {
    final local$$_set = _instance.$_set;
    return local$$_set == null
        ? CopyWith_Input_HistoryMeetingsSetInput.stub(_then(_instance))
        : CopyWith_Input_HistoryMeetingsSetInput(
            local$$_set,
            (e) => call($_set: e),
          );
  }

  CopyWith_Input_HistoryMeetingsBoolExp<TRes> get where {
    final local$where = _instance.where;
    return CopyWith_Input_HistoryMeetingsBoolExp(
      local$where,
      (e) => call(where: e),
    );
  }
}

class _CopyWithStubImpl_Input_HistoryMeetingsUpdates<TRes>
    implements CopyWith_Input_HistoryMeetingsUpdates<TRes> {
  _CopyWithStubImpl_Input_HistoryMeetingsUpdates(this._res);

  TRes _res;

  call({
    Input_HistoryMeetingsIncInput? $_inc,
    Input_HistoryMeetingsSetInput? $_set,
    Input_HistoryMeetingsBoolExp? where,
  }) => _res;

  CopyWith_Input_HistoryMeetingsIncInput<TRes> get $_inc =>
      CopyWith_Input_HistoryMeetingsIncInput.stub(_res);

  CopyWith_Input_HistoryMeetingsSetInput<TRes> get $_set =>
      CopyWith_Input_HistoryMeetingsSetInput.stub(_res);

  CopyWith_Input_HistoryMeetingsBoolExp<TRes> get where =>
      CopyWith_Input_HistoryMeetingsBoolExp.stub(_res);
}

class Input_HistoryMeetingsVarPopOrderBy {
  factory Input_HistoryMeetingsVarPopOrderBy({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => Input_HistoryMeetingsVarPopOrderBy._({
    if (autoAttendanceWeekday != null)
      r'autoAttendanceWeekday': autoAttendanceWeekday,
    if (color != null) r'color': color,
    if (serviceStudyYear != null) r'serviceStudyYear': serviceStudyYear,
  });

  Input_HistoryMeetingsVarPopOrderBy._(this._$data);

  factory Input_HistoryMeetingsVarPopOrderBy.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = data['autoAttendanceWeekday'];
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : fromJson_Enum_OrderBy((l$autoAttendanceWeekday as String));
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = l$color == null
          ? null
          : fromJson_Enum_OrderBy((l$color as String));
    }
    if (data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = data['serviceStudyYear'];
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : fromJson_Enum_OrderBy((l$serviceStudyYear as String));
    }
    return Input_HistoryMeetingsVarPopOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OrderBy? get autoAttendanceWeekday =>
      (_$data['autoAttendanceWeekday'] as Enum_OrderBy?);

  Enum_OrderBy? get color => (_$data['color'] as Enum_OrderBy?);

  Enum_OrderBy? get serviceStudyYear =>
      (_$data['serviceStudyYear'] as Enum_OrderBy?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = autoAttendanceWeekday;
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : toJson_Enum_OrderBy(l$autoAttendanceWeekday);
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color == null
          ? null
          : toJson_Enum_OrderBy(l$color);
    }
    if (_$data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = serviceStudyYear;
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : toJson_Enum_OrderBy(l$serviceStudyYear);
    }
    return result$data;
  }

  CopyWith_Input_HistoryMeetingsVarPopOrderBy<
    Input_HistoryMeetingsVarPopOrderBy
  >
  get copyWith => CopyWith_Input_HistoryMeetingsVarPopOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_HistoryMeetingsVarPopOrderBy ||
        runtimeType != other.runtimeType) {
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
    final l$color = color;
    final lOther$color = other.color;
    if (_$data.containsKey('color') != other._$data.containsKey('color')) {
      return false;
    }
    if (l$color != lOther$color) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$autoAttendanceWeekday = autoAttendanceWeekday;
    final l$color = color;
    final l$serviceStudyYear = serviceStudyYear;
    return Object.hashAll([
      _$data.containsKey('autoAttendanceWeekday')
          ? l$autoAttendanceWeekday
          : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('serviceStudyYear') ? l$serviceStudyYear : const {},
    ]);
  }
}

abstract class CopyWith_Input_HistoryMeetingsVarPopOrderBy<TRes> {
  factory CopyWith_Input_HistoryMeetingsVarPopOrderBy(
    Input_HistoryMeetingsVarPopOrderBy instance,
    TRes Function(Input_HistoryMeetingsVarPopOrderBy) then,
  ) = _CopyWithImpl_Input_HistoryMeetingsVarPopOrderBy;

  factory CopyWith_Input_HistoryMeetingsVarPopOrderBy.stub(TRes res) =
      _CopyWithStubImpl_Input_HistoryMeetingsVarPopOrderBy;

  TRes call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  });
}

class _CopyWithImpl_Input_HistoryMeetingsVarPopOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsVarPopOrderBy<TRes> {
  _CopyWithImpl_Input_HistoryMeetingsVarPopOrderBy(this._instance, this._then);

  final Input_HistoryMeetingsVarPopOrderBy _instance;

  final TRes Function(Input_HistoryMeetingsVarPopOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? autoAttendanceWeekday = _undefined,
    Object? color = _undefined,
    Object? serviceStudyYear = _undefined,
  }) => _then(
    Input_HistoryMeetingsVarPopOrderBy._({
      ..._instance._$data,
      if (autoAttendanceWeekday != _undefined)
        'autoAttendanceWeekday': (autoAttendanceWeekday as Enum_OrderBy?),
      if (color != _undefined) 'color': (color as Enum_OrderBy?),
      if (serviceStudyYear != _undefined)
        'serviceStudyYear': (serviceStudyYear as Enum_OrderBy?),
    }),
  );
}

class _CopyWithStubImpl_Input_HistoryMeetingsVarPopOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsVarPopOrderBy<TRes> {
  _CopyWithStubImpl_Input_HistoryMeetingsVarPopOrderBy(this._res);

  TRes _res;

  call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => _res;
}

class Input_HistoryMeetingsVarSampOrderBy {
  factory Input_HistoryMeetingsVarSampOrderBy({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => Input_HistoryMeetingsVarSampOrderBy._({
    if (autoAttendanceWeekday != null)
      r'autoAttendanceWeekday': autoAttendanceWeekday,
    if (color != null) r'color': color,
    if (serviceStudyYear != null) r'serviceStudyYear': serviceStudyYear,
  });

  Input_HistoryMeetingsVarSampOrderBy._(this._$data);

  factory Input_HistoryMeetingsVarSampOrderBy.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = data['autoAttendanceWeekday'];
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : fromJson_Enum_OrderBy((l$autoAttendanceWeekday as String));
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = l$color == null
          ? null
          : fromJson_Enum_OrderBy((l$color as String));
    }
    if (data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = data['serviceStudyYear'];
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : fromJson_Enum_OrderBy((l$serviceStudyYear as String));
    }
    return Input_HistoryMeetingsVarSampOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OrderBy? get autoAttendanceWeekday =>
      (_$data['autoAttendanceWeekday'] as Enum_OrderBy?);

  Enum_OrderBy? get color => (_$data['color'] as Enum_OrderBy?);

  Enum_OrderBy? get serviceStudyYear =>
      (_$data['serviceStudyYear'] as Enum_OrderBy?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = autoAttendanceWeekday;
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : toJson_Enum_OrderBy(l$autoAttendanceWeekday);
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color == null
          ? null
          : toJson_Enum_OrderBy(l$color);
    }
    if (_$data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = serviceStudyYear;
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : toJson_Enum_OrderBy(l$serviceStudyYear);
    }
    return result$data;
  }

  CopyWith_Input_HistoryMeetingsVarSampOrderBy<
    Input_HistoryMeetingsVarSampOrderBy
  >
  get copyWith => CopyWith_Input_HistoryMeetingsVarSampOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_HistoryMeetingsVarSampOrderBy ||
        runtimeType != other.runtimeType) {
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
    final l$color = color;
    final lOther$color = other.color;
    if (_$data.containsKey('color') != other._$data.containsKey('color')) {
      return false;
    }
    if (l$color != lOther$color) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$autoAttendanceWeekday = autoAttendanceWeekday;
    final l$color = color;
    final l$serviceStudyYear = serviceStudyYear;
    return Object.hashAll([
      _$data.containsKey('autoAttendanceWeekday')
          ? l$autoAttendanceWeekday
          : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('serviceStudyYear') ? l$serviceStudyYear : const {},
    ]);
  }
}

abstract class CopyWith_Input_HistoryMeetingsVarSampOrderBy<TRes> {
  factory CopyWith_Input_HistoryMeetingsVarSampOrderBy(
    Input_HistoryMeetingsVarSampOrderBy instance,
    TRes Function(Input_HistoryMeetingsVarSampOrderBy) then,
  ) = _CopyWithImpl_Input_HistoryMeetingsVarSampOrderBy;

  factory CopyWith_Input_HistoryMeetingsVarSampOrderBy.stub(TRes res) =
      _CopyWithStubImpl_Input_HistoryMeetingsVarSampOrderBy;

  TRes call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  });
}

class _CopyWithImpl_Input_HistoryMeetingsVarSampOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsVarSampOrderBy<TRes> {
  _CopyWithImpl_Input_HistoryMeetingsVarSampOrderBy(this._instance, this._then);

  final Input_HistoryMeetingsVarSampOrderBy _instance;

  final TRes Function(Input_HistoryMeetingsVarSampOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? autoAttendanceWeekday = _undefined,
    Object? color = _undefined,
    Object? serviceStudyYear = _undefined,
  }) => _then(
    Input_HistoryMeetingsVarSampOrderBy._({
      ..._instance._$data,
      if (autoAttendanceWeekday != _undefined)
        'autoAttendanceWeekday': (autoAttendanceWeekday as Enum_OrderBy?),
      if (color != _undefined) 'color': (color as Enum_OrderBy?),
      if (serviceStudyYear != _undefined)
        'serviceStudyYear': (serviceStudyYear as Enum_OrderBy?),
    }),
  );
}

class _CopyWithStubImpl_Input_HistoryMeetingsVarSampOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsVarSampOrderBy<TRes> {
  _CopyWithStubImpl_Input_HistoryMeetingsVarSampOrderBy(this._res);

  TRes _res;

  call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => _res;
}

class Input_HistoryMeetingsVarianceOrderBy {
  factory Input_HistoryMeetingsVarianceOrderBy({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => Input_HistoryMeetingsVarianceOrderBy._({
    if (autoAttendanceWeekday != null)
      r'autoAttendanceWeekday': autoAttendanceWeekday,
    if (color != null) r'color': color,
    if (serviceStudyYear != null) r'serviceStudyYear': serviceStudyYear,
  });

  Input_HistoryMeetingsVarianceOrderBy._(this._$data);

  factory Input_HistoryMeetingsVarianceOrderBy.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = data['autoAttendanceWeekday'];
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : fromJson_Enum_OrderBy((l$autoAttendanceWeekday as String));
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = l$color == null
          ? null
          : fromJson_Enum_OrderBy((l$color as String));
    }
    if (data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = data['serviceStudyYear'];
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : fromJson_Enum_OrderBy((l$serviceStudyYear as String));
    }
    return Input_HistoryMeetingsVarianceOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OrderBy? get autoAttendanceWeekday =>
      (_$data['autoAttendanceWeekday'] as Enum_OrderBy?);

  Enum_OrderBy? get color => (_$data['color'] as Enum_OrderBy?);

  Enum_OrderBy? get serviceStudyYear =>
      (_$data['serviceStudyYear'] as Enum_OrderBy?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('autoAttendanceWeekday')) {
      final l$autoAttendanceWeekday = autoAttendanceWeekday;
      result$data['autoAttendanceWeekday'] = l$autoAttendanceWeekday == null
          ? null
          : toJson_Enum_OrderBy(l$autoAttendanceWeekday);
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color == null
          ? null
          : toJson_Enum_OrderBy(l$color);
    }
    if (_$data.containsKey('serviceStudyYear')) {
      final l$serviceStudyYear = serviceStudyYear;
      result$data['serviceStudyYear'] = l$serviceStudyYear == null
          ? null
          : toJson_Enum_OrderBy(l$serviceStudyYear);
    }
    return result$data;
  }

  CopyWith_Input_HistoryMeetingsVarianceOrderBy<
    Input_HistoryMeetingsVarianceOrderBy
  >
  get copyWith => CopyWith_Input_HistoryMeetingsVarianceOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_HistoryMeetingsVarianceOrderBy ||
        runtimeType != other.runtimeType) {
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
    final l$color = color;
    final lOther$color = other.color;
    if (_$data.containsKey('color') != other._$data.containsKey('color')) {
      return false;
    }
    if (l$color != lOther$color) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$autoAttendanceWeekday = autoAttendanceWeekday;
    final l$color = color;
    final l$serviceStudyYear = serviceStudyYear;
    return Object.hashAll([
      _$data.containsKey('autoAttendanceWeekday')
          ? l$autoAttendanceWeekday
          : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('serviceStudyYear') ? l$serviceStudyYear : const {},
    ]);
  }
}

abstract class CopyWith_Input_HistoryMeetingsVarianceOrderBy<TRes> {
  factory CopyWith_Input_HistoryMeetingsVarianceOrderBy(
    Input_HistoryMeetingsVarianceOrderBy instance,
    TRes Function(Input_HistoryMeetingsVarianceOrderBy) then,
  ) = _CopyWithImpl_Input_HistoryMeetingsVarianceOrderBy;

  factory CopyWith_Input_HistoryMeetingsVarianceOrderBy.stub(TRes res) =
      _CopyWithStubImpl_Input_HistoryMeetingsVarianceOrderBy;

  TRes call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  });
}

class _CopyWithImpl_Input_HistoryMeetingsVarianceOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsVarianceOrderBy<TRes> {
  _CopyWithImpl_Input_HistoryMeetingsVarianceOrderBy(
    this._instance,
    this._then,
  );

  final Input_HistoryMeetingsVarianceOrderBy _instance;

  final TRes Function(Input_HistoryMeetingsVarianceOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? autoAttendanceWeekday = _undefined,
    Object? color = _undefined,
    Object? serviceStudyYear = _undefined,
  }) => _then(
    Input_HistoryMeetingsVarianceOrderBy._({
      ..._instance._$data,
      if (autoAttendanceWeekday != _undefined)
        'autoAttendanceWeekday': (autoAttendanceWeekday as Enum_OrderBy?),
      if (color != _undefined) 'color': (color as Enum_OrderBy?),
      if (serviceStudyYear != _undefined)
        'serviceStudyYear': (serviceStudyYear as Enum_OrderBy?),
    }),
  );
}

class _CopyWithStubImpl_Input_HistoryMeetingsVarianceOrderBy<TRes>
    implements CopyWith_Input_HistoryMeetingsVarianceOrderBy<TRes> {
  _CopyWithStubImpl_Input_HistoryMeetingsVarianceOrderBy(this._res);

  TRes _res;

  call({
    Enum_OrderBy? autoAttendanceWeekday,
    Enum_OrderBy? color,
    Enum_OrderBy? serviceStudyYear,
  }) => _res;
}

class Input_HistoryVisitHistoryAggregateBoolExp {
  factory Input_HistoryVisitHistoryAggregateBoolExp({
    Input_historyVisitHistoryAggregateBoolExpBool_and? bool_and,
    Input_historyVisitHistoryAggregateBoolExpBool_or? bool_or,
    Input_historyVisitHistoryAggregateBoolExpCount? count,
  }) => Input_HistoryVisitHistoryAggregateBoolExp._({
    if (bool_and != null) r'bool_and': bool_and,
    if (bool_or != null) r'bool_or': bool_or,
    if (count != null) r'count': count,
  });

  Input_HistoryVisitHistoryAggregateBoolExp._(this._$data);

  factory Input_HistoryVisitHistoryAggregateBoolExp.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('bool_and')) {
      final l$bool_and = data['bool_and'];
      result$data['bool_and'] = l$bool_and == null
          ? null
          : Input_historyVisitHistoryAggregateBoolExpBool_and.fromJson(
              (l$bool_and as Map<String, dynamic>),
            );
    }
    if (data.containsKey('bool_or')) {
      final l$bool_or = data['bool_or'];
      result$data['bool_or'] = l$bool_or == null
          ? null
          : Input_historyVisitHistoryAggregateBoolExpBool_or.fromJson(
              (l$bool_or as Map<String, dynamic>),
            );
    }
    if (data.containsKey('count')) {
      final l$count = data['count'];
      result$data['count'] = l$count == null
          ? null
          : Input_historyVisitHistoryAggregateBoolExpCount.fromJson(
              (l$count as Map<String, dynamic>),
            );
    }
    return Input_HistoryVisitHistoryAggregateBoolExp._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_historyVisitHistoryAggregateBoolExpBool_and? get bool_and =>
      (_$data['bool_and']
          as Input_historyVisitHistoryAggregateBoolExpBool_and?);

  Input_historyVisitHistoryAggregateBoolExpBool_or? get bool_or =>
      (_$data['bool_or'] as Input_historyVisitHistoryAggregateBoolExpBool_or?);

  Input_historyVisitHistoryAggregateBoolExpCount? get count =>
      (_$data['count'] as Input_historyVisitHistoryAggregateBoolExpCount?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('bool_and')) {
      final l$bool_and = bool_and;
      result$data['bool_and'] = l$bool_and?.toJson();
    }
    if (_$data.containsKey('bool_or')) {
      final l$bool_or = bool_or;
      result$data['bool_or'] = l$bool_or?.toJson();
    }
    if (_$data.containsKey('count')) {
      final l$count = count;
      result$data['count'] = l$count?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_HistoryVisitHistoryAggregateBoolExp<
    Input_HistoryVisitHistoryAggregateBoolExp
  >
  get copyWith =>
      CopyWith_Input_HistoryVisitHistoryAggregateBoolExp(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_HistoryVisitHistoryAggregateBoolExp ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$bool_and = bool_and;
    final lOther$bool_and = other.bool_and;
    if (_$data.containsKey('bool_and') !=
        other._$data.containsKey('bool_and')) {
      return false;
    }
    if (l$bool_and != lOther$bool_and) {
      return false;
    }
    final l$bool_or = bool_or;
    final lOther$bool_or = other.bool_or;
    if (_$data.containsKey('bool_or') != other._$data.containsKey('bool_or')) {
      return false;
    }
    if (l$bool_or != lOther$bool_or) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (_$data.containsKey('count') != other._$data.containsKey('count')) {
      return false;
    }
    if (l$count != lOther$count) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$bool_and = bool_and;
    final l$bool_or = bool_or;
    final l$count = count;
    return Object.hashAll([
      _$data.containsKey('bool_and') ? l$bool_and : const {},
      _$data.containsKey('bool_or') ? l$bool_or : const {},
      _$data.containsKey('count') ? l$count : const {},
    ]);
  }
}

abstract class CopyWith_Input_HistoryVisitHistoryAggregateBoolExp<TRes> {
  factory CopyWith_Input_HistoryVisitHistoryAggregateBoolExp(
    Input_HistoryVisitHistoryAggregateBoolExp instance,
    TRes Function(Input_HistoryVisitHistoryAggregateBoolExp) then,
  ) = _CopyWithImpl_Input_HistoryVisitHistoryAggregateBoolExp;

  factory CopyWith_Input_HistoryVisitHistoryAggregateBoolExp.stub(TRes res) =
      _CopyWithStubImpl_Input_HistoryVisitHistoryAggregateBoolExp;

  TRes call({
    Input_historyVisitHistoryAggregateBoolExpBool_and? bool_and,
    Input_historyVisitHistoryAggregateBoolExpBool_or? bool_or,
    Input_historyVisitHistoryAggregateBoolExpCount? count,
  });
  CopyWith_Input_historyVisitHistoryAggregateBoolExpBool_and<TRes> get bool_and;
  CopyWith_Input_historyVisitHistoryAggregateBoolExpBool_or<TRes> get bool_or;
  CopyWith_Input_historyVisitHistoryAggregateBoolExpCount<TRes> get count;
}

class _CopyWithImpl_Input_HistoryVisitHistoryAggregateBoolExp<TRes>
    implements CopyWith_Input_HistoryVisitHistoryAggregateBoolExp<TRes> {
  _CopyWithImpl_Input_HistoryVisitHistoryAggregateBoolExp(
    this._instance,
    this._then,
  );

  final Input_HistoryVisitHistoryAggregateBoolExp _instance;

  final TRes Function(Input_HistoryVisitHistoryAggregateBoolExp) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? bool_and = _undefined,
    Object? bool_or = _undefined,
    Object? count = _undefined,
  }) => _then(
    Input_HistoryVisitHistoryAggregateBoolExp._({
      ..._instance._$data,
      if (bool_and != _undefined)
        'bool_and':
            (bool_and as Input_historyVisitHistoryAggregateBoolExpBool_and?),
      if (bool_or != _undefined)
        'bool_or':
            (bool_or as Input_historyVisitHistoryAggregateBoolExpBool_or?),
      if (count != _undefined)
        'count': (count as Input_historyVisitHistoryAggregateBoolExpCount?),
    }),
  );

  CopyWith_Input_historyVisitHistoryAggregateBoolExpBool_and<TRes>
  get bool_and {
    final local$bool_and = _instance.bool_and;
    return local$bool_and == null
        ? CopyWith_Input_historyVisitHistoryAggregateBoolExpBool_and.stub(
            _then(_instance),
          )
        : CopyWith_Input_historyVisitHistoryAggregateBoolExpBool_and(
            local$bool_and,
            (e) => call(bool_and: e),
          );
  }

  CopyWith_Input_historyVisitHistoryAggregateBoolExpBool_or<TRes> get bool_or {
    final local$bool_or = _instance.bool_or;
    return local$bool_or == null
        ? CopyWith_Input_historyVisitHistoryAggregateBoolExpBool_or.stub(
            _then(_instance),
          )
        : CopyWith_Input_historyVisitHistoryAggregateBoolExpBool_or(
            local$bool_or,
            (e) => call(bool_or: e),
          );
  }

  CopyWith_Input_historyVisitHistoryAggregateBoolExpCount<TRes> get count {
    final local$count = _instance.count;
    return local$count == null
        ? CopyWith_Input_historyVisitHistoryAggregateBoolExpCount.stub(
            _then(_instance),
          )
        : CopyWith_Input_historyVisitHistoryAggregateBoolExpCount(
            local$count,
            (e) => call(count: e),
          );
  }
}

class _CopyWithStubImpl_Input_HistoryVisitHistoryAggregateBoolExp<TRes>
    implements CopyWith_Input_HistoryVisitHistoryAggregateBoolExp<TRes> {
  _CopyWithStubImpl_Input_HistoryVisitHistoryAggregateBoolExp(this._res);

  TRes _res;

  call({
    Input_historyVisitHistoryAggregateBoolExpBool_and? bool_and,
    Input_historyVisitHistoryAggregateBoolExpBool_or? bool_or,
    Input_historyVisitHistoryAggregateBoolExpCount? count,
  }) => _res;

  CopyWith_Input_historyVisitHistoryAggregateBoolExpBool_and<TRes>
  get bool_and =>
      CopyWith_Input_historyVisitHistoryAggregateBoolExpBool_and.stub(_res);

  CopyWith_Input_historyVisitHistoryAggregateBoolExpBool_or<TRes> get bool_or =>
      CopyWith_Input_historyVisitHistoryAggregateBoolExpBool_or.stub(_res);

  CopyWith_Input_historyVisitHistoryAggregateBoolExpCount<TRes> get count =>
      CopyWith_Input_historyVisitHistoryAggregateBoolExpCount.stub(_res);
}

class Input_HistoryVisitHistoryAggregateOrderBy {
  factory Input_HistoryVisitHistoryAggregateOrderBy({
    Enum_OrderBy? count,
    Input_HistoryVisitHistoryMaxOrderBy? max,
    Input_HistoryVisitHistoryMinOrderBy? min,
  }) => Input_HistoryVisitHistoryAggregateOrderBy._({
    if (count != null) r'count': count,
    if (max != null) r'max': max,
    if (min != null) r'min': min,
  });

  Input_HistoryVisitHistoryAggregateOrderBy._(this._$data);

  factory Input_HistoryVisitHistoryAggregateOrderBy.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('count')) {
      final l$count = data['count'];
      result$data['count'] = l$count == null
          ? null
          : fromJson_Enum_OrderBy((l$count as String));
    }
    if (data.containsKey('max')) {
      final l$max = data['max'];
      result$data['max'] = l$max == null
          ? null
          : Input_HistoryVisitHistoryMaxOrderBy.fromJson(
              (l$max as Map<String, dynamic>),
            );
    }
    if (data.containsKey('min')) {
      final l$min = data['min'];
      result$data['min'] = l$min == null
          ? null
          : Input_HistoryVisitHistoryMinOrderBy.fromJson(
              (l$min as Map<String, dynamic>),
            );
    }
    return Input_HistoryVisitHistoryAggregateOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OrderBy? get count => (_$data['count'] as Enum_OrderBy?);

  Input_HistoryVisitHistoryMaxOrderBy? get max =>
      (_$data['max'] as Input_HistoryVisitHistoryMaxOrderBy?);

  Input_HistoryVisitHistoryMinOrderBy? get min =>
      (_$data['min'] as Input_HistoryVisitHistoryMinOrderBy?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('count')) {
      final l$count = count;
      result$data['count'] = l$count == null
          ? null
          : toJson_Enum_OrderBy(l$count);
    }
    if (_$data.containsKey('max')) {
      final l$max = max;
      result$data['max'] = l$max?.toJson();
    }
    if (_$data.containsKey('min')) {
      final l$min = min;
      result$data['min'] = l$min?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_HistoryVisitHistoryAggregateOrderBy<
    Input_HistoryVisitHistoryAggregateOrderBy
  >
  get copyWith =>
      CopyWith_Input_HistoryVisitHistoryAggregateOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_HistoryVisitHistoryAggregateOrderBy ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (_$data.containsKey('count') != other._$data.containsKey('count')) {
      return false;
    }
    if (l$count != lOther$count) {
      return false;
    }
    final l$max = max;
    final lOther$max = other.max;
    if (_$data.containsKey('max') != other._$data.containsKey('max')) {
      return false;
    }
    if (l$max != lOther$max) {
      return false;
    }
    final l$min = min;
    final lOther$min = other.min;
    if (_$data.containsKey('min') != other._$data.containsKey('min')) {
      return false;
    }
    if (l$min != lOther$min) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$max = max;
    final l$min = min;
    return Object.hashAll([
      _$data.containsKey('count') ? l$count : const {},
      _$data.containsKey('max') ? l$max : const {},
      _$data.containsKey('min') ? l$min : const {},
    ]);
  }
}
