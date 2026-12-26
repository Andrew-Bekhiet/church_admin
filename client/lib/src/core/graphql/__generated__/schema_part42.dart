// Part 42 of the schema
part of "schema.graphql.dart";

abstract class CopyWith_Input_NameComparisonExp<TRes> {
  factory CopyWith_Input_NameComparisonExp(
    Input_NameComparisonExp instance,
    TRes Function(Input_NameComparisonExp) then,
  ) = _CopyWithImpl_Input_NameComparisonExp;

  factory CopyWith_Input_NameComparisonExp.stub(TRes res) =
      _CopyWithStubImpl_Input_NameComparisonExp;

  TRes call({
    String? $_eq,
    String? $_gt,
    String? $_gte,
    List<String>? $_in,
    bool? $_isNull,
    String? $_lt,
    String? $_lte,
    String? $_neq,
    List<String>? $_nin,
  });
}

class _CopyWithImpl_Input_NameComparisonExp<TRes>
    implements CopyWith_Input_NameComparisonExp<TRes> {
  _CopyWithImpl_Input_NameComparisonExp(this._instance, this._then);

  final Input_NameComparisonExp _instance;

  final TRes Function(Input_NameComparisonExp) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? $_eq = _undefined,
    Object? $_gt = _undefined,
    Object? $_gte = _undefined,
    Object? $_in = _undefined,
    Object? $_isNull = _undefined,
    Object? $_lt = _undefined,
    Object? $_lte = _undefined,
    Object? $_neq = _undefined,
    Object? $_nin = _undefined,
  }) => _then(
    Input_NameComparisonExp._({
      ..._instance._$data,
      if ($_eq != _undefined) '_eq': ($_eq as String?),
      if ($_gt != _undefined) '_gt': ($_gt as String?),
      if ($_gte != _undefined) '_gte': ($_gte as String?),
      if ($_in != _undefined) '_in': ($_in as List<String>?),
      if ($_isNull != _undefined) '_isNull': ($_isNull as bool?),
      if ($_lt != _undefined) '_lt': ($_lt as String?),
      if ($_lte != _undefined) '_lte': ($_lte as String?),
      if ($_neq != _undefined) '_neq': ($_neq as String?),
      if ($_nin != _undefined) '_nin': ($_nin as List<String>?),
    }),
  );
}

class _CopyWithStubImpl_Input_NameComparisonExp<TRes>
    implements CopyWith_Input_NameComparisonExp<TRes> {
  _CopyWithStubImpl_Input_NameComparisonExp(this._res);

  TRes _res;

  call({
    String? $_eq,
    String? $_gt,
    String? $_gte,
    List<String>? $_in,
    bool? $_isNull,
    String? $_lt,
    String? $_lte,
    String? $_neq,
    List<String>? $_nin,
  }) => _res;
}

class Input_OperationsFingerprintSyncStatusBoolExp {
  factory Input_OperationsFingerprintSyncStatusBoolExp({
    List<Input_OperationsFingerprintSyncStatusBoolExp>? $_and,
    Input_OperationsFingerprintSyncStatusBoolExp? $_not,
    List<Input_OperationsFingerprintSyncStatusBoolExp>? $_or,
    Input_TimestamptzComparisonExp? lastSyncedAt,
  }) => Input_OperationsFingerprintSyncStatusBoolExp._({
    if ($_and != null) r'_and': $_and,
    if ($_not != null) r'_not': $_not,
    if ($_or != null) r'_or': $_or,
    if (lastSyncedAt != null) r'lastSyncedAt': lastSyncedAt,
  });

  Input_OperationsFingerprintSyncStatusBoolExp._(this._$data);

  factory Input_OperationsFingerprintSyncStatusBoolExp.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('_and')) {
      final l$$_and = data['_and'];
      result$data['_and'] = (l$$_and as List<dynamic>?)
          ?.map(
            (e) => Input_OperationsFingerprintSyncStatusBoolExp.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('_not')) {
      final l$$_not = data['_not'];
      result$data['_not'] = l$$_not == null
          ? null
          : Input_OperationsFingerprintSyncStatusBoolExp.fromJson(
              (l$$_not as Map<String, dynamic>),
            );
    }
    if (data.containsKey('_or')) {
      final l$$_or = data['_or'];
      result$data['_or'] = (l$$_or as List<dynamic>?)
          ?.map(
            (e) => Input_OperationsFingerprintSyncStatusBoolExp.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('lastSyncedAt')) {
      final l$lastSyncedAt = data['lastSyncedAt'];
      result$data['lastSyncedAt'] = l$lastSyncedAt == null
          ? null
          : Input_TimestamptzComparisonExp.fromJson(
              (l$lastSyncedAt as Map<String, dynamic>),
            );
    }
    return Input_OperationsFingerprintSyncStatusBoolExp._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_OperationsFingerprintSyncStatusBoolExp>? get $_and =>
      (_$data['_and'] as List<Input_OperationsFingerprintSyncStatusBoolExp>?);

  Input_OperationsFingerprintSyncStatusBoolExp? get $_not =>
      (_$data['_not'] as Input_OperationsFingerprintSyncStatusBoolExp?);

  List<Input_OperationsFingerprintSyncStatusBoolExp>? get $_or =>
      (_$data['_or'] as List<Input_OperationsFingerprintSyncStatusBoolExp>?);

  Input_TimestamptzComparisonExp? get lastSyncedAt =>
      (_$data['lastSyncedAt'] as Input_TimestamptzComparisonExp?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('_and')) {
      final l$$_and = $_and;
      result$data['_and'] = l$$_and?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('_not')) {
      final l$$_not = $_not;
      result$data['_not'] = l$$_not?.toJson();
    }
    if (_$data.containsKey('_or')) {
      final l$$_or = $_or;
      result$data['_or'] = l$$_or?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('lastSyncedAt')) {
      final l$lastSyncedAt = lastSyncedAt;
      result$data['lastSyncedAt'] = l$lastSyncedAt?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_OperationsFingerprintSyncStatusBoolExp<
    Input_OperationsFingerprintSyncStatusBoolExp
  >
  get copyWith =>
      CopyWith_Input_OperationsFingerprintSyncStatusBoolExp(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_OperationsFingerprintSyncStatusBoolExp ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$$_and = $_and;
    final lOther$$_and = other.$_and;
    if (_$data.containsKey('_and') != other._$data.containsKey('_and')) {
      return false;
    }
    if (l$$_and != null && lOther$$_and != null) {
      if (l$$_and.length != lOther$$_and.length) {
        return false;
      }
      for (int i = 0; i < l$$_and.length; i++) {
        final l$$_and$entry = l$$_and[i];
        final lOther$$_and$entry = lOther$$_and[i];
        if (l$$_and$entry != lOther$$_and$entry) {
          return false;
        }
      }
    } else if (l$$_and != lOther$$_and) {
      return false;
    }
    final l$$_not = $_not;
    final lOther$$_not = other.$_not;
    if (_$data.containsKey('_not') != other._$data.containsKey('_not')) {
      return false;
    }
    if (l$$_not != lOther$$_not) {
      return false;
    }
    final l$$_or = $_or;
    final lOther$$_or = other.$_or;
    if (_$data.containsKey('_or') != other._$data.containsKey('_or')) {
      return false;
    }
    if (l$$_or != null && lOther$$_or != null) {
      if (l$$_or.length != lOther$$_or.length) {
        return false;
      }
      for (int i = 0; i < l$$_or.length; i++) {
        final l$$_or$entry = l$$_or[i];
        final lOther$$_or$entry = lOther$$_or[i];
        if (l$$_or$entry != lOther$$_or$entry) {
          return false;
        }
      }
    } else if (l$$_or != lOther$$_or) {
      return false;
    }
    final l$lastSyncedAt = lastSyncedAt;
    final lOther$lastSyncedAt = other.lastSyncedAt;
    if (_$data.containsKey('lastSyncedAt') !=
        other._$data.containsKey('lastSyncedAt')) {
      return false;
    }
    if (l$lastSyncedAt != lOther$lastSyncedAt) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$$_and = $_and;
    final l$$_not = $_not;
    final l$$_or = $_or;
    final l$lastSyncedAt = lastSyncedAt;
    return Object.hashAll([
      _$data.containsKey('_and')
          ? l$$_and == null
                ? null
                : Object.hashAll(l$$_and.map((v) => v))
          : const {},
      _$data.containsKey('_not') ? l$$_not : const {},
      _$data.containsKey('_or')
          ? l$$_or == null
                ? null
                : Object.hashAll(l$$_or.map((v) => v))
          : const {},
      _$data.containsKey('lastSyncedAt') ? l$lastSyncedAt : const {},
    ]);
  }
}

abstract class CopyWith_Input_OperationsFingerprintSyncStatusBoolExp<TRes> {
  factory CopyWith_Input_OperationsFingerprintSyncStatusBoolExp(
    Input_OperationsFingerprintSyncStatusBoolExp instance,
    TRes Function(Input_OperationsFingerprintSyncStatusBoolExp) then,
  ) = _CopyWithImpl_Input_OperationsFingerprintSyncStatusBoolExp;

  factory CopyWith_Input_OperationsFingerprintSyncStatusBoolExp.stub(TRes res) =
      _CopyWithStubImpl_Input_OperationsFingerprintSyncStatusBoolExp;

  TRes call({
    List<Input_OperationsFingerprintSyncStatusBoolExp>? $_and,
    Input_OperationsFingerprintSyncStatusBoolExp? $_not,
    List<Input_OperationsFingerprintSyncStatusBoolExp>? $_or,
    Input_TimestamptzComparisonExp? lastSyncedAt,
  });
  TRes $_and(
    Iterable<Input_OperationsFingerprintSyncStatusBoolExp>? Function(
      Iterable<
        CopyWith_Input_OperationsFingerprintSyncStatusBoolExp<
          Input_OperationsFingerprintSyncStatusBoolExp
        >
      >?,
    )
    _fn,
  );
  CopyWith_Input_OperationsFingerprintSyncStatusBoolExp<TRes> get $_not;
  TRes $_or(
    Iterable<Input_OperationsFingerprintSyncStatusBoolExp>? Function(
      Iterable<
        CopyWith_Input_OperationsFingerprintSyncStatusBoolExp<
          Input_OperationsFingerprintSyncStatusBoolExp
        >
      >?,
    )
    _fn,
  );
  CopyWith_Input_TimestamptzComparisonExp<TRes> get lastSyncedAt;
}

class _CopyWithImpl_Input_OperationsFingerprintSyncStatusBoolExp<TRes>
    implements CopyWith_Input_OperationsFingerprintSyncStatusBoolExp<TRes> {
  _CopyWithImpl_Input_OperationsFingerprintSyncStatusBoolExp(
    this._instance,
    this._then,
  );

  final Input_OperationsFingerprintSyncStatusBoolExp _instance;

  final TRes Function(Input_OperationsFingerprintSyncStatusBoolExp) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? $_and = _undefined,
    Object? $_not = _undefined,
    Object? $_or = _undefined,
    Object? lastSyncedAt = _undefined,
  }) => _then(
    Input_OperationsFingerprintSyncStatusBoolExp._({
      ..._instance._$data,
      if ($_and != _undefined)
        '_and': ($_and as List<Input_OperationsFingerprintSyncStatusBoolExp>?),
      if ($_not != _undefined)
        '_not': ($_not as Input_OperationsFingerprintSyncStatusBoolExp?),
      if ($_or != _undefined)
        '_or': ($_or as List<Input_OperationsFingerprintSyncStatusBoolExp>?),
      if (lastSyncedAt != _undefined)
        'lastSyncedAt': (lastSyncedAt as Input_TimestamptzComparisonExp?),
    }),
  );

  TRes $_and(
    Iterable<Input_OperationsFingerprintSyncStatusBoolExp>? Function(
      Iterable<
        CopyWith_Input_OperationsFingerprintSyncStatusBoolExp<
          Input_OperationsFingerprintSyncStatusBoolExp
        >
      >?,
    )
    _fn,
  ) => call(
    $_and: _fn(
      _instance.$_and?.map(
        (e) =>
            CopyWith_Input_OperationsFingerprintSyncStatusBoolExp(e, (i) => i),
      ),
    )?.toList(),
  );

  CopyWith_Input_OperationsFingerprintSyncStatusBoolExp<TRes> get $_not {
    final local$$_not = _instance.$_not;
    return local$$_not == null
        ? CopyWith_Input_OperationsFingerprintSyncStatusBoolExp.stub(
            _then(_instance),
          )
        : CopyWith_Input_OperationsFingerprintSyncStatusBoolExp(
            local$$_not,
            (e) => call($_not: e),
          );
  }

  TRes $_or(
    Iterable<Input_OperationsFingerprintSyncStatusBoolExp>? Function(
      Iterable<
        CopyWith_Input_OperationsFingerprintSyncStatusBoolExp<
          Input_OperationsFingerprintSyncStatusBoolExp
        >
      >?,
    )
    _fn,
  ) => call(
    $_or: _fn(
      _instance.$_or?.map(
        (e) =>
            CopyWith_Input_OperationsFingerprintSyncStatusBoolExp(e, (i) => i),
      ),
    )?.toList(),
  );

  CopyWith_Input_TimestamptzComparisonExp<TRes> get lastSyncedAt {
    final local$lastSyncedAt = _instance.lastSyncedAt;
    return local$lastSyncedAt == null
        ? CopyWith_Input_TimestamptzComparisonExp.stub(_then(_instance))
        : CopyWith_Input_TimestamptzComparisonExp(
            local$lastSyncedAt,
            (e) => call(lastSyncedAt: e),
          );
  }
}

class _CopyWithStubImpl_Input_OperationsFingerprintSyncStatusBoolExp<TRes>
    implements CopyWith_Input_OperationsFingerprintSyncStatusBoolExp<TRes> {
  _CopyWithStubImpl_Input_OperationsFingerprintSyncStatusBoolExp(this._res);

  TRes _res;

  call({
    List<Input_OperationsFingerprintSyncStatusBoolExp>? $_and,
    Input_OperationsFingerprintSyncStatusBoolExp? $_not,
    List<Input_OperationsFingerprintSyncStatusBoolExp>? $_or,
    Input_TimestamptzComparisonExp? lastSyncedAt,
  }) => _res;

  $_and(_fn) => _res;

  CopyWith_Input_OperationsFingerprintSyncStatusBoolExp<TRes> get $_not =>
      CopyWith_Input_OperationsFingerprintSyncStatusBoolExp.stub(_res);

  $_or(_fn) => _res;

  CopyWith_Input_TimestamptzComparisonExp<TRes> get lastSyncedAt =>
      CopyWith_Input_TimestamptzComparisonExp.stub(_res);
}

class Input_OperationsFingerprintSyncStatusOrderBy {
  factory Input_OperationsFingerprintSyncStatusOrderBy({
    Enum_OrderBy? lastSyncedAt,
  }) => Input_OperationsFingerprintSyncStatusOrderBy._({
    if (lastSyncedAt != null) r'lastSyncedAt': lastSyncedAt,
  });

  Input_OperationsFingerprintSyncStatusOrderBy._(this._$data);

  factory Input_OperationsFingerprintSyncStatusOrderBy.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('lastSyncedAt')) {
      final l$lastSyncedAt = data['lastSyncedAt'];
      result$data['lastSyncedAt'] = l$lastSyncedAt == null
          ? null
          : fromJson_Enum_OrderBy((l$lastSyncedAt as String));
    }
    return Input_OperationsFingerprintSyncStatusOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OrderBy? get lastSyncedAt => (_$data['lastSyncedAt'] as Enum_OrderBy?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('lastSyncedAt')) {
      final l$lastSyncedAt = lastSyncedAt;
      result$data['lastSyncedAt'] = l$lastSyncedAt == null
          ? null
          : toJson_Enum_OrderBy(l$lastSyncedAt);
    }
    return result$data;
  }

  CopyWith_Input_OperationsFingerprintSyncStatusOrderBy<
    Input_OperationsFingerprintSyncStatusOrderBy
  >
  get copyWith =>
      CopyWith_Input_OperationsFingerprintSyncStatusOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_OperationsFingerprintSyncStatusOrderBy ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$lastSyncedAt = lastSyncedAt;
    final lOther$lastSyncedAt = other.lastSyncedAt;
    if (_$data.containsKey('lastSyncedAt') !=
        other._$data.containsKey('lastSyncedAt')) {
      return false;
    }
    if (l$lastSyncedAt != lOther$lastSyncedAt) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$lastSyncedAt = lastSyncedAt;
    return Object.hashAll([
      _$data.containsKey('lastSyncedAt') ? l$lastSyncedAt : const {},
    ]);
  }
}

abstract class CopyWith_Input_OperationsFingerprintSyncStatusOrderBy<TRes> {
  factory CopyWith_Input_OperationsFingerprintSyncStatusOrderBy(
    Input_OperationsFingerprintSyncStatusOrderBy instance,
    TRes Function(Input_OperationsFingerprintSyncStatusOrderBy) then,
  ) = _CopyWithImpl_Input_OperationsFingerprintSyncStatusOrderBy;

  factory CopyWith_Input_OperationsFingerprintSyncStatusOrderBy.stub(TRes res) =
      _CopyWithStubImpl_Input_OperationsFingerprintSyncStatusOrderBy;

  TRes call({Enum_OrderBy? lastSyncedAt});
}

class _CopyWithImpl_Input_OperationsFingerprintSyncStatusOrderBy<TRes>
    implements CopyWith_Input_OperationsFingerprintSyncStatusOrderBy<TRes> {
  _CopyWithImpl_Input_OperationsFingerprintSyncStatusOrderBy(
    this._instance,
    this._then,
  );

  final Input_OperationsFingerprintSyncStatusOrderBy _instance;

  final TRes Function(Input_OperationsFingerprintSyncStatusOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? lastSyncedAt = _undefined}) => _then(
    Input_OperationsFingerprintSyncStatusOrderBy._({
      ..._instance._$data,
      if (lastSyncedAt != _undefined)
        'lastSyncedAt': (lastSyncedAt as Enum_OrderBy?),
    }),
  );
}

class _CopyWithStubImpl_Input_OperationsFingerprintSyncStatusOrderBy<TRes>
    implements CopyWith_Input_OperationsFingerprintSyncStatusOrderBy<TRes> {
  _CopyWithStubImpl_Input_OperationsFingerprintSyncStatusOrderBy(this._res);

  TRes _res;

  call({Enum_OrderBy? lastSyncedAt}) => _res;
}

class Input_OperationsFingerprintSyncStatusStreamCursorInput {
  factory Input_OperationsFingerprintSyncStatusStreamCursorInput({
    required Input_OperationsFingerprintSyncStatusStreamCursorValueInput
    initialValue,
    Enum_CursorOrdering? ordering,
  }) => Input_OperationsFingerprintSyncStatusStreamCursorInput._({
    r'initialValue': initialValue,
    if (ordering != null) r'ordering': ordering,
  });

  Input_OperationsFingerprintSyncStatusStreamCursorInput._(this._$data);

  factory Input_OperationsFingerprintSyncStatusStreamCursorInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$initialValue = data['initialValue'];
    result$data['initialValue'] =
        Input_OperationsFingerprintSyncStatusStreamCursorValueInput.fromJson(
          (l$initialValue as Map<String, dynamic>),
        );
    if (data.containsKey('ordering')) {
      final l$ordering = data['ordering'];
      result$data['ordering'] = l$ordering == null
          ? null
          : fromJson_Enum_CursorOrdering((l$ordering as String));
    }
    return Input_OperationsFingerprintSyncStatusStreamCursorInput._(
      result$data,
    );
  }

  Map<String, dynamic> _$data;

  Input_OperationsFingerprintSyncStatusStreamCursorValueInput
  get initialValue =>
      (_$data['initialValue']
          as Input_OperationsFingerprintSyncStatusStreamCursorValueInput);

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

  CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorInput<
    Input_OperationsFingerprintSyncStatusStreamCursorInput
  >
  get copyWith =>
      CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorInput(
        this,
        (i) => i,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_OperationsFingerprintSyncStatusStreamCursorInput ||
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

abstract class CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorInput<
  TRes
> {
  factory CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorInput(
    Input_OperationsFingerprintSyncStatusStreamCursorInput instance,
    TRes Function(Input_OperationsFingerprintSyncStatusStreamCursorInput) then,
  ) = _CopyWithImpl_Input_OperationsFingerprintSyncStatusStreamCursorInput;

  factory CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorInput.stub(
    TRes res,
  ) = _CopyWithStubImpl_Input_OperationsFingerprintSyncStatusStreamCursorInput;

  TRes call({
    Input_OperationsFingerprintSyncStatusStreamCursorValueInput? initialValue,
    Enum_CursorOrdering? ordering,
  });
  CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorValueInput<TRes>
  get initialValue;
}

class _CopyWithImpl_Input_OperationsFingerprintSyncStatusStreamCursorInput<TRes>
    implements
        CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorInput<TRes> {
  _CopyWithImpl_Input_OperationsFingerprintSyncStatusStreamCursorInput(
    this._instance,
    this._then,
  );

  final Input_OperationsFingerprintSyncStatusStreamCursorInput _instance;

  final TRes Function(Input_OperationsFingerprintSyncStatusStreamCursorInput)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? initialValue = _undefined,
    Object? ordering = _undefined,
  }) => _then(
    Input_OperationsFingerprintSyncStatusStreamCursorInput._({
      ..._instance._$data,
      if (initialValue != _undefined && initialValue != null)
        'initialValue':
            (initialValue
                as Input_OperationsFingerprintSyncStatusStreamCursorValueInput),
      if (ordering != _undefined)
        'ordering': (ordering as Enum_CursorOrdering?),
    }),
  );

  CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorValueInput<TRes>
  get initialValue {
    final local$initialValue = _instance.initialValue;
    return CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorValueInput(
      local$initialValue,
      (e) => call(initialValue: e),
    );
  }
}

class _CopyWithStubImpl_Input_OperationsFingerprintSyncStatusStreamCursorInput<
  TRes
>
    implements
        CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorInput<TRes> {
  _CopyWithStubImpl_Input_OperationsFingerprintSyncStatusStreamCursorInput(
    this._res,
  );

  TRes _res;

  call({
    Input_OperationsFingerprintSyncStatusStreamCursorValueInput? initialValue,
    Enum_CursorOrdering? ordering,
  }) => _res;

  CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorValueInput<TRes>
  get initialValue =>
      CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorValueInput.stub(
        _res,
      );
}

class Input_OperationsFingerprintSyncStatusStreamCursorValueInput {
  factory Input_OperationsFingerprintSyncStatusStreamCursorValueInput({
    DateTime? lastSyncedAt,
  }) => Input_OperationsFingerprintSyncStatusStreamCursorValueInput._({
    if (lastSyncedAt != null) r'lastSyncedAt': lastSyncedAt,
  });

  Input_OperationsFingerprintSyncStatusStreamCursorValueInput._(this._$data);

  factory Input_OperationsFingerprintSyncStatusStreamCursorValueInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('lastSyncedAt')) {
      final l$lastSyncedAt = data['lastSyncedAt'];
      result$data['lastSyncedAt'] = l$lastSyncedAt == null
          ? null
          : tstzFromString(l$lastSyncedAt);
    }
    return Input_OperationsFingerprintSyncStatusStreamCursorValueInput._(
      result$data,
    );
  }

  Map<String, dynamic> _$data;

  DateTime? get lastSyncedAt => (_$data['lastSyncedAt'] as DateTime?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('lastSyncedAt')) {
      final l$lastSyncedAt = lastSyncedAt;
      result$data['lastSyncedAt'] = l$lastSyncedAt == null
          ? null
          : tstzToString(l$lastSyncedAt);
    }
    return result$data;
  }

  CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorValueInput<
    Input_OperationsFingerprintSyncStatusStreamCursorValueInput
  >
  get copyWith =>
      CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorValueInput(
        this,
        (i) => i,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_OperationsFingerprintSyncStatusStreamCursorValueInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$lastSyncedAt = lastSyncedAt;
    final lOther$lastSyncedAt = other.lastSyncedAt;
    if (_$data.containsKey('lastSyncedAt') !=
        other._$data.containsKey('lastSyncedAt')) {
      return false;
    }
    if (l$lastSyncedAt != lOther$lastSyncedAt) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$lastSyncedAt = lastSyncedAt;
    return Object.hashAll([
      _$data.containsKey('lastSyncedAt') ? l$lastSyncedAt : const {},
    ]);
  }
}

abstract class CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorValueInput<
  TRes
> {
  factory CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorValueInput(
    Input_OperationsFingerprintSyncStatusStreamCursorValueInput instance,
    TRes Function(Input_OperationsFingerprintSyncStatusStreamCursorValueInput)
    then,
  ) = _CopyWithImpl_Input_OperationsFingerprintSyncStatusStreamCursorValueInput;

  factory CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorValueInput.stub(
    TRes res,
  ) = _CopyWithStubImpl_Input_OperationsFingerprintSyncStatusStreamCursorValueInput;

  TRes call({DateTime? lastSyncedAt});
}

class _CopyWithImpl_Input_OperationsFingerprintSyncStatusStreamCursorValueInput<
  TRes
>
    implements
        CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorValueInput<
          TRes
        > {
  _CopyWithImpl_Input_OperationsFingerprintSyncStatusStreamCursorValueInput(
    this._instance,
    this._then,
  );

  final Input_OperationsFingerprintSyncStatusStreamCursorValueInput _instance;

  final TRes Function(
    Input_OperationsFingerprintSyncStatusStreamCursorValueInput,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? lastSyncedAt = _undefined}) => _then(
    Input_OperationsFingerprintSyncStatusStreamCursorValueInput._({
      ..._instance._$data,
      if (lastSyncedAt != _undefined)
        'lastSyncedAt': (lastSyncedAt as DateTime?),
    }),
  );
}

class _CopyWithStubImpl_Input_OperationsFingerprintSyncStatusStreamCursorValueInput<
  TRes
>
    implements
        CopyWith_Input_OperationsFingerprintSyncStatusStreamCursorValueInput<
          TRes
        > {
  _CopyWithStubImpl_Input_OperationsFingerprintSyncStatusStreamCursorValueInput(
    this._res,
  );

  TRes _res;

  call({DateTime? lastSyncedAt}) => _res;
}

class Input_OperationsScreenCaptureAttemptsBoolExp {
  factory Input_OperationsScreenCaptureAttemptsBoolExp({
    List<Input_OperationsScreenCaptureAttemptsBoolExp>? $_and,
    Input_OperationsScreenCaptureAttemptsBoolExp? $_not,
    List<Input_OperationsScreenCaptureAttemptsBoolExp>? $_or,
  }) => Input_OperationsScreenCaptureAttemptsBoolExp._({
    if ($_and != null) r'_and': $_and,
    if ($_not != null) r'_not': $_not,
    if ($_or != null) r'_or': $_or,
  });

  Input_OperationsScreenCaptureAttemptsBoolExp._(this._$data);

  factory Input_OperationsScreenCaptureAttemptsBoolExp.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('_and')) {
      final l$$_and = data['_and'];
      result$data['_and'] = (l$$_and as List<dynamic>?)
          ?.map(
            (e) => Input_OperationsScreenCaptureAttemptsBoolExp.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('_not')) {
      final l$$_not = data['_not'];
      result$data['_not'] = l$$_not == null
          ? null
          : Input_OperationsScreenCaptureAttemptsBoolExp.fromJson(
              (l$$_not as Map<String, dynamic>),
            );
    }
    if (data.containsKey('_or')) {
      final l$$_or = data['_or'];
      result$data['_or'] = (l$$_or as List<dynamic>?)
          ?.map(
            (e) => Input_OperationsScreenCaptureAttemptsBoolExp.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    return Input_OperationsScreenCaptureAttemptsBoolExp._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_OperationsScreenCaptureAttemptsBoolExp>? get $_and =>
      (_$data['_and'] as List<Input_OperationsScreenCaptureAttemptsBoolExp>?);

  Input_OperationsScreenCaptureAttemptsBoolExp? get $_not =>
      (_$data['_not'] as Input_OperationsScreenCaptureAttemptsBoolExp?);

  List<Input_OperationsScreenCaptureAttemptsBoolExp>? get $_or =>
      (_$data['_or'] as List<Input_OperationsScreenCaptureAttemptsBoolExp>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('_and')) {
      final l$$_and = $_and;
      result$data['_and'] = l$$_and?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('_not')) {
      final l$$_not = $_not;
      result$data['_not'] = l$$_not?.toJson();
    }
    if (_$data.containsKey('_or')) {
      final l$$_or = $_or;
      result$data['_or'] = l$$_or?.map((e) => e.toJson()).toList();
    }
    return result$data;
  }

  CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<
    Input_OperationsScreenCaptureAttemptsBoolExp
  >
  get copyWith =>
      CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_OperationsScreenCaptureAttemptsBoolExp ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$$_and = $_and;
    final lOther$$_and = other.$_and;
    if (_$data.containsKey('_and') != other._$data.containsKey('_and')) {
      return false;
    }
    if (l$$_and != null && lOther$$_and != null) {
      if (l$$_and.length != lOther$$_and.length) {
        return false;
      }
      for (int i = 0; i < l$$_and.length; i++) {
        final l$$_and$entry = l$$_and[i];
        final lOther$$_and$entry = lOther$$_and[i];
        if (l$$_and$entry != lOther$$_and$entry) {
          return false;
        }
      }
    } else if (l$$_and != lOther$$_and) {
      return false;
    }
    final l$$_not = $_not;
    final lOther$$_not = other.$_not;
    if (_$data.containsKey('_not') != other._$data.containsKey('_not')) {
      return false;
    }
    if (l$$_not != lOther$$_not) {
      return false;
    }
    final l$$_or = $_or;
    final lOther$$_or = other.$_or;
    if (_$data.containsKey('_or') != other._$data.containsKey('_or')) {
      return false;
    }
    if (l$$_or != null && lOther$$_or != null) {
      if (l$$_or.length != lOther$$_or.length) {
        return false;
      }
      for (int i = 0; i < l$$_or.length; i++) {
        final l$$_or$entry = l$$_or[i];
        final lOther$$_or$entry = lOther$$_or[i];
        if (l$$_or$entry != lOther$$_or$entry) {
          return false;
        }
      }
    } else if (l$$_or != lOther$$_or) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$$_and = $_and;
    final l$$_not = $_not;
    final l$$_or = $_or;
    return Object.hashAll([
      _$data.containsKey('_and')
          ? l$$_and == null
                ? null
                : Object.hashAll(l$$_and.map((v) => v))
          : const {},
      _$data.containsKey('_not') ? l$$_not : const {},
      _$data.containsKey('_or')
          ? l$$_or == null
                ? null
                : Object.hashAll(l$$_or.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<TRes> {
  factory CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp(
    Input_OperationsScreenCaptureAttemptsBoolExp instance,
    TRes Function(Input_OperationsScreenCaptureAttemptsBoolExp) then,
  ) = _CopyWithImpl_Input_OperationsScreenCaptureAttemptsBoolExp;

  factory CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp.stub(TRes res) =
      _CopyWithStubImpl_Input_OperationsScreenCaptureAttemptsBoolExp;

  TRes call({
    List<Input_OperationsScreenCaptureAttemptsBoolExp>? $_and,
    Input_OperationsScreenCaptureAttemptsBoolExp? $_not,
    List<Input_OperationsScreenCaptureAttemptsBoolExp>? $_or,
  });
  TRes $_and(
    Iterable<Input_OperationsScreenCaptureAttemptsBoolExp>? Function(
      Iterable<
        CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<
          Input_OperationsScreenCaptureAttemptsBoolExp
        >
      >?,
    )
    _fn,
  );
  CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<TRes> get $_not;
  TRes $_or(
    Iterable<Input_OperationsScreenCaptureAttemptsBoolExp>? Function(
      Iterable<
        CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<
          Input_OperationsScreenCaptureAttemptsBoolExp
        >
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl_Input_OperationsScreenCaptureAttemptsBoolExp<TRes>
    implements CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<TRes> {
  _CopyWithImpl_Input_OperationsScreenCaptureAttemptsBoolExp(
    this._instance,
    this._then,
  );

  final Input_OperationsScreenCaptureAttemptsBoolExp _instance;

  final TRes Function(Input_OperationsScreenCaptureAttemptsBoolExp) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? $_and = _undefined,
    Object? $_not = _undefined,
    Object? $_or = _undefined,
  }) => _then(
    Input_OperationsScreenCaptureAttemptsBoolExp._({
      ..._instance._$data,
      if ($_and != _undefined)
        '_and': ($_and as List<Input_OperationsScreenCaptureAttemptsBoolExp>?),
      if ($_not != _undefined)
        '_not': ($_not as Input_OperationsScreenCaptureAttemptsBoolExp?),
      if ($_or != _undefined)
        '_or': ($_or as List<Input_OperationsScreenCaptureAttemptsBoolExp>?),
    }),
  );

  TRes $_and(
    Iterable<Input_OperationsScreenCaptureAttemptsBoolExp>? Function(
      Iterable<
        CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<
          Input_OperationsScreenCaptureAttemptsBoolExp
        >
      >?,
    )
    _fn,
  ) => call(
    $_and: _fn(
      _instance.$_and?.map(
        (e) =>
            CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp(e, (i) => i),
      ),
    )?.toList(),
  );

  CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<TRes> get $_not {
    final local$$_not = _instance.$_not;
    return local$$_not == null
        ? CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp.stub(
            _then(_instance),
          )
        : CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp(
            local$$_not,
            (e) => call($_not: e),
          );
  }

  TRes $_or(
    Iterable<Input_OperationsScreenCaptureAttemptsBoolExp>? Function(
      Iterable<
        CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<
          Input_OperationsScreenCaptureAttemptsBoolExp
        >
      >?,
    )
    _fn,
  ) => call(
    $_or: _fn(
      _instance.$_or?.map(
        (e) =>
            CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp(e, (i) => i),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl_Input_OperationsScreenCaptureAttemptsBoolExp<TRes>
    implements CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<TRes> {
  _CopyWithStubImpl_Input_OperationsScreenCaptureAttemptsBoolExp(this._res);

  TRes _res;

  call({
    List<Input_OperationsScreenCaptureAttemptsBoolExp>? $_and,
    Input_OperationsScreenCaptureAttemptsBoolExp? $_not,
    List<Input_OperationsScreenCaptureAttemptsBoolExp>? $_or,
  }) => _res;

  $_and(_fn) => _res;

  CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<TRes> get $_not =>
      CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp.stub(_res);

  $_or(_fn) => _res;
}

class Input_OperationsScreenCaptureAttemptsInsertInput {
  factory Input_OperationsScreenCaptureAttemptsInsertInput({
    String? captureKind,
  }) => Input_OperationsScreenCaptureAttemptsInsertInput._({
    if (captureKind != null) r'captureKind': captureKind,
  });

  Input_OperationsScreenCaptureAttemptsInsertInput._(this._$data);

  factory Input_OperationsScreenCaptureAttemptsInsertInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('captureKind')) {
      final l$captureKind = data['captureKind'];
      result$data['captureKind'] = (l$captureKind as String?);
    }
    return Input_OperationsScreenCaptureAttemptsInsertInput._(result$data);
  }

  Map<String, dynamic> _$data;

  String? get captureKind => (_$data['captureKind'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('captureKind')) {
      final l$captureKind = captureKind;
      result$data['captureKind'] = l$captureKind;
    }
    return result$data;
  }

  CopyWith_Input_OperationsScreenCaptureAttemptsInsertInput<
    Input_OperationsScreenCaptureAttemptsInsertInput
  >
  get copyWith =>
      CopyWith_Input_OperationsScreenCaptureAttemptsInsertInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_OperationsScreenCaptureAttemptsInsertInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$captureKind = captureKind;
    final lOther$captureKind = other.captureKind;
    if (_$data.containsKey('captureKind') !=
        other._$data.containsKey('captureKind')) {
      return false;
    }
    if (l$captureKind != lOther$captureKind) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$captureKind = captureKind;
    return Object.hashAll([
      _$data.containsKey('captureKind') ? l$captureKind : const {},
    ]);
  }
}

abstract class CopyWith_Input_OperationsScreenCaptureAttemptsInsertInput<TRes> {
  factory CopyWith_Input_OperationsScreenCaptureAttemptsInsertInput(
    Input_OperationsScreenCaptureAttemptsInsertInput instance,
    TRes Function(Input_OperationsScreenCaptureAttemptsInsertInput) then,
  ) = _CopyWithImpl_Input_OperationsScreenCaptureAttemptsInsertInput;

  factory CopyWith_Input_OperationsScreenCaptureAttemptsInsertInput.stub(
    TRes res,
  ) = _CopyWithStubImpl_Input_OperationsScreenCaptureAttemptsInsertInput;

  TRes call({String? captureKind});
}

class _CopyWithImpl_Input_OperationsScreenCaptureAttemptsInsertInput<TRes>
    implements CopyWith_Input_OperationsScreenCaptureAttemptsInsertInput<TRes> {
  _CopyWithImpl_Input_OperationsScreenCaptureAttemptsInsertInput(
    this._instance,
    this._then,
  );

  final Input_OperationsScreenCaptureAttemptsInsertInput _instance;

  final TRes Function(Input_OperationsScreenCaptureAttemptsInsertInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? captureKind = _undefined}) => _then(
    Input_OperationsScreenCaptureAttemptsInsertInput._({
      ..._instance._$data,
      if (captureKind != _undefined) 'captureKind': (captureKind as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_OperationsScreenCaptureAttemptsInsertInput<TRes>
    implements CopyWith_Input_OperationsScreenCaptureAttemptsInsertInput<TRes> {
  _CopyWithStubImpl_Input_OperationsScreenCaptureAttemptsInsertInput(this._res);

  TRes _res;

  call({String? captureKind}) => _res;
}

class Input_OperationsScreenCaptureAttemptsOnConflict {
  factory Input_OperationsScreenCaptureAttemptsOnConflict({
    required Enum_OperationsScreenCaptureAttemptsConstraint constraint,
    List<Enum_OperationsScreenCaptureAttemptsUpdateColumn>? updateColumns,
    Input_OperationsScreenCaptureAttemptsBoolExp? where,
  }) => Input_OperationsScreenCaptureAttemptsOnConflict._({
    r'constraint': constraint,
    if (updateColumns != null) r'updateColumns': updateColumns,
    if (where != null) r'where': where,
  });

  Input_OperationsScreenCaptureAttemptsOnConflict._(this._$data);

  factory Input_OperationsScreenCaptureAttemptsOnConflict.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$constraint = data['constraint'];
    result$data['constraint'] =
        fromJson_Enum_OperationsScreenCaptureAttemptsConstraint(
          (l$constraint as String),
        );
    if (data.containsKey('updateColumns')) {
      final l$updateColumns = data['updateColumns'];
      result$data['updateColumns'] = (l$updateColumns as List<dynamic>)
          .map(
            (e) => fromJson_Enum_OperationsScreenCaptureAttemptsUpdateColumn(
              (e as String),
            ),
          )
          .toList();
    }
    if (data.containsKey('where')) {
      final l$where = data['where'];
      result$data['where'] = l$where == null
          ? null
          : Input_OperationsScreenCaptureAttemptsBoolExp.fromJson(
              (l$where as Map<String, dynamic>),
            );
    }
    return Input_OperationsScreenCaptureAttemptsOnConflict._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OperationsScreenCaptureAttemptsConstraint get constraint =>
      (_$data['constraint'] as Enum_OperationsScreenCaptureAttemptsConstraint);

  List<Enum_OperationsScreenCaptureAttemptsUpdateColumn>? get updateColumns =>
      (_$data['updateColumns']
          as List<Enum_OperationsScreenCaptureAttemptsUpdateColumn>?);

  Input_OperationsScreenCaptureAttemptsBoolExp? get where =>
      (_$data['where'] as Input_OperationsScreenCaptureAttemptsBoolExp?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$constraint = constraint;
    result$data['constraint'] =
        toJson_Enum_OperationsScreenCaptureAttemptsConstraint(l$constraint);
    if (_$data.containsKey('updateColumns')) {
      final l$updateColumns = updateColumns;
      result$data['updateColumns'] =
          (l$updateColumns
                  as List<Enum_OperationsScreenCaptureAttemptsUpdateColumn>)
              .map(
                (e) =>
                    toJson_Enum_OperationsScreenCaptureAttemptsUpdateColumn(e),
              )
              .toList();
    }
    if (_$data.containsKey('where')) {
      final l$where = where;
      result$data['where'] = l$where?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_OperationsScreenCaptureAttemptsOnConflict<
    Input_OperationsScreenCaptureAttemptsOnConflict
  >
  get copyWith =>
      CopyWith_Input_OperationsScreenCaptureAttemptsOnConflict(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_OperationsScreenCaptureAttemptsOnConflict ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$constraint = constraint;
    final lOther$constraint = other.constraint;
    if (l$constraint != lOther$constraint) {
      return false;
    }
    final l$updateColumns = updateColumns;
    final lOther$updateColumns = other.updateColumns;
    if (_$data.containsKey('updateColumns') !=
        other._$data.containsKey('updateColumns')) {
      return false;
    }
    if (l$updateColumns != null && lOther$updateColumns != null) {
      if (l$updateColumns.length != lOther$updateColumns.length) {
        return false;
      }
      for (int i = 0; i < l$updateColumns.length; i++) {
        final l$updateColumns$entry = l$updateColumns[i];
        final lOther$updateColumns$entry = lOther$updateColumns[i];
        if (l$updateColumns$entry != lOther$updateColumns$entry) {
          return false;
        }
      }
    } else if (l$updateColumns != lOther$updateColumns) {
      return false;
    }
    final l$where = where;
    final lOther$where = other.where;
    if (_$data.containsKey('where') != other._$data.containsKey('where')) {
      return false;
    }
    if (l$where != lOther$where) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$constraint = constraint;
    final l$updateColumns = updateColumns;
    final l$where = where;
    return Object.hashAll([
      l$constraint,
      _$data.containsKey('updateColumns')
          ? l$updateColumns == null
                ? null
                : Object.hashAll(l$updateColumns.map((v) => v))
          : const {},
      _$data.containsKey('where') ? l$where : const {},
    ]);
  }
}

abstract class CopyWith_Input_OperationsScreenCaptureAttemptsOnConflict<TRes> {
  factory CopyWith_Input_OperationsScreenCaptureAttemptsOnConflict(
    Input_OperationsScreenCaptureAttemptsOnConflict instance,
    TRes Function(Input_OperationsScreenCaptureAttemptsOnConflict) then,
  ) = _CopyWithImpl_Input_OperationsScreenCaptureAttemptsOnConflict;

  factory CopyWith_Input_OperationsScreenCaptureAttemptsOnConflict.stub(
    TRes res,
  ) = _CopyWithStubImpl_Input_OperationsScreenCaptureAttemptsOnConflict;

  TRes call({
    Enum_OperationsScreenCaptureAttemptsConstraint? constraint,
    List<Enum_OperationsScreenCaptureAttemptsUpdateColumn>? updateColumns,
    Input_OperationsScreenCaptureAttemptsBoolExp? where,
  });
  CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<TRes> get where;
}

class _CopyWithImpl_Input_OperationsScreenCaptureAttemptsOnConflict<TRes>
    implements CopyWith_Input_OperationsScreenCaptureAttemptsOnConflict<TRes> {
  _CopyWithImpl_Input_OperationsScreenCaptureAttemptsOnConflict(
    this._instance,
    this._then,
  );

  final Input_OperationsScreenCaptureAttemptsOnConflict _instance;

  final TRes Function(Input_OperationsScreenCaptureAttemptsOnConflict) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? constraint = _undefined,
    Object? updateColumns = _undefined,
    Object? where = _undefined,
  }) => _then(
    Input_OperationsScreenCaptureAttemptsOnConflict._({
      ..._instance._$data,
      if (constraint != _undefined && constraint != null)
        'constraint':
            (constraint as Enum_OperationsScreenCaptureAttemptsConstraint),
      if (updateColumns != _undefined && updateColumns != null)
        'updateColumns':
            (updateColumns
                as List<Enum_OperationsScreenCaptureAttemptsUpdateColumn>),
      if (where != _undefined)
        'where': (where as Input_OperationsScreenCaptureAttemptsBoolExp?),
    }),
  );

  CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<TRes> get where {
    final local$where = _instance.where;
    return local$where == null
        ? CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp.stub(
            _then(_instance),
          )
        : CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp(
            local$where,
            (e) => call(where: e),
          );
  }
}

class _CopyWithStubImpl_Input_OperationsScreenCaptureAttemptsOnConflict<TRes>
    implements CopyWith_Input_OperationsScreenCaptureAttemptsOnConflict<TRes> {
  _CopyWithStubImpl_Input_OperationsScreenCaptureAttemptsOnConflict(this._res);

  TRes _res;

  call({
    Enum_OperationsScreenCaptureAttemptsConstraint? constraint,
    List<Enum_OperationsScreenCaptureAttemptsUpdateColumn>? updateColumns,
    Input_OperationsScreenCaptureAttemptsBoolExp? where,
  }) => _res;

  CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp<TRes> get where =>
      CopyWith_Input_OperationsScreenCaptureAttemptsBoolExp.stub(_res);
}

class Input_PersonStatesBoolExp {
  factory Input_PersonStatesBoolExp({
    List<Input_PersonStatesBoolExp>? $_and,
    Input_PersonStatesBoolExp? $_not,
    List<Input_PersonStatesBoolExp>? $_or,
    Input_BigintComparisonExp? color,
    Input_UuidComparisonExp? id,
    Input_StringComparisonExp? name,
    Input_PersonsBoolExp? persons,
    Input_PersonsAggregateBoolExp? personsAggregate,
  }) => Input_PersonStatesBoolExp._({
    if ($_and != null) r'_and': $_and,
    if ($_not != null) r'_not': $_not,
    if ($_or != null) r'_or': $_or,
    if (color != null) r'color': color,
    if (id != null) r'id': id,
    if (name != null) r'name': name,
    if (persons != null) r'persons': persons,
    if (personsAggregate != null) r'personsAggregate': personsAggregate,
  });

  Input_PersonStatesBoolExp._(this._$data);

  factory Input_PersonStatesBoolExp.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('_and')) {
      final l$$_and = data['_and'];
      result$data['_and'] = (l$$_and as List<dynamic>?)
          ?.map(
            (e) =>
                Input_PersonStatesBoolExp.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
    }
    if (data.containsKey('_not')) {
      final l$$_not = data['_not'];
      result$data['_not'] = l$$_not == null
          ? null
          : Input_PersonStatesBoolExp.fromJson(
              (l$$_not as Map<String, dynamic>),
            );
    }
    if (data.containsKey('_or')) {
      final l$$_or = data['_or'];
      result$data['_or'] = (l$$_or as List<dynamic>?)
          ?.map(
            (e) =>
                Input_PersonStatesBoolExp.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = l$color == null
          ? null
          : Input_BigintComparisonExp.fromJson(
              (l$color as Map<String, dynamic>),
            );
    }
    if (data.containsKey('id')) {
      final l$id = data['id'];
      result$data['id'] = l$id == null
          ? null
          : Input_UuidComparisonExp.fromJson((l$id as Map<String, dynamic>));
    }
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = l$name == null
          ? null
          : Input_StringComparisonExp.fromJson(
              (l$name as Map<String, dynamic>),
            );
    }
    if (data.containsKey('persons')) {
      final l$persons = data['persons'];
      result$data['persons'] = l$persons == null
          ? null
          : Input_PersonsBoolExp.fromJson((l$persons as Map<String, dynamic>));
    }
    if (data.containsKey('personsAggregate')) {
      final l$personsAggregate = data['personsAggregate'];
      result$data['personsAggregate'] = l$personsAggregate == null
          ? null
          : Input_PersonsAggregateBoolExp.fromJson(
              (l$personsAggregate as Map<String, dynamic>),
            );
    }
    return Input_PersonStatesBoolExp._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_PersonStatesBoolExp>? get $_and =>
      (_$data['_and'] as List<Input_PersonStatesBoolExp>?);

  Input_PersonStatesBoolExp? get $_not =>
      (_$data['_not'] as Input_PersonStatesBoolExp?);

  List<Input_PersonStatesBoolExp>? get $_or =>
      (_$data['_or'] as List<Input_PersonStatesBoolExp>?);

  Input_BigintComparisonExp? get color =>
      (_$data['color'] as Input_BigintComparisonExp?);

  Input_UuidComparisonExp? get id => (_$data['id'] as Input_UuidComparisonExp?);

  Input_StringComparisonExp? get name =>
      (_$data['name'] as Input_StringComparisonExp?);

  Input_PersonsBoolExp? get persons =>
      (_$data['persons'] as Input_PersonsBoolExp?);

  Input_PersonsAggregateBoolExp? get personsAggregate =>
      (_$data['personsAggregate'] as Input_PersonsAggregateBoolExp?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('_and')) {
      final l$$_and = $_and;
      result$data['_and'] = l$$_and?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('_not')) {
      final l$$_not = $_not;
      result$data['_not'] = l$$_not?.toJson();
    }
    if (_$data.containsKey('_or')) {
      final l$$_or = $_or;
      result$data['_or'] = l$$_or?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color?.toJson();
    }
    if (_$data.containsKey('id')) {
      final l$id = id;
      result$data['id'] = l$id?.toJson();
    }
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name?.toJson();
    }
    if (_$data.containsKey('persons')) {
      final l$persons = persons;
      result$data['persons'] = l$persons?.toJson();
    }
    if (_$data.containsKey('personsAggregate')) {
      final l$personsAggregate = personsAggregate;
      result$data['personsAggregate'] = l$personsAggregate?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_PersonStatesBoolExp<Input_PersonStatesBoolExp> get copyWith =>
      CopyWith_Input_PersonStatesBoolExp(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_PersonStatesBoolExp ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$$_and = $_and;
    final lOther$$_and = other.$_and;
    if (_$data.containsKey('_and') != other._$data.containsKey('_and')) {
      return false;
    }
    if (l$$_and != null && lOther$$_and != null) {
      if (l$$_and.length != lOther$$_and.length) {
        return false;
      }
      for (int i = 0; i < l$$_and.length; i++) {
        final l$$_and$entry = l$$_and[i];
        final lOther$$_and$entry = lOther$$_and[i];
        if (l$$_and$entry != lOther$$_and$entry) {
          return false;
        }
      }
    } else if (l$$_and != lOther$$_and) {
      return false;
    }
    final l$$_not = $_not;
    final lOther$$_not = other.$_not;
    if (_$data.containsKey('_not') != other._$data.containsKey('_not')) {
      return false;
    }
    if (l$$_not != lOther$$_not) {
      return false;
    }
    final l$$_or = $_or;
    final lOther$$_or = other.$_or;
    if (_$data.containsKey('_or') != other._$data.containsKey('_or')) {
      return false;
    }
    if (l$$_or != null && lOther$$_or != null) {
      if (l$$_or.length != lOther$$_or.length) {
        return false;
      }
      for (int i = 0; i < l$$_or.length; i++) {
        final l$$_or$entry = l$$_or[i];
        final lOther$$_or$entry = lOther$$_or[i];
        if (l$$_or$entry != lOther$$_or$entry) {
          return false;
        }
      }
    } else if (l$$_or != lOther$$_or) {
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
    final l$persons = persons;
    final lOther$persons = other.persons;
    if (_$data.containsKey('persons') != other._$data.containsKey('persons')) {
      return false;
    }
    if (l$persons != lOther$persons) {
      return false;
    }
    final l$personsAggregate = personsAggregate;
    final lOther$personsAggregate = other.personsAggregate;
    if (_$data.containsKey('personsAggregate') !=
        other._$data.containsKey('personsAggregate')) {
      return false;
    }
    if (l$personsAggregate != lOther$personsAggregate) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$$_and = $_and;
    final l$$_not = $_not;
    final l$$_or = $_or;
    final l$color = color;
    final l$id = id;
    final l$name = name;
    final l$persons = persons;
    final l$personsAggregate = personsAggregate;
    return Object.hashAll([
      _$data.containsKey('_and')
          ? l$$_and == null
                ? null
                : Object.hashAll(l$$_and.map((v) => v))
          : const {},
      _$data.containsKey('_not') ? l$$_not : const {},
      _$data.containsKey('_or')
          ? l$$_or == null
                ? null
                : Object.hashAll(l$$_or.map((v) => v))
          : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('id') ? l$id : const {},
      _$data.containsKey('name') ? l$name : const {},
      _$data.containsKey('persons') ? l$persons : const {},
      _$data.containsKey('personsAggregate') ? l$personsAggregate : const {},
    ]);
  }
}

abstract class CopyWith_Input_PersonStatesBoolExp<TRes> {
  factory CopyWith_Input_PersonStatesBoolExp(
    Input_PersonStatesBoolExp instance,
    TRes Function(Input_PersonStatesBoolExp) then,
  ) = _CopyWithImpl_Input_PersonStatesBoolExp;

  factory CopyWith_Input_PersonStatesBoolExp.stub(TRes res) =
      _CopyWithStubImpl_Input_PersonStatesBoolExp;

  TRes call({
    List<Input_PersonStatesBoolExp>? $_and,
    Input_PersonStatesBoolExp? $_not,
    List<Input_PersonStatesBoolExp>? $_or,
    Input_BigintComparisonExp? color,
    Input_UuidComparisonExp? id,
    Input_StringComparisonExp? name,
    Input_PersonsBoolExp? persons,
    Input_PersonsAggregateBoolExp? personsAggregate,
  });
  TRes $_and(
    Iterable<Input_PersonStatesBoolExp>? Function(
      Iterable<CopyWith_Input_PersonStatesBoolExp<Input_PersonStatesBoolExp>>?,
    )
    _fn,
  );
  CopyWith_Input_PersonStatesBoolExp<TRes> get $_not;
  TRes $_or(
    Iterable<Input_PersonStatesBoolExp>? Function(
      Iterable<CopyWith_Input_PersonStatesBoolExp<Input_PersonStatesBoolExp>>?,
    )
    _fn,
  );
  CopyWith_Input_BigintComparisonExp<TRes> get color;
  CopyWith_Input_UuidComparisonExp<TRes> get id;
  CopyWith_Input_StringComparisonExp<TRes> get name;
  CopyWith_Input_PersonsBoolExp<TRes> get persons;
  CopyWith_Input_PersonsAggregateBoolExp<TRes> get personsAggregate;
}

class _CopyWithImpl_Input_PersonStatesBoolExp<TRes>
    implements CopyWith_Input_PersonStatesBoolExp<TRes> {
  _CopyWithImpl_Input_PersonStatesBoolExp(this._instance, this._then);

  final Input_PersonStatesBoolExp _instance;

  final TRes Function(Input_PersonStatesBoolExp) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? $_and = _undefined,
    Object? $_not = _undefined,
    Object? $_or = _undefined,
    Object? color = _undefined,
    Object? id = _undefined,
    Object? name = _undefined,
    Object? persons = _undefined,
    Object? personsAggregate = _undefined,
  }) => _then(
    Input_PersonStatesBoolExp._({
      ..._instance._$data,
      if ($_and != _undefined)
        '_and': ($_and as List<Input_PersonStatesBoolExp>?),
      if ($_not != _undefined) '_not': ($_not as Input_PersonStatesBoolExp?),
      if ($_or != _undefined) '_or': ($_or as List<Input_PersonStatesBoolExp>?),
      if (color != _undefined) 'color': (color as Input_BigintComparisonExp?),
      if (id != _undefined) 'id': (id as Input_UuidComparisonExp?),
      if (name != _undefined) 'name': (name as Input_StringComparisonExp?),
      if (persons != _undefined) 'persons': (persons as Input_PersonsBoolExp?),
      if (personsAggregate != _undefined)
        'personsAggregate':
            (personsAggregate as Input_PersonsAggregateBoolExp?),
    }),
  );

  TRes $_and(
    Iterable<Input_PersonStatesBoolExp>? Function(
      Iterable<CopyWith_Input_PersonStatesBoolExp<Input_PersonStatesBoolExp>>?,
    )
    _fn,
  ) => call(
    $_and: _fn(
      _instance.$_and?.map(
        (e) => CopyWith_Input_PersonStatesBoolExp(e, (i) => i),
      ),
    )?.toList(),
  );

  CopyWith_Input_PersonStatesBoolExp<TRes> get $_not {
    final local$$_not = _instance.$_not;
    return local$$_not == null
        ? CopyWith_Input_PersonStatesBoolExp.stub(_then(_instance))
        : CopyWith_Input_PersonStatesBoolExp(
            local$$_not,
            (e) => call($_not: e),
          );
  }

  TRes $_or(
    Iterable<Input_PersonStatesBoolExp>? Function(
      Iterable<CopyWith_Input_PersonStatesBoolExp<Input_PersonStatesBoolExp>>?,
    )
    _fn,
  ) => call(
    $_or: _fn(
      _instance.$_or?.map(
        (e) => CopyWith_Input_PersonStatesBoolExp(e, (i) => i),
      ),
    )?.toList(),
  );

  CopyWith_Input_BigintComparisonExp<TRes> get color {
    final local$color = _instance.color;
    return local$color == null
        ? CopyWith_Input_BigintComparisonExp.stub(_then(_instance))
        : CopyWith_Input_BigintComparisonExp(
            local$color,
            (e) => call(color: e),
          );
  }

  CopyWith_Input_UuidComparisonExp<TRes> get id {
    final local$id = _instance.id;
    return local$id == null
        ? CopyWith_Input_UuidComparisonExp.stub(_then(_instance))
        : CopyWith_Input_UuidComparisonExp(local$id, (e) => call(id: e));
  }

  CopyWith_Input_StringComparisonExp<TRes> get name {
    final local$name = _instance.name;
    return local$name == null
        ? CopyWith_Input_StringComparisonExp.stub(_then(_instance))
        : CopyWith_Input_StringComparisonExp(local$name, (e) => call(name: e));
  }

  CopyWith_Input_PersonsBoolExp<TRes> get persons {
    final local$persons = _instance.persons;
    return local$persons == null
        ? CopyWith_Input_PersonsBoolExp.stub(_then(_instance))
        : CopyWith_Input_PersonsBoolExp(local$persons, (e) => call(persons: e));
  }

  CopyWith_Input_PersonsAggregateBoolExp<TRes> get personsAggregate {
    final local$personsAggregate = _instance.personsAggregate;
    return local$personsAggregate == null
        ? CopyWith_Input_PersonsAggregateBoolExp.stub(_then(_instance))
        : CopyWith_Input_PersonsAggregateBoolExp(
            local$personsAggregate,
            (e) => call(personsAggregate: e),
          );
  }
}

class _CopyWithStubImpl_Input_PersonStatesBoolExp<TRes>
    implements CopyWith_Input_PersonStatesBoolExp<TRes> {
  _CopyWithStubImpl_Input_PersonStatesBoolExp(this._res);

  TRes _res;

  call({
    List<Input_PersonStatesBoolExp>? $_and,
    Input_PersonStatesBoolExp? $_not,
    List<Input_PersonStatesBoolExp>? $_or,
    Input_BigintComparisonExp? color,
    Input_UuidComparisonExp? id,
    Input_StringComparisonExp? name,
    Input_PersonsBoolExp? persons,
    Input_PersonsAggregateBoolExp? personsAggregate,
  }) => _res;

  $_and(_fn) => _res;

  CopyWith_Input_PersonStatesBoolExp<TRes> get $_not =>
      CopyWith_Input_PersonStatesBoolExp.stub(_res);

  $_or(_fn) => _res;

  CopyWith_Input_BigintComparisonExp<TRes> get color =>
      CopyWith_Input_BigintComparisonExp.stub(_res);

  CopyWith_Input_UuidComparisonExp<TRes> get id =>
      CopyWith_Input_UuidComparisonExp.stub(_res);

  CopyWith_Input_StringComparisonExp<TRes> get name =>
      CopyWith_Input_StringComparisonExp.stub(_res);

  CopyWith_Input_PersonsBoolExp<TRes> get persons =>
      CopyWith_Input_PersonsBoolExp.stub(_res);

  CopyWith_Input_PersonsAggregateBoolExp<TRes> get personsAggregate =>
      CopyWith_Input_PersonsAggregateBoolExp.stub(_res);
}

class Input_PersonStatesIncInput {
  factory Input_PersonStatesIncInput({int? color}) =>
      Input_PersonStatesIncInput._({if (color != null) r'color': color});

  Input_PersonStatesIncInput._(this._$data);

  factory Input_PersonStatesIncInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = (l$color as int?);
    }
    return Input_PersonStatesIncInput._(result$data);
  }

  Map<String, dynamic> _$data;

  int? get color => (_$data['color'] as int?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color;
    }
    return result$data;
  }

  CopyWith_Input_PersonStatesIncInput<Input_PersonStatesIncInput>
  get copyWith => CopyWith_Input_PersonStatesIncInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_PersonStatesIncInput ||
        runtimeType != other.runtimeType) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$color = color;
    return Object.hashAll([_$data.containsKey('color') ? l$color : const {}]);
  }
}

abstract class CopyWith_Input_PersonStatesIncInput<TRes> {
  factory CopyWith_Input_PersonStatesIncInput(
    Input_PersonStatesIncInput instance,
    TRes Function(Input_PersonStatesIncInput) then,
  ) = _CopyWithImpl_Input_PersonStatesIncInput;

  factory CopyWith_Input_PersonStatesIncInput.stub(TRes res) =
      _CopyWithStubImpl_Input_PersonStatesIncInput;

  TRes call({int? color});
}

class _CopyWithImpl_Input_PersonStatesIncInput<TRes>
    implements CopyWith_Input_PersonStatesIncInput<TRes> {
  _CopyWithImpl_Input_PersonStatesIncInput(this._instance, this._then);

  final Input_PersonStatesIncInput _instance;

  final TRes Function(Input_PersonStatesIncInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? color = _undefined}) => _then(
    Input_PersonStatesIncInput._({
      ..._instance._$data,
      if (color != _undefined) 'color': (color as int?),
    }),
  );
}

class _CopyWithStubImpl_Input_PersonStatesIncInput<TRes>
    implements CopyWith_Input_PersonStatesIncInput<TRes> {
  _CopyWithStubImpl_Input_PersonStatesIncInput(this._res);

  TRes _res;

  call({int? color}) => _res;
}

class Input_PersonStatesInsertInput {
  factory Input_PersonStatesInsertInput({
    int? color,
    String? name,
    Input_PersonsArrRelInsertInput? persons,
  }) => Input_PersonStatesInsertInput._({
    if (color != null) r'color': color,
    if (name != null) r'name': name,
    if (persons != null) r'persons': persons,
  });

  Input_PersonStatesInsertInput._(this._$data);

  factory Input_PersonStatesInsertInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = (l$color as int?);
    }
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = (l$name as String?);
    }
    if (data.containsKey('persons')) {
      final l$persons = data['persons'];
      result$data['persons'] = l$persons == null
          ? null
          : Input_PersonsArrRelInsertInput.fromJson(
              (l$persons as Map<String, dynamic>),
            );
    }
    return Input_PersonStatesInsertInput._(result$data);
  }

  Map<String, dynamic> _$data;

  int? get color => (_$data['color'] as int?);

  String? get name => (_$data['name'] as String?);

  Input_PersonsArrRelInsertInput? get persons =>
      (_$data['persons'] as Input_PersonsArrRelInsertInput?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color;
    }
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name;
    }
    if (_$data.containsKey('persons')) {
      final l$persons = persons;
      result$data['persons'] = l$persons?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_PersonStatesInsertInput<Input_PersonStatesInsertInput>
  get copyWith => CopyWith_Input_PersonStatesInsertInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_PersonStatesInsertInput ||
        runtimeType != other.runtimeType) {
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
    final l$name = name;
    final lOther$name = other.name;
    if (_$data.containsKey('name') != other._$data.containsKey('name')) {
      return false;
    }
    if (l$name != lOther$name) {
      return false;
    }
    final l$persons = persons;
    final lOther$persons = other.persons;
    if (_$data.containsKey('persons') != other._$data.containsKey('persons')) {
      return false;
    }
    if (l$persons != lOther$persons) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$color = color;
    final l$name = name;
    final l$persons = persons;
    return Object.hashAll([
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('name') ? l$name : const {},
      _$data.containsKey('persons') ? l$persons : const {},
    ]);
  }
}

abstract class CopyWith_Input_PersonStatesInsertInput<TRes> {
  factory CopyWith_Input_PersonStatesInsertInput(
    Input_PersonStatesInsertInput instance,
    TRes Function(Input_PersonStatesInsertInput) then,
  ) = _CopyWithImpl_Input_PersonStatesInsertInput;

  factory CopyWith_Input_PersonStatesInsertInput.stub(TRes res) =
      _CopyWithStubImpl_Input_PersonStatesInsertInput;

  TRes call({
    int? color,
    String? name,
    Input_PersonsArrRelInsertInput? persons,
  });
  CopyWith_Input_PersonsArrRelInsertInput<TRes> get persons;
}

class _CopyWithImpl_Input_PersonStatesInsertInput<TRes>
    implements CopyWith_Input_PersonStatesInsertInput<TRes> {
  _CopyWithImpl_Input_PersonStatesInsertInput(this._instance, this._then);

  final Input_PersonStatesInsertInput _instance;

  final TRes Function(Input_PersonStatesInsertInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? color = _undefined,
    Object? name = _undefined,
    Object? persons = _undefined,
  }) => _then(
    Input_PersonStatesInsertInput._({
      ..._instance._$data,
      if (color != _undefined) 'color': (color as int?),
      if (name != _undefined) 'name': (name as String?),
      if (persons != _undefined)
        'persons': (persons as Input_PersonsArrRelInsertInput?),
    }),
  );

  CopyWith_Input_PersonsArrRelInsertInput<TRes> get persons {
    final local$persons = _instance.persons;
    return local$persons == null
        ? CopyWith_Input_PersonsArrRelInsertInput.stub(_then(_instance))
        : CopyWith_Input_PersonsArrRelInsertInput(
            local$persons,
            (e) => call(persons: e),
          );
  }
}

class _CopyWithStubImpl_Input_PersonStatesInsertInput<TRes>
    implements CopyWith_Input_PersonStatesInsertInput<TRes> {
  _CopyWithStubImpl_Input_PersonStatesInsertInput(this._res);

  TRes _res;

  call({int? color, String? name, Input_PersonsArrRelInsertInput? persons}) =>
      _res;

  CopyWith_Input_PersonsArrRelInsertInput<TRes> get persons =>
      CopyWith_Input_PersonsArrRelInsertInput.stub(_res);
}

class Input_PersonStatesObjRelInsertInput {
  factory Input_PersonStatesObjRelInsertInput({
    required Input_PersonStatesInsertInput data,
    Input_PersonStatesOnConflict? onConflict,
  }) => Input_PersonStatesObjRelInsertInput._({
    r'data': data,
    if (onConflict != null) r'onConflict': onConflict,
  });

  Input_PersonStatesObjRelInsertInput._(this._$data);

  factory Input_PersonStatesObjRelInsertInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$data = data['data'];
    result$data['data'] = Input_PersonStatesInsertInput.fromJson(
      (l$data as Map<String, dynamic>),
    );
    if (data.containsKey('onConflict')) {
      final l$onConflict = data['onConflict'];
      result$data['onConflict'] = l$onConflict == null
          ? null
          : Input_PersonStatesOnConflict.fromJson(
              (l$onConflict as Map<String, dynamic>),
            );
    }
    return Input_PersonStatesObjRelInsertInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_PersonStatesInsertInput get data =>
      (_$data['data'] as Input_PersonStatesInsertInput);

  Input_PersonStatesOnConflict? get onConflict =>
      (_$data['onConflict'] as Input_PersonStatesOnConflict?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$data = data;
    result$data['data'] = l$data.toJson();
    if (_$data.containsKey('onConflict')) {
      final l$onConflict = onConflict;
      result$data['onConflict'] = l$onConflict?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_PersonStatesObjRelInsertInput<
    Input_PersonStatesObjRelInsertInput
  >
  get copyWith => CopyWith_Input_PersonStatesObjRelInsertInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_PersonStatesObjRelInsertInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$data = data;
    final lOther$data = other.data;
    if (l$data != lOther$data) {
      return false;
    }
    final l$onConflict = onConflict;
    final lOther$onConflict = other.onConflict;
    if (_$data.containsKey('onConflict') !=
        other._$data.containsKey('onConflict')) {
      return false;
    }
    if (l$onConflict != lOther$onConflict) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$data = data;
    final l$onConflict = onConflict;
    return Object.hashAll([
      l$data,
      _$data.containsKey('onConflict') ? l$onConflict : const {},
    ]);
  }
}

abstract class CopyWith_Input_PersonStatesObjRelInsertInput<TRes> {
  factory CopyWith_Input_PersonStatesObjRelInsertInput(
    Input_PersonStatesObjRelInsertInput instance,
    TRes Function(Input_PersonStatesObjRelInsertInput) then,
  ) = _CopyWithImpl_Input_PersonStatesObjRelInsertInput;

  factory CopyWith_Input_PersonStatesObjRelInsertInput.stub(TRes res) =
      _CopyWithStubImpl_Input_PersonStatesObjRelInsertInput;

  TRes call({
    Input_PersonStatesInsertInput? data,
    Input_PersonStatesOnConflict? onConflict,
  });
  CopyWith_Input_PersonStatesInsertInput<TRes> get data;
  CopyWith_Input_PersonStatesOnConflict<TRes> get onConflict;
}

class _CopyWithImpl_Input_PersonStatesObjRelInsertInput<TRes>
    implements CopyWith_Input_PersonStatesObjRelInsertInput<TRes> {
  _CopyWithImpl_Input_PersonStatesObjRelInsertInput(this._instance, this._then);

  final Input_PersonStatesObjRelInsertInput _instance;

  final TRes Function(Input_PersonStatesObjRelInsertInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? data = _undefined, Object? onConflict = _undefined}) =>
      _then(
        Input_PersonStatesObjRelInsertInput._({
          ..._instance._$data,
          if (data != _undefined && data != null)
            'data': (data as Input_PersonStatesInsertInput),
          if (onConflict != _undefined)
            'onConflict': (onConflict as Input_PersonStatesOnConflict?),
        }),
      );

  CopyWith_Input_PersonStatesInsertInput<TRes> get data {
    final local$data = _instance.data;
    return CopyWith_Input_PersonStatesInsertInput(
      local$data,
      (e) => call(data: e),
    );
  }

  CopyWith_Input_PersonStatesOnConflict<TRes> get onConflict {
    final local$onConflict = _instance.onConflict;
    return local$onConflict == null
        ? CopyWith_Input_PersonStatesOnConflict.stub(_then(_instance))
        : CopyWith_Input_PersonStatesOnConflict(
            local$onConflict,
            (e) => call(onConflict: e),
          );
  }
}

class _CopyWithStubImpl_Input_PersonStatesObjRelInsertInput<TRes>
    implements CopyWith_Input_PersonStatesObjRelInsertInput<TRes> {
  _CopyWithStubImpl_Input_PersonStatesObjRelInsertInput(this._res);

  TRes _res;

  call({
    Input_PersonStatesInsertInput? data,
    Input_PersonStatesOnConflict? onConflict,
  }) => _res;

  CopyWith_Input_PersonStatesInsertInput<TRes> get data =>
      CopyWith_Input_PersonStatesInsertInput.stub(_res);

  CopyWith_Input_PersonStatesOnConflict<TRes> get onConflict =>
      CopyWith_Input_PersonStatesOnConflict.stub(_res);
}

class Input_PersonStatesOnConflict {
  factory Input_PersonStatesOnConflict({
    required Enum_PersonStatesConstraint constraint,
    List<Enum_PersonStatesUpdateColumn>? updateColumns,
    Input_PersonStatesBoolExp? where,
  }) => Input_PersonStatesOnConflict._({
    r'constraint': constraint,
    if (updateColumns != null) r'updateColumns': updateColumns,
    if (where != null) r'where': where,
  });

  Input_PersonStatesOnConflict._(this._$data);

  factory Input_PersonStatesOnConflict.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$constraint = data['constraint'];
    result$data['constraint'] = fromJson_Enum_PersonStatesConstraint(
      (l$constraint as String),
    );
    if (data.containsKey('updateColumns')) {
      final l$updateColumns = data['updateColumns'];
      result$data['updateColumns'] = (l$updateColumns as List<dynamic>)
          .map((e) => fromJson_Enum_PersonStatesUpdateColumn((e as String)))
          .toList();
    }
    if (data.containsKey('where')) {
      final l$where = data['where'];
      result$data['where'] = l$where == null
          ? null
          : Input_PersonStatesBoolExp.fromJson(
              (l$where as Map<String, dynamic>),
            );
    }
    return Input_PersonStatesOnConflict._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_PersonStatesConstraint get constraint =>
      (_$data['constraint'] as Enum_PersonStatesConstraint);

  List<Enum_PersonStatesUpdateColumn>? get updateColumns =>
      (_$data['updateColumns'] as List<Enum_PersonStatesUpdateColumn>?);

  Input_PersonStatesBoolExp? get where =>
      (_$data['where'] as Input_PersonStatesBoolExp?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$constraint = constraint;
    result$data['constraint'] = toJson_Enum_PersonStatesConstraint(
      l$constraint,
    );
    if (_$data.containsKey('updateColumns')) {
      final l$updateColumns = updateColumns;
      result$data['updateColumns'] =
          (l$updateColumns as List<Enum_PersonStatesUpdateColumn>)
              .map((e) => toJson_Enum_PersonStatesUpdateColumn(e))
              .toList();
    }
    if (_$data.containsKey('where')) {
      final l$where = where;
      result$data['where'] = l$where?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_PersonStatesOnConflict<Input_PersonStatesOnConflict>
  get copyWith => CopyWith_Input_PersonStatesOnConflict(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_PersonStatesOnConflict ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$constraint = constraint;
    final lOther$constraint = other.constraint;
    if (l$constraint != lOther$constraint) {
      return false;
    }
    final l$updateColumns = updateColumns;
    final lOther$updateColumns = other.updateColumns;
    if (_$data.containsKey('updateColumns') !=
        other._$data.containsKey('updateColumns')) {
      return false;
    }
    if (l$updateColumns != null && lOther$updateColumns != null) {
      if (l$updateColumns.length != lOther$updateColumns.length) {
        return false;
      }
      for (int i = 0; i < l$updateColumns.length; i++) {
        final l$updateColumns$entry = l$updateColumns[i];
        final lOther$updateColumns$entry = lOther$updateColumns[i];
        if (l$updateColumns$entry != lOther$updateColumns$entry) {
          return false;
        }
      }
    } else if (l$updateColumns != lOther$updateColumns) {
      return false;
    }
    final l$where = where;
    final lOther$where = other.where;
    if (_$data.containsKey('where') != other._$data.containsKey('where')) {
      return false;
    }
    if (l$where != lOther$where) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$constraint = constraint;
    final l$updateColumns = updateColumns;
    final l$where = where;
    return Object.hashAll([
      l$constraint,
      _$data.containsKey('updateColumns')
          ? l$updateColumns == null
                ? null
                : Object.hashAll(l$updateColumns.map((v) => v))
          : const {},
      _$data.containsKey('where') ? l$where : const {},
    ]);
  }
}
