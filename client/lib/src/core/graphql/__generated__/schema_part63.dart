// Part 63 of the schema
part of "schema.graphql.dart";

abstract class CopyWith_Input_TimeComparisonExp<TRes> {
  factory CopyWith_Input_TimeComparisonExp(
    Input_TimeComparisonExp instance,
    TRes Function(Input_TimeComparisonExp) then,
  ) = _CopyWithImpl_Input_TimeComparisonExp;

  factory CopyWith_Input_TimeComparisonExp.stub(TRes res) =
      _CopyWithStubImpl_Input_TimeComparisonExp;

  TRes call({
    TimeOfDay? $_eq,
    TimeOfDay? $_gt,
    TimeOfDay? $_gte,
    List<TimeOfDay>? $_in,
    bool? $_isNull,
    TimeOfDay? $_lt,
    TimeOfDay? $_lte,
    TimeOfDay? $_neq,
    List<TimeOfDay>? $_nin,
  });
}

class _CopyWithImpl_Input_TimeComparisonExp<TRes>
    implements CopyWith_Input_TimeComparisonExp<TRes> {
  _CopyWithImpl_Input_TimeComparisonExp(this._instance, this._then);

  final Input_TimeComparisonExp _instance;

  final TRes Function(Input_TimeComparisonExp) _then;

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
    Input_TimeComparisonExp._({
      ..._instance._$data,
      if ($_eq != _undefined) '_eq': ($_eq as TimeOfDay?),
      if ($_gt != _undefined) '_gt': ($_gt as TimeOfDay?),
      if ($_gte != _undefined) '_gte': ($_gte as TimeOfDay?),
      if ($_in != _undefined) '_in': ($_in as List<TimeOfDay>?),
      if ($_isNull != _undefined) '_isNull': ($_isNull as bool?),
      if ($_lt != _undefined) '_lt': ($_lt as TimeOfDay?),
      if ($_lte != _undefined) '_lte': ($_lte as TimeOfDay?),
      if ($_neq != _undefined) '_neq': ($_neq as TimeOfDay?),
      if ($_nin != _undefined) '_nin': ($_nin as List<TimeOfDay>?),
    }),
  );
}

class _CopyWithStubImpl_Input_TimeComparisonExp<TRes>
    implements CopyWith_Input_TimeComparisonExp<TRes> {
  _CopyWithStubImpl_Input_TimeComparisonExp(this._res);

  TRes _res;

  call({
    TimeOfDay? $_eq,
    TimeOfDay? $_gt,
    TimeOfDay? $_gte,
    List<TimeOfDay>? $_in,
    bool? $_isNull,
    TimeOfDay? $_lt,
    TimeOfDay? $_lte,
    TimeOfDay? $_neq,
    List<TimeOfDay>? $_nin,
  }) => _res;
}

class Input_TimestamptzComparisonExp {
  factory Input_TimestamptzComparisonExp({
    DateTime? $_eq,
    DateTime? $_gt,
    DateTime? $_gte,
    List<DateTime>? $_in,
    bool? $_isNull,
    DateTime? $_lt,
    DateTime? $_lte,
    DateTime? $_neq,
    List<DateTime>? $_nin,
  }) => Input_TimestamptzComparisonExp._({
    if ($_eq != null) r'_eq': $_eq,
    if ($_gt != null) r'_gt': $_gt,
    if ($_gte != null) r'_gte': $_gte,
    if ($_in != null) r'_in': $_in,
    if ($_isNull != null) r'_isNull': $_isNull,
    if ($_lt != null) r'_lt': $_lt,
    if ($_lte != null) r'_lte': $_lte,
    if ($_neq != null) r'_neq': $_neq,
    if ($_nin != null) r'_nin': $_nin,
  });

  Input_TimestamptzComparisonExp._(this._$data);

  factory Input_TimestamptzComparisonExp.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('_eq')) {
      final l$$_eq = data['_eq'];
      result$data['_eq'] = l$$_eq == null ? null : tstzFromString(l$$_eq);
    }
    if (data.containsKey('_gt')) {
      final l$$_gt = data['_gt'];
      result$data['_gt'] = l$$_gt == null ? null : tstzFromString(l$$_gt);
    }
    if (data.containsKey('_gte')) {
      final l$$_gte = data['_gte'];
      result$data['_gte'] = l$$_gte == null ? null : tstzFromString(l$$_gte);
    }
    if (data.containsKey('_in')) {
      final l$$_in = data['_in'];
      result$data['_in'] = (l$$_in as List<dynamic>?)
          ?.map((e) => tstzFromString(e))
          .toList();
    }
    if (data.containsKey('_isNull')) {
      final l$$_isNull = data['_isNull'];
      result$data['_isNull'] = (l$$_isNull as bool?);
    }
    if (data.containsKey('_lt')) {
      final l$$_lt = data['_lt'];
      result$data['_lt'] = l$$_lt == null ? null : tstzFromString(l$$_lt);
    }
    if (data.containsKey('_lte')) {
      final l$$_lte = data['_lte'];
      result$data['_lte'] = l$$_lte == null ? null : tstzFromString(l$$_lte);
    }
    if (data.containsKey('_neq')) {
      final l$$_neq = data['_neq'];
      result$data['_neq'] = l$$_neq == null ? null : tstzFromString(l$$_neq);
    }
    if (data.containsKey('_nin')) {
      final l$$_nin = data['_nin'];
      result$data['_nin'] = (l$$_nin as List<dynamic>?)
          ?.map((e) => tstzFromString(e))
          .toList();
    }
    return Input_TimestamptzComparisonExp._(result$data);
  }

  Map<String, dynamic> _$data;

  DateTime? get $_eq => (_$data['_eq'] as DateTime?);

  DateTime? get $_gt => (_$data['_gt'] as DateTime?);

  DateTime? get $_gte => (_$data['_gte'] as DateTime?);

  List<DateTime>? get $_in => (_$data['_in'] as List<DateTime>?);

  bool? get $_isNull => (_$data['_isNull'] as bool?);

  DateTime? get $_lt => (_$data['_lt'] as DateTime?);

  DateTime? get $_lte => (_$data['_lte'] as DateTime?);

  DateTime? get $_neq => (_$data['_neq'] as DateTime?);

  List<DateTime>? get $_nin => (_$data['_nin'] as List<DateTime>?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('_eq')) {
      final l$$_eq = $_eq;
      result$data['_eq'] = l$$_eq == null ? null : tstzToString(l$$_eq);
    }
    if (_$data.containsKey('_gt')) {
      final l$$_gt = $_gt;
      result$data['_gt'] = l$$_gt == null ? null : tstzToString(l$$_gt);
    }
    if (_$data.containsKey('_gte')) {
      final l$$_gte = $_gte;
      result$data['_gte'] = l$$_gte == null ? null : tstzToString(l$$_gte);
    }
    if (_$data.containsKey('_in')) {
      final l$$_in = $_in;
      result$data['_in'] = l$$_in?.map((e) => tstzToString(e)).toList();
    }
    if (_$data.containsKey('_isNull')) {
      final l$$_isNull = $_isNull;
      result$data['_isNull'] = l$$_isNull;
    }
    if (_$data.containsKey('_lt')) {
      final l$$_lt = $_lt;
      result$data['_lt'] = l$$_lt == null ? null : tstzToString(l$$_lt);
    }
    if (_$data.containsKey('_lte')) {
      final l$$_lte = $_lte;
      result$data['_lte'] = l$$_lte == null ? null : tstzToString(l$$_lte);
    }
    if (_$data.containsKey('_neq')) {
      final l$$_neq = $_neq;
      result$data['_neq'] = l$$_neq == null ? null : tstzToString(l$$_neq);
    }
    if (_$data.containsKey('_nin')) {
      final l$$_nin = $_nin;
      result$data['_nin'] = l$$_nin?.map((e) => tstzToString(e)).toList();
    }
    return result$data;
  }

  CopyWith_Input_TimestamptzComparisonExp<Input_TimestamptzComparisonExp>
  get copyWith => CopyWith_Input_TimestamptzComparisonExp(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_TimestamptzComparisonExp ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$$_eq = $_eq;
    final lOther$$_eq = other.$_eq;
    if (_$data.containsKey('_eq') != other._$data.containsKey('_eq')) {
      return false;
    }
    if (l$$_eq != lOther$$_eq) {
      return false;
    }
    final l$$_gt = $_gt;
    final lOther$$_gt = other.$_gt;
    if (_$data.containsKey('_gt') != other._$data.containsKey('_gt')) {
      return false;
    }
    if (l$$_gt != lOther$$_gt) {
      return false;
    }
    final l$$_gte = $_gte;
    final lOther$$_gte = other.$_gte;
    if (_$data.containsKey('_gte') != other._$data.containsKey('_gte')) {
      return false;
    }
    if (l$$_gte != lOther$$_gte) {
      return false;
    }
    final l$$_in = $_in;
    final lOther$$_in = other.$_in;
    if (_$data.containsKey('_in') != other._$data.containsKey('_in')) {
      return false;
    }
    if (l$$_in != null && lOther$$_in != null) {
      if (l$$_in.length != lOther$$_in.length) {
        return false;
      }
      for (int i = 0; i < l$$_in.length; i++) {
        final l$$_in$entry = l$$_in[i];
        final lOther$$_in$entry = lOther$$_in[i];
        if (l$$_in$entry != lOther$$_in$entry) {
          return false;
        }
      }
    } else if (l$$_in != lOther$$_in) {
      return false;
    }
    final l$$_isNull = $_isNull;
    final lOther$$_isNull = other.$_isNull;
    if (_$data.containsKey('_isNull') != other._$data.containsKey('_isNull')) {
      return false;
    }
    if (l$$_isNull != lOther$$_isNull) {
      return false;
    }
    final l$$_lt = $_lt;
    final lOther$$_lt = other.$_lt;
    if (_$data.containsKey('_lt') != other._$data.containsKey('_lt')) {
      return false;
    }
    if (l$$_lt != lOther$$_lt) {
      return false;
    }
    final l$$_lte = $_lte;
    final lOther$$_lte = other.$_lte;
    if (_$data.containsKey('_lte') != other._$data.containsKey('_lte')) {
      return false;
    }
    if (l$$_lte != lOther$$_lte) {
      return false;
    }
    final l$$_neq = $_neq;
    final lOther$$_neq = other.$_neq;
    if (_$data.containsKey('_neq') != other._$data.containsKey('_neq')) {
      return false;
    }
    if (l$$_neq != lOther$$_neq) {
      return false;
    }
    final l$$_nin = $_nin;
    final lOther$$_nin = other.$_nin;
    if (_$data.containsKey('_nin') != other._$data.containsKey('_nin')) {
      return false;
    }
    if (l$$_nin != null && lOther$$_nin != null) {
      if (l$$_nin.length != lOther$$_nin.length) {
        return false;
      }
      for (int i = 0; i < l$$_nin.length; i++) {
        final l$$_nin$entry = l$$_nin[i];
        final lOther$$_nin$entry = lOther$$_nin[i];
        if (l$$_nin$entry != lOther$$_nin$entry) {
          return false;
        }
      }
    } else if (l$$_nin != lOther$$_nin) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$$_eq = $_eq;
    final l$$_gt = $_gt;
    final l$$_gte = $_gte;
    final l$$_in = $_in;
    final l$$_isNull = $_isNull;
    final l$$_lt = $_lt;
    final l$$_lte = $_lte;
    final l$$_neq = $_neq;
    final l$$_nin = $_nin;
    return Object.hashAll([
      _$data.containsKey('_eq') ? l$$_eq : const {},
      _$data.containsKey('_gt') ? l$$_gt : const {},
      _$data.containsKey('_gte') ? l$$_gte : const {},
      _$data.containsKey('_in')
          ? l$$_in == null
                ? null
                : Object.hashAll(l$$_in.map((v) => v))
          : const {},
      _$data.containsKey('_isNull') ? l$$_isNull : const {},
      _$data.containsKey('_lt') ? l$$_lt : const {},
      _$data.containsKey('_lte') ? l$$_lte : const {},
      _$data.containsKey('_neq') ? l$$_neq : const {},
      _$data.containsKey('_nin')
          ? l$$_nin == null
                ? null
                : Object.hashAll(l$$_nin.map((v) => v))
          : const {},
    ]);
  }
}

abstract class CopyWith_Input_TimestamptzComparisonExp<TRes> {
  factory CopyWith_Input_TimestamptzComparisonExp(
    Input_TimestamptzComparisonExp instance,
    TRes Function(Input_TimestamptzComparisonExp) then,
  ) = _CopyWithImpl_Input_TimestamptzComparisonExp;

  factory CopyWith_Input_TimestamptzComparisonExp.stub(TRes res) =
      _CopyWithStubImpl_Input_TimestamptzComparisonExp;

  TRes call({
    DateTime? $_eq,
    DateTime? $_gt,
    DateTime? $_gte,
    List<DateTime>? $_in,
    bool? $_isNull,
    DateTime? $_lt,
    DateTime? $_lte,
    DateTime? $_neq,
    List<DateTime>? $_nin,
  });
}

class _CopyWithImpl_Input_TimestamptzComparisonExp<TRes>
    implements CopyWith_Input_TimestamptzComparisonExp<TRes> {
  _CopyWithImpl_Input_TimestamptzComparisonExp(this._instance, this._then);

  final Input_TimestamptzComparisonExp _instance;

  final TRes Function(Input_TimestamptzComparisonExp) _then;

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
    Input_TimestamptzComparisonExp._({
      ..._instance._$data,
      if ($_eq != _undefined) '_eq': ($_eq as DateTime?),
      if ($_gt != _undefined) '_gt': ($_gt as DateTime?),
      if ($_gte != _undefined) '_gte': ($_gte as DateTime?),
      if ($_in != _undefined) '_in': ($_in as List<DateTime>?),
      if ($_isNull != _undefined) '_isNull': ($_isNull as bool?),
      if ($_lt != _undefined) '_lt': ($_lt as DateTime?),
      if ($_lte != _undefined) '_lte': ($_lte as DateTime?),
      if ($_neq != _undefined) '_neq': ($_neq as DateTime?),
      if ($_nin != _undefined) '_nin': ($_nin as List<DateTime>?),
    }),
  );
}

class _CopyWithStubImpl_Input_TimestamptzComparisonExp<TRes>
    implements CopyWith_Input_TimestamptzComparisonExp<TRes> {
  _CopyWithStubImpl_Input_TimestamptzComparisonExp(this._res);

  TRes _res;

  call({
    DateTime? $_eq,
    DateTime? $_gt,
    DateTime? $_gte,
    List<DateTime>? $_in,
    bool? $_isNull,
    DateTime? $_lt,
    DateTime? $_lte,
    DateTime? $_neq,
    List<DateTime>? $_nin,
  }) => _res;
}

class Input_UniversitiesBoolExp {
  factory Input_UniversitiesBoolExp({
    List<Input_UniversitiesBoolExp>? $_and,
    Input_UniversitiesBoolExp? $_not,
    List<Input_UniversitiesBoolExp>? $_or,
    Input_CollegesBoolExp? colleges,
    Input_UuidComparisonExp? id,
    Input_StringComparisonExp? name,
  }) => Input_UniversitiesBoolExp._({
    if ($_and != null) r'_and': $_and,
    if ($_not != null) r'_not': $_not,
    if ($_or != null) r'_or': $_or,
    if (colleges != null) r'colleges': colleges,
    if (id != null) r'id': id,
    if (name != null) r'name': name,
  });

  Input_UniversitiesBoolExp._(this._$data);

  factory Input_UniversitiesBoolExp.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('_and')) {
      final l$$_and = data['_and'];
      result$data['_and'] = (l$$_and as List<dynamic>?)
          ?.map(
            (e) =>
                Input_UniversitiesBoolExp.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
    }
    if (data.containsKey('_not')) {
      final l$$_not = data['_not'];
      result$data['_not'] = l$$_not == null
          ? null
          : Input_UniversitiesBoolExp.fromJson(
              (l$$_not as Map<String, dynamic>),
            );
    }
    if (data.containsKey('_or')) {
      final l$$_or = data['_or'];
      result$data['_or'] = (l$$_or as List<dynamic>?)
          ?.map(
            (e) =>
                Input_UniversitiesBoolExp.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
    }
    if (data.containsKey('colleges')) {
      final l$colleges = data['colleges'];
      result$data['colleges'] = l$colleges == null
          ? null
          : Input_CollegesBoolExp.fromJson(
              (l$colleges as Map<String, dynamic>),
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
    return Input_UniversitiesBoolExp._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_UniversitiesBoolExp>? get $_and =>
      (_$data['_and'] as List<Input_UniversitiesBoolExp>?);

  Input_UniversitiesBoolExp? get $_not =>
      (_$data['_not'] as Input_UniversitiesBoolExp?);

  List<Input_UniversitiesBoolExp>? get $_or =>
      (_$data['_or'] as List<Input_UniversitiesBoolExp>?);

  Input_CollegesBoolExp? get colleges =>
      (_$data['colleges'] as Input_CollegesBoolExp?);

  Input_UuidComparisonExp? get id => (_$data['id'] as Input_UuidComparisonExp?);

  Input_StringComparisonExp? get name =>
      (_$data['name'] as Input_StringComparisonExp?);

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
    if (_$data.containsKey('colleges')) {
      final l$colleges = colleges;
      result$data['colleges'] = l$colleges?.toJson();
    }
    if (_$data.containsKey('id')) {
      final l$id = id;
      result$data['id'] = l$id?.toJson();
    }
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_UniversitiesBoolExp<Input_UniversitiesBoolExp> get copyWith =>
      CopyWith_Input_UniversitiesBoolExp(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UniversitiesBoolExp ||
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
    final l$colleges = colleges;
    final lOther$colleges = other.colleges;
    if (_$data.containsKey('colleges') !=
        other._$data.containsKey('colleges')) {
      return false;
    }
    if (l$colleges != lOther$colleges) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$$_and = $_and;
    final l$$_not = $_not;
    final l$$_or = $_or;
    final l$colleges = colleges;
    final l$id = id;
    final l$name = name;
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
      _$data.containsKey('colleges') ? l$colleges : const {},
      _$data.containsKey('id') ? l$id : const {},
      _$data.containsKey('name') ? l$name : const {},
    ]);
  }
}

abstract class CopyWith_Input_UniversitiesBoolExp<TRes> {
  factory CopyWith_Input_UniversitiesBoolExp(
    Input_UniversitiesBoolExp instance,
    TRes Function(Input_UniversitiesBoolExp) then,
  ) = _CopyWithImpl_Input_UniversitiesBoolExp;

  factory CopyWith_Input_UniversitiesBoolExp.stub(TRes res) =
      _CopyWithStubImpl_Input_UniversitiesBoolExp;

  TRes call({
    List<Input_UniversitiesBoolExp>? $_and,
    Input_UniversitiesBoolExp? $_not,
    List<Input_UniversitiesBoolExp>? $_or,
    Input_CollegesBoolExp? colleges,
    Input_UuidComparisonExp? id,
    Input_StringComparisonExp? name,
  });
  TRes $_and(
    Iterable<Input_UniversitiesBoolExp>? Function(
      Iterable<CopyWith_Input_UniversitiesBoolExp<Input_UniversitiesBoolExp>>?,
    )
    _fn,
  );
  CopyWith_Input_UniversitiesBoolExp<TRes> get $_not;
  TRes $_or(
    Iterable<Input_UniversitiesBoolExp>? Function(
      Iterable<CopyWith_Input_UniversitiesBoolExp<Input_UniversitiesBoolExp>>?,
    )
    _fn,
  );
  CopyWith_Input_CollegesBoolExp<TRes> get colleges;
  CopyWith_Input_UuidComparisonExp<TRes> get id;
  CopyWith_Input_StringComparisonExp<TRes> get name;
}

class _CopyWithImpl_Input_UniversitiesBoolExp<TRes>
    implements CopyWith_Input_UniversitiesBoolExp<TRes> {
  _CopyWithImpl_Input_UniversitiesBoolExp(this._instance, this._then);

  final Input_UniversitiesBoolExp _instance;

  final TRes Function(Input_UniversitiesBoolExp) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? $_and = _undefined,
    Object? $_not = _undefined,
    Object? $_or = _undefined,
    Object? colleges = _undefined,
    Object? id = _undefined,
    Object? name = _undefined,
  }) => _then(
    Input_UniversitiesBoolExp._({
      ..._instance._$data,
      if ($_and != _undefined)
        '_and': ($_and as List<Input_UniversitiesBoolExp>?),
      if ($_not != _undefined) '_not': ($_not as Input_UniversitiesBoolExp?),
      if ($_or != _undefined) '_or': ($_or as List<Input_UniversitiesBoolExp>?),
      if (colleges != _undefined)
        'colleges': (colleges as Input_CollegesBoolExp?),
      if (id != _undefined) 'id': (id as Input_UuidComparisonExp?),
      if (name != _undefined) 'name': (name as Input_StringComparisonExp?),
    }),
  );

  TRes $_and(
    Iterable<Input_UniversitiesBoolExp>? Function(
      Iterable<CopyWith_Input_UniversitiesBoolExp<Input_UniversitiesBoolExp>>?,
    )
    _fn,
  ) => call(
    $_and: _fn(
      _instance.$_and?.map(
        (e) => CopyWith_Input_UniversitiesBoolExp(e, (i) => i),
      ),
    )?.toList(),
  );

  CopyWith_Input_UniversitiesBoolExp<TRes> get $_not {
    final local$$_not = _instance.$_not;
    return local$$_not == null
        ? CopyWith_Input_UniversitiesBoolExp.stub(_then(_instance))
        : CopyWith_Input_UniversitiesBoolExp(
            local$$_not,
            (e) => call($_not: e),
          );
  }

  TRes $_or(
    Iterable<Input_UniversitiesBoolExp>? Function(
      Iterable<CopyWith_Input_UniversitiesBoolExp<Input_UniversitiesBoolExp>>?,
    )
    _fn,
  ) => call(
    $_or: _fn(
      _instance.$_or?.map(
        (e) => CopyWith_Input_UniversitiesBoolExp(e, (i) => i),
      ),
    )?.toList(),
  );

  CopyWith_Input_CollegesBoolExp<TRes> get colleges {
    final local$colleges = _instance.colleges;
    return local$colleges == null
        ? CopyWith_Input_CollegesBoolExp.stub(_then(_instance))
        : CopyWith_Input_CollegesBoolExp(
            local$colleges,
            (e) => call(colleges: e),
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
}

class _CopyWithStubImpl_Input_UniversitiesBoolExp<TRes>
    implements CopyWith_Input_UniversitiesBoolExp<TRes> {
  _CopyWithStubImpl_Input_UniversitiesBoolExp(this._res);

  TRes _res;

  call({
    List<Input_UniversitiesBoolExp>? $_and,
    Input_UniversitiesBoolExp? $_not,
    List<Input_UniversitiesBoolExp>? $_or,
    Input_CollegesBoolExp? colleges,
    Input_UuidComparisonExp? id,
    Input_StringComparisonExp? name,
  }) => _res;

  $_and(_fn) => _res;

  CopyWith_Input_UniversitiesBoolExp<TRes> get $_not =>
      CopyWith_Input_UniversitiesBoolExp.stub(_res);

  $_or(_fn) => _res;

  CopyWith_Input_CollegesBoolExp<TRes> get colleges =>
      CopyWith_Input_CollegesBoolExp.stub(_res);

  CopyWith_Input_UuidComparisonExp<TRes> get id =>
      CopyWith_Input_UuidComparisonExp.stub(_res);

  CopyWith_Input_StringComparisonExp<TRes> get name =>
      CopyWith_Input_StringComparisonExp.stub(_res);
}

class Input_UniversitiesInsertInput {
  factory Input_UniversitiesInsertInput({
    Input_CollegesArrRelInsertInput? colleges,
    String? name,
  }) => Input_UniversitiesInsertInput._({
    if (colleges != null) r'colleges': colleges,
    if (name != null) r'name': name,
  });

  Input_UniversitiesInsertInput._(this._$data);

  factory Input_UniversitiesInsertInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('colleges')) {
      final l$colleges = data['colleges'];
      result$data['colleges'] = l$colleges == null
          ? null
          : Input_CollegesArrRelInsertInput.fromJson(
              (l$colleges as Map<String, dynamic>),
            );
    }
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = (l$name as String?);
    }
    return Input_UniversitiesInsertInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_CollegesArrRelInsertInput? get colleges =>
      (_$data['colleges'] as Input_CollegesArrRelInsertInput?);

  String? get name => (_$data['name'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('colleges')) {
      final l$colleges = colleges;
      result$data['colleges'] = l$colleges?.toJson();
    }
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name;
    }
    return result$data;
  }

  CopyWith_Input_UniversitiesInsertInput<Input_UniversitiesInsertInput>
  get copyWith => CopyWith_Input_UniversitiesInsertInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UniversitiesInsertInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$colleges = colleges;
    final lOther$colleges = other.colleges;
    if (_$data.containsKey('colleges') !=
        other._$data.containsKey('colleges')) {
      return false;
    }
    if (l$colleges != lOther$colleges) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$colleges = colleges;
    final l$name = name;
    return Object.hashAll([
      _$data.containsKey('colleges') ? l$colleges : const {},
      _$data.containsKey('name') ? l$name : const {},
    ]);
  }
}

abstract class CopyWith_Input_UniversitiesInsertInput<TRes> {
  factory CopyWith_Input_UniversitiesInsertInput(
    Input_UniversitiesInsertInput instance,
    TRes Function(Input_UniversitiesInsertInput) then,
  ) = _CopyWithImpl_Input_UniversitiesInsertInput;

  factory CopyWith_Input_UniversitiesInsertInput.stub(TRes res) =
      _CopyWithStubImpl_Input_UniversitiesInsertInput;

  TRes call({Input_CollegesArrRelInsertInput? colleges, String? name});
  CopyWith_Input_CollegesArrRelInsertInput<TRes> get colleges;
}

class _CopyWithImpl_Input_UniversitiesInsertInput<TRes>
    implements CopyWith_Input_UniversitiesInsertInput<TRes> {
  _CopyWithImpl_Input_UniversitiesInsertInput(this._instance, this._then);

  final Input_UniversitiesInsertInput _instance;

  final TRes Function(Input_UniversitiesInsertInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? colleges = _undefined, Object? name = _undefined}) =>
      _then(
        Input_UniversitiesInsertInput._({
          ..._instance._$data,
          if (colleges != _undefined)
            'colleges': (colleges as Input_CollegesArrRelInsertInput?),
          if (name != _undefined) 'name': (name as String?),
        }),
      );

  CopyWith_Input_CollegesArrRelInsertInput<TRes> get colleges {
    final local$colleges = _instance.colleges;
    return local$colleges == null
        ? CopyWith_Input_CollegesArrRelInsertInput.stub(_then(_instance))
        : CopyWith_Input_CollegesArrRelInsertInput(
            local$colleges,
            (e) => call(colleges: e),
          );
  }
}

class _CopyWithStubImpl_Input_UniversitiesInsertInput<TRes>
    implements CopyWith_Input_UniversitiesInsertInput<TRes> {
  _CopyWithStubImpl_Input_UniversitiesInsertInput(this._res);

  TRes _res;

  call({Input_CollegesArrRelInsertInput? colleges, String? name}) => _res;

  CopyWith_Input_CollegesArrRelInsertInput<TRes> get colleges =>
      CopyWith_Input_CollegesArrRelInsertInput.stub(_res);
}

class Input_UniversitiesObjRelInsertInput {
  factory Input_UniversitiesObjRelInsertInput({
    required Input_UniversitiesInsertInput data,
    Input_UniversitiesOnConflict? onConflict,
  }) => Input_UniversitiesObjRelInsertInput._({
    r'data': data,
    if (onConflict != null) r'onConflict': onConflict,
  });

  Input_UniversitiesObjRelInsertInput._(this._$data);

  factory Input_UniversitiesObjRelInsertInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$data = data['data'];
    result$data['data'] = Input_UniversitiesInsertInput.fromJson(
      (l$data as Map<String, dynamic>),
    );
    if (data.containsKey('onConflict')) {
      final l$onConflict = data['onConflict'];
      result$data['onConflict'] = l$onConflict == null
          ? null
          : Input_UniversitiesOnConflict.fromJson(
              (l$onConflict as Map<String, dynamic>),
            );
    }
    return Input_UniversitiesObjRelInsertInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_UniversitiesInsertInput get data =>
      (_$data['data'] as Input_UniversitiesInsertInput);

  Input_UniversitiesOnConflict? get onConflict =>
      (_$data['onConflict'] as Input_UniversitiesOnConflict?);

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

  CopyWith_Input_UniversitiesObjRelInsertInput<
    Input_UniversitiesObjRelInsertInput
  >
  get copyWith => CopyWith_Input_UniversitiesObjRelInsertInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UniversitiesObjRelInsertInput ||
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

abstract class CopyWith_Input_UniversitiesObjRelInsertInput<TRes> {
  factory CopyWith_Input_UniversitiesObjRelInsertInput(
    Input_UniversitiesObjRelInsertInput instance,
    TRes Function(Input_UniversitiesObjRelInsertInput) then,
  ) = _CopyWithImpl_Input_UniversitiesObjRelInsertInput;

  factory CopyWith_Input_UniversitiesObjRelInsertInput.stub(TRes res) =
      _CopyWithStubImpl_Input_UniversitiesObjRelInsertInput;

  TRes call({
    Input_UniversitiesInsertInput? data,
    Input_UniversitiesOnConflict? onConflict,
  });
  CopyWith_Input_UniversitiesInsertInput<TRes> get data;
  CopyWith_Input_UniversitiesOnConflict<TRes> get onConflict;
}

class _CopyWithImpl_Input_UniversitiesObjRelInsertInput<TRes>
    implements CopyWith_Input_UniversitiesObjRelInsertInput<TRes> {
  _CopyWithImpl_Input_UniversitiesObjRelInsertInput(this._instance, this._then);

  final Input_UniversitiesObjRelInsertInput _instance;

  final TRes Function(Input_UniversitiesObjRelInsertInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? data = _undefined, Object? onConflict = _undefined}) =>
      _then(
        Input_UniversitiesObjRelInsertInput._({
          ..._instance._$data,
          if (data != _undefined && data != null)
            'data': (data as Input_UniversitiesInsertInput),
          if (onConflict != _undefined)
            'onConflict': (onConflict as Input_UniversitiesOnConflict?),
        }),
      );

  CopyWith_Input_UniversitiesInsertInput<TRes> get data {
    final local$data = _instance.data;
    return CopyWith_Input_UniversitiesInsertInput(
      local$data,
      (e) => call(data: e),
    );
  }

  CopyWith_Input_UniversitiesOnConflict<TRes> get onConflict {
    final local$onConflict = _instance.onConflict;
    return local$onConflict == null
        ? CopyWith_Input_UniversitiesOnConflict.stub(_then(_instance))
        : CopyWith_Input_UniversitiesOnConflict(
            local$onConflict,
            (e) => call(onConflict: e),
          );
  }
}

class _CopyWithStubImpl_Input_UniversitiesObjRelInsertInput<TRes>
    implements CopyWith_Input_UniversitiesObjRelInsertInput<TRes> {
  _CopyWithStubImpl_Input_UniversitiesObjRelInsertInput(this._res);

  TRes _res;

  call({
    Input_UniversitiesInsertInput? data,
    Input_UniversitiesOnConflict? onConflict,
  }) => _res;

  CopyWith_Input_UniversitiesInsertInput<TRes> get data =>
      CopyWith_Input_UniversitiesInsertInput.stub(_res);

  CopyWith_Input_UniversitiesOnConflict<TRes> get onConflict =>
      CopyWith_Input_UniversitiesOnConflict.stub(_res);
}

class Input_UniversitiesOnConflict {
  factory Input_UniversitiesOnConflict({
    required Enum_UniversitiesConstraint constraint,
    List<Enum_UniversitiesUpdateColumn>? updateColumns,
    Input_UniversitiesBoolExp? where,
  }) => Input_UniversitiesOnConflict._({
    r'constraint': constraint,
    if (updateColumns != null) r'updateColumns': updateColumns,
    if (where != null) r'where': where,
  });

  Input_UniversitiesOnConflict._(this._$data);

  factory Input_UniversitiesOnConflict.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$constraint = data['constraint'];
    result$data['constraint'] = fromJson_Enum_UniversitiesConstraint(
      (l$constraint as String),
    );
    if (data.containsKey('updateColumns')) {
      final l$updateColumns = data['updateColumns'];
      result$data['updateColumns'] = (l$updateColumns as List<dynamic>)
          .map((e) => fromJson_Enum_UniversitiesUpdateColumn((e as String)))
          .toList();
    }
    if (data.containsKey('where')) {
      final l$where = data['where'];
      result$data['where'] = l$where == null
          ? null
          : Input_UniversitiesBoolExp.fromJson(
              (l$where as Map<String, dynamic>),
            );
    }
    return Input_UniversitiesOnConflict._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_UniversitiesConstraint get constraint =>
      (_$data['constraint'] as Enum_UniversitiesConstraint);

  List<Enum_UniversitiesUpdateColumn>? get updateColumns =>
      (_$data['updateColumns'] as List<Enum_UniversitiesUpdateColumn>?);

  Input_UniversitiesBoolExp? get where =>
      (_$data['where'] as Input_UniversitiesBoolExp?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$constraint = constraint;
    result$data['constraint'] = toJson_Enum_UniversitiesConstraint(
      l$constraint,
    );
    if (_$data.containsKey('updateColumns')) {
      final l$updateColumns = updateColumns;
      result$data['updateColumns'] =
          (l$updateColumns as List<Enum_UniversitiesUpdateColumn>)
              .map((e) => toJson_Enum_UniversitiesUpdateColumn(e))
              .toList();
    }
    if (_$data.containsKey('where')) {
      final l$where = where;
      result$data['where'] = l$where?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_UniversitiesOnConflict<Input_UniversitiesOnConflict>
  get copyWith => CopyWith_Input_UniversitiesOnConflict(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UniversitiesOnConflict ||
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

abstract class CopyWith_Input_UniversitiesOnConflict<TRes> {
  factory CopyWith_Input_UniversitiesOnConflict(
    Input_UniversitiesOnConflict instance,
    TRes Function(Input_UniversitiesOnConflict) then,
  ) = _CopyWithImpl_Input_UniversitiesOnConflict;

  factory CopyWith_Input_UniversitiesOnConflict.stub(TRes res) =
      _CopyWithStubImpl_Input_UniversitiesOnConflict;

  TRes call({
    Enum_UniversitiesConstraint? constraint,
    List<Enum_UniversitiesUpdateColumn>? updateColumns,
    Input_UniversitiesBoolExp? where,
  });
  CopyWith_Input_UniversitiesBoolExp<TRes> get where;
}

class _CopyWithImpl_Input_UniversitiesOnConflict<TRes>
    implements CopyWith_Input_UniversitiesOnConflict<TRes> {
  _CopyWithImpl_Input_UniversitiesOnConflict(this._instance, this._then);

  final Input_UniversitiesOnConflict _instance;

  final TRes Function(Input_UniversitiesOnConflict) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? constraint = _undefined,
    Object? updateColumns = _undefined,
    Object? where = _undefined,
  }) => _then(
    Input_UniversitiesOnConflict._({
      ..._instance._$data,
      if (constraint != _undefined && constraint != null)
        'constraint': (constraint as Enum_UniversitiesConstraint),
      if (updateColumns != _undefined && updateColumns != null)
        'updateColumns': (updateColumns as List<Enum_UniversitiesUpdateColumn>),
      if (where != _undefined) 'where': (where as Input_UniversitiesBoolExp?),
    }),
  );

  CopyWith_Input_UniversitiesBoolExp<TRes> get where {
    final local$where = _instance.where;
    return local$where == null
        ? CopyWith_Input_UniversitiesBoolExp.stub(_then(_instance))
        : CopyWith_Input_UniversitiesBoolExp(
            local$where,
            (e) => call(where: e),
          );
  }
}

class _CopyWithStubImpl_Input_UniversitiesOnConflict<TRes>
    implements CopyWith_Input_UniversitiesOnConflict<TRes> {
  _CopyWithStubImpl_Input_UniversitiesOnConflict(this._res);

  TRes _res;

  call({
    Enum_UniversitiesConstraint? constraint,
    List<Enum_UniversitiesUpdateColumn>? updateColumns,
    Input_UniversitiesBoolExp? where,
  }) => _res;

  CopyWith_Input_UniversitiesBoolExp<TRes> get where =>
      CopyWith_Input_UniversitiesBoolExp.stub(_res);
}

class Input_UniversitiesOrderBy {
  factory Input_UniversitiesOrderBy({
    Input_CollegesAggregateOrderBy? collegesAggregate,
    Enum_OrderBy? id,
    Enum_OrderBy? name,
  }) => Input_UniversitiesOrderBy._({
    if (collegesAggregate != null) r'collegesAggregate': collegesAggregate,
    if (id != null) r'id': id,
    if (name != null) r'name': name,
  });

  Input_UniversitiesOrderBy._(this._$data);

  factory Input_UniversitiesOrderBy.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('collegesAggregate')) {
      final l$collegesAggregate = data['collegesAggregate'];
      result$data['collegesAggregate'] = l$collegesAggregate == null
          ? null
          : Input_CollegesAggregateOrderBy.fromJson(
              (l$collegesAggregate as Map<String, dynamic>),
            );
    }
    if (data.containsKey('id')) {
      final l$id = data['id'];
      result$data['id'] = l$id == null
          ? null
          : fromJson_Enum_OrderBy((l$id as String));
    }
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = l$name == null
          ? null
          : fromJson_Enum_OrderBy((l$name as String));
    }
    return Input_UniversitiesOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_CollegesAggregateOrderBy? get collegesAggregate =>
      (_$data['collegesAggregate'] as Input_CollegesAggregateOrderBy?);

  Enum_OrderBy? get id => (_$data['id'] as Enum_OrderBy?);

  Enum_OrderBy? get name => (_$data['name'] as Enum_OrderBy?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('collegesAggregate')) {
      final l$collegesAggregate = collegesAggregate;
      result$data['collegesAggregate'] = l$collegesAggregate?.toJson();
    }
    if (_$data.containsKey('id')) {
      final l$id = id;
      result$data['id'] = l$id == null ? null : toJson_Enum_OrderBy(l$id);
    }
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name == null ? null : toJson_Enum_OrderBy(l$name);
    }
    return result$data;
  }

  CopyWith_Input_UniversitiesOrderBy<Input_UniversitiesOrderBy> get copyWith =>
      CopyWith_Input_UniversitiesOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UniversitiesOrderBy ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$collegesAggregate = collegesAggregate;
    final lOther$collegesAggregate = other.collegesAggregate;
    if (_$data.containsKey('collegesAggregate') !=
        other._$data.containsKey('collegesAggregate')) {
      return false;
    }
    if (l$collegesAggregate != lOther$collegesAggregate) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$collegesAggregate = collegesAggregate;
    final l$id = id;
    final l$name = name;
    return Object.hashAll([
      _$data.containsKey('collegesAggregate') ? l$collegesAggregate : const {},
      _$data.containsKey('id') ? l$id : const {},
      _$data.containsKey('name') ? l$name : const {},
    ]);
  }
}

abstract class CopyWith_Input_UniversitiesOrderBy<TRes> {
  factory CopyWith_Input_UniversitiesOrderBy(
    Input_UniversitiesOrderBy instance,
    TRes Function(Input_UniversitiesOrderBy) then,
  ) = _CopyWithImpl_Input_UniversitiesOrderBy;

  factory CopyWith_Input_UniversitiesOrderBy.stub(TRes res) =
      _CopyWithStubImpl_Input_UniversitiesOrderBy;

  TRes call({
    Input_CollegesAggregateOrderBy? collegesAggregate,
    Enum_OrderBy? id,
    Enum_OrderBy? name,
  });
  CopyWith_Input_CollegesAggregateOrderBy<TRes> get collegesAggregate;
}

class _CopyWithImpl_Input_UniversitiesOrderBy<TRes>
    implements CopyWith_Input_UniversitiesOrderBy<TRes> {
  _CopyWithImpl_Input_UniversitiesOrderBy(this._instance, this._then);

  final Input_UniversitiesOrderBy _instance;

  final TRes Function(Input_UniversitiesOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? collegesAggregate = _undefined,
    Object? id = _undefined,
    Object? name = _undefined,
  }) => _then(
    Input_UniversitiesOrderBy._({
      ..._instance._$data,
      if (collegesAggregate != _undefined)
        'collegesAggregate':
            (collegesAggregate as Input_CollegesAggregateOrderBy?),
      if (id != _undefined) 'id': (id as Enum_OrderBy?),
      if (name != _undefined) 'name': (name as Enum_OrderBy?),
    }),
  );

  CopyWith_Input_CollegesAggregateOrderBy<TRes> get collegesAggregate {
    final local$collegesAggregate = _instance.collegesAggregate;
    return local$collegesAggregate == null
        ? CopyWith_Input_CollegesAggregateOrderBy.stub(_then(_instance))
        : CopyWith_Input_CollegesAggregateOrderBy(
            local$collegesAggregate,
            (e) => call(collegesAggregate: e),
          );
  }
}

class _CopyWithStubImpl_Input_UniversitiesOrderBy<TRes>
    implements CopyWith_Input_UniversitiesOrderBy<TRes> {
  _CopyWithStubImpl_Input_UniversitiesOrderBy(this._res);

  TRes _res;

  call({
    Input_CollegesAggregateOrderBy? collegesAggregate,
    Enum_OrderBy? id,
    Enum_OrderBy? name,
  }) => _res;

  CopyWith_Input_CollegesAggregateOrderBy<TRes> get collegesAggregate =>
      CopyWith_Input_CollegesAggregateOrderBy.stub(_res);
}

class Input_UniversitiesPkColumnsInput {
  factory Input_UniversitiesPkColumnsInput({required UuidValue id}) =>
      Input_UniversitiesPkColumnsInput._({r'id': id});

  Input_UniversitiesPkColumnsInput._(this._$data);

  factory Input_UniversitiesPkColumnsInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = stringToUuid(l$id);
    return Input_UniversitiesPkColumnsInput._(result$data);
  }

  Map<String, dynamic> _$data;

  UuidValue get id => (_$data['id'] as UuidValue);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = uuidToString(l$id);
    return result$data;
  }

  CopyWith_Input_UniversitiesPkColumnsInput<Input_UniversitiesPkColumnsInput>
  get copyWith => CopyWith_Input_UniversitiesPkColumnsInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UniversitiesPkColumnsInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    return Object.hashAll([l$id]);
  }
}

abstract class CopyWith_Input_UniversitiesPkColumnsInput<TRes> {
  factory CopyWith_Input_UniversitiesPkColumnsInput(
    Input_UniversitiesPkColumnsInput instance,
    TRes Function(Input_UniversitiesPkColumnsInput) then,
  ) = _CopyWithImpl_Input_UniversitiesPkColumnsInput;

  factory CopyWith_Input_UniversitiesPkColumnsInput.stub(TRes res) =
      _CopyWithStubImpl_Input_UniversitiesPkColumnsInput;

  TRes call({UuidValue? id});
}

class _CopyWithImpl_Input_UniversitiesPkColumnsInput<TRes>
    implements CopyWith_Input_UniversitiesPkColumnsInput<TRes> {
  _CopyWithImpl_Input_UniversitiesPkColumnsInput(this._instance, this._then);

  final Input_UniversitiesPkColumnsInput _instance;

  final TRes Function(Input_UniversitiesPkColumnsInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Input_UniversitiesPkColumnsInput._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as UuidValue),
    }),
  );
}

class _CopyWithStubImpl_Input_UniversitiesPkColumnsInput<TRes>
    implements CopyWith_Input_UniversitiesPkColumnsInput<TRes> {
  _CopyWithStubImpl_Input_UniversitiesPkColumnsInput(this._res);

  TRes _res;

  call({UuidValue? id}) => _res;
}

class Input_UniversitiesSetInput {
  factory Input_UniversitiesSetInput({String? name}) =>
      Input_UniversitiesSetInput._({if (name != null) r'name': name});

  Input_UniversitiesSetInput._(this._$data);

  factory Input_UniversitiesSetInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = (l$name as String?);
    }
    return Input_UniversitiesSetInput._(result$data);
  }

  Map<String, dynamic> _$data;

  String? get name => (_$data['name'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name;
    }
    return result$data;
  }

  CopyWith_Input_UniversitiesSetInput<Input_UniversitiesSetInput>
  get copyWith => CopyWith_Input_UniversitiesSetInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UniversitiesSetInput ||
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
    return true;
  }

  @override
  int get hashCode {
    final l$name = name;
    return Object.hashAll([_$data.containsKey('name') ? l$name : const {}]);
  }
}

abstract class CopyWith_Input_UniversitiesSetInput<TRes> {
  factory CopyWith_Input_UniversitiesSetInput(
    Input_UniversitiesSetInput instance,
    TRes Function(Input_UniversitiesSetInput) then,
  ) = _CopyWithImpl_Input_UniversitiesSetInput;

  factory CopyWith_Input_UniversitiesSetInput.stub(TRes res) =
      _CopyWithStubImpl_Input_UniversitiesSetInput;

  TRes call({String? name});
}

class _CopyWithImpl_Input_UniversitiesSetInput<TRes>
    implements CopyWith_Input_UniversitiesSetInput<TRes> {
  _CopyWithImpl_Input_UniversitiesSetInput(this._instance, this._then);

  final Input_UniversitiesSetInput _instance;

  final TRes Function(Input_UniversitiesSetInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? name = _undefined}) => _then(
    Input_UniversitiesSetInput._({
      ..._instance._$data,
      if (name != _undefined) 'name': (name as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_UniversitiesSetInput<TRes>
    implements CopyWith_Input_UniversitiesSetInput<TRes> {
  _CopyWithStubImpl_Input_UniversitiesSetInput(this._res);

  TRes _res;

  call({String? name}) => _res;
}

class Input_UniversitiesStreamCursorInput {
  factory Input_UniversitiesStreamCursorInput({
    required Input_UniversitiesStreamCursorValueInput initialValue,
    Enum_CursorOrdering? ordering,
  }) => Input_UniversitiesStreamCursorInput._({
    r'initialValue': initialValue,
    if (ordering != null) r'ordering': ordering,
  });

  Input_UniversitiesStreamCursorInput._(this._$data);

  factory Input_UniversitiesStreamCursorInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$initialValue = data['initialValue'];
    result$data['initialValue'] =
        Input_UniversitiesStreamCursorValueInput.fromJson(
          (l$initialValue as Map<String, dynamic>),
        );
    if (data.containsKey('ordering')) {
      final l$ordering = data['ordering'];
      result$data['ordering'] = l$ordering == null
          ? null
          : fromJson_Enum_CursorOrdering((l$ordering as String));
    }
    return Input_UniversitiesStreamCursorInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_UniversitiesStreamCursorValueInput get initialValue =>
      (_$data['initialValue'] as Input_UniversitiesStreamCursorValueInput);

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

  CopyWith_Input_UniversitiesStreamCursorInput<
    Input_UniversitiesStreamCursorInput
  >
  get copyWith => CopyWith_Input_UniversitiesStreamCursorInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UniversitiesStreamCursorInput ||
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

abstract class CopyWith_Input_UniversitiesStreamCursorInput<TRes> {
  factory CopyWith_Input_UniversitiesStreamCursorInput(
    Input_UniversitiesStreamCursorInput instance,
    TRes Function(Input_UniversitiesStreamCursorInput) then,
  ) = _CopyWithImpl_Input_UniversitiesStreamCursorInput;

  factory CopyWith_Input_UniversitiesStreamCursorInput.stub(TRes res) =
      _CopyWithStubImpl_Input_UniversitiesStreamCursorInput;

  TRes call({
    Input_UniversitiesStreamCursorValueInput? initialValue,
    Enum_CursorOrdering? ordering,
  });
  CopyWith_Input_UniversitiesStreamCursorValueInput<TRes> get initialValue;
}

class _CopyWithImpl_Input_UniversitiesStreamCursorInput<TRes>
    implements CopyWith_Input_UniversitiesStreamCursorInput<TRes> {
  _CopyWithImpl_Input_UniversitiesStreamCursorInput(this._instance, this._then);

  final Input_UniversitiesStreamCursorInput _instance;

  final TRes Function(Input_UniversitiesStreamCursorInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? initialValue = _undefined,
    Object? ordering = _undefined,
  }) => _then(
    Input_UniversitiesStreamCursorInput._({
      ..._instance._$data,
      if (initialValue != _undefined && initialValue != null)
        'initialValue':
            (initialValue as Input_UniversitiesStreamCursorValueInput),
      if (ordering != _undefined)
        'ordering': (ordering as Enum_CursorOrdering?),
    }),
  );

  CopyWith_Input_UniversitiesStreamCursorValueInput<TRes> get initialValue {
    final local$initialValue = _instance.initialValue;
    return CopyWith_Input_UniversitiesStreamCursorValueInput(
      local$initialValue,
      (e) => call(initialValue: e),
    );
  }
}

class _CopyWithStubImpl_Input_UniversitiesStreamCursorInput<TRes>
    implements CopyWith_Input_UniversitiesStreamCursorInput<TRes> {
  _CopyWithStubImpl_Input_UniversitiesStreamCursorInput(this._res);

  TRes _res;

  call({
    Input_UniversitiesStreamCursorValueInput? initialValue,
    Enum_CursorOrdering? ordering,
  }) => _res;

  CopyWith_Input_UniversitiesStreamCursorValueInput<TRes> get initialValue =>
      CopyWith_Input_UniversitiesStreamCursorValueInput.stub(_res);
}

class Input_UniversitiesStreamCursorValueInput {
  factory Input_UniversitiesStreamCursorValueInput({
    UuidValue? id,
    String? name,
  }) => Input_UniversitiesStreamCursorValueInput._({
    if (id != null) r'id': id,
    if (name != null) r'name': name,
  });

  Input_UniversitiesStreamCursorValueInput._(this._$data);

  factory Input_UniversitiesStreamCursorValueInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('id')) {
      final l$id = data['id'];
      result$data['id'] = l$id == null ? null : stringToUuid(l$id);
    }
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = (l$name as String?);
    }
    return Input_UniversitiesStreamCursorValueInput._(result$data);
  }

  Map<String, dynamic> _$data;

  UuidValue? get id => (_$data['id'] as UuidValue?);

  String? get name => (_$data['name'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('id')) {
      final l$id = id;
      result$data['id'] = l$id == null ? null : uuidToString(l$id);
    }
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name;
    }
    return result$data;
  }

  CopyWith_Input_UniversitiesStreamCursorValueInput<
    Input_UniversitiesStreamCursorValueInput
  >
  get copyWith =>
      CopyWith_Input_UniversitiesStreamCursorValueInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UniversitiesStreamCursorValueInput ||
        runtimeType != other.runtimeType) {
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
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    return Object.hashAll([
      _$data.containsKey('id') ? l$id : const {},
      _$data.containsKey('name') ? l$name : const {},
    ]);
  }
}

abstract class CopyWith_Input_UniversitiesStreamCursorValueInput<TRes> {
  factory CopyWith_Input_UniversitiesStreamCursorValueInput(
    Input_UniversitiesStreamCursorValueInput instance,
    TRes Function(Input_UniversitiesStreamCursorValueInput) then,
  ) = _CopyWithImpl_Input_UniversitiesStreamCursorValueInput;

  factory CopyWith_Input_UniversitiesStreamCursorValueInput.stub(TRes res) =
      _CopyWithStubImpl_Input_UniversitiesStreamCursorValueInput;

  TRes call({UuidValue? id, String? name});
}

class _CopyWithImpl_Input_UniversitiesStreamCursorValueInput<TRes>
    implements CopyWith_Input_UniversitiesStreamCursorValueInput<TRes> {
  _CopyWithImpl_Input_UniversitiesStreamCursorValueInput(
    this._instance,
    this._then,
  );

  final Input_UniversitiesStreamCursorValueInput _instance;

  final TRes Function(Input_UniversitiesStreamCursorValueInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? name = _undefined}) => _then(
    Input_UniversitiesStreamCursorValueInput._({
      ..._instance._$data,
      if (id != _undefined) 'id': (id as UuidValue?),
      if (name != _undefined) 'name': (name as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_UniversitiesStreamCursorValueInput<TRes>
    implements CopyWith_Input_UniversitiesStreamCursorValueInput<TRes> {
  _CopyWithStubImpl_Input_UniversitiesStreamCursorValueInput(this._res);

  TRes _res;

  call({UuidValue? id, String? name}) => _res;
}

class Input_UniversitiesUpdates {
  factory Input_UniversitiesUpdates({
    Input_UniversitiesSetInput? $_set,
    required Input_UniversitiesBoolExp where,
  }) => Input_UniversitiesUpdates._({
    if ($_set != null) r'_set': $_set,
    r'where': where,
  });

  Input_UniversitiesUpdates._(this._$data);

  factory Input_UniversitiesUpdates.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('_set')) {
      final l$$_set = data['_set'];
      result$data['_set'] = l$$_set == null
          ? null
          : Input_UniversitiesSetInput.fromJson(
              (l$$_set as Map<String, dynamic>),
            );
    }
    final l$where = data['where'];
    result$data['where'] = Input_UniversitiesBoolExp.fromJson(
      (l$where as Map<String, dynamic>),
    );
    return Input_UniversitiesUpdates._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_UniversitiesSetInput? get $_set =>
      (_$data['_set'] as Input_UniversitiesSetInput?);

  Input_UniversitiesBoolExp get where =>
      (_$data['where'] as Input_UniversitiesBoolExp);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('_set')) {
      final l$$_set = $_set;
      result$data['_set'] = l$$_set?.toJson();
    }
    final l$where = where;
    result$data['where'] = l$where.toJson();
    return result$data;
  }

  CopyWith_Input_UniversitiesUpdates<Input_UniversitiesUpdates> get copyWith =>
      CopyWith_Input_UniversitiesUpdates(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UniversitiesUpdates ||
        runtimeType != other.runtimeType) {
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
    final l$$_set = $_set;
    final l$where = where;
    return Object.hashAll([
      _$data.containsKey('_set') ? l$$_set : const {},
      l$where,
    ]);
  }
}

abstract class CopyWith_Input_UniversitiesUpdates<TRes> {
  factory CopyWith_Input_UniversitiesUpdates(
    Input_UniversitiesUpdates instance,
    TRes Function(Input_UniversitiesUpdates) then,
  ) = _CopyWithImpl_Input_UniversitiesUpdates;

  factory CopyWith_Input_UniversitiesUpdates.stub(TRes res) =
      _CopyWithStubImpl_Input_UniversitiesUpdates;

  TRes call({
    Input_UniversitiesSetInput? $_set,
    Input_UniversitiesBoolExp? where,
  });
  CopyWith_Input_UniversitiesSetInput<TRes> get $_set;
  CopyWith_Input_UniversitiesBoolExp<TRes> get where;
}

class _CopyWithImpl_Input_UniversitiesUpdates<TRes>
    implements CopyWith_Input_UniversitiesUpdates<TRes> {
  _CopyWithImpl_Input_UniversitiesUpdates(this._instance, this._then);

  final Input_UniversitiesUpdates _instance;

  final TRes Function(Input_UniversitiesUpdates) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? $_set = _undefined, Object? where = _undefined}) => _then(
    Input_UniversitiesUpdates._({
      ..._instance._$data,
      if ($_set != _undefined) '_set': ($_set as Input_UniversitiesSetInput?),
      if (where != _undefined && where != null)
        'where': (where as Input_UniversitiesBoolExp),
    }),
  );

  CopyWith_Input_UniversitiesSetInput<TRes> get $_set {
    final local$$_set = _instance.$_set;
    return local$$_set == null
        ? CopyWith_Input_UniversitiesSetInput.stub(_then(_instance))
        : CopyWith_Input_UniversitiesSetInput(
            local$$_set,
            (e) => call($_set: e),
          );
  }

  CopyWith_Input_UniversitiesBoolExp<TRes> get where {
    final local$where = _instance.where;
    return CopyWith_Input_UniversitiesBoolExp(
      local$where,
      (e) => call(where: e),
    );
  }
}

class _CopyWithStubImpl_Input_UniversitiesUpdates<TRes>
    implements CopyWith_Input_UniversitiesUpdates<TRes> {
  _CopyWithStubImpl_Input_UniversitiesUpdates(this._res);

  TRes _res;

  call({Input_UniversitiesSetInput? $_set, Input_UniversitiesBoolExp? where}) =>
      _res;

  CopyWith_Input_UniversitiesSetInput<TRes> get $_set =>
      CopyWith_Input_UniversitiesSetInput.stub(_res);

  CopyWith_Input_UniversitiesBoolExp<TRes> get where =>
      CopyWith_Input_UniversitiesBoolExp.stub(_res);
}

class Input_UsersFcmTokensAggregateOrderBy {
  factory Input_UsersFcmTokensAggregateOrderBy({
    Enum_OrderBy? count,
    Input_UsersFcmTokensMaxOrderBy? max,
    Input_UsersFcmTokensMinOrderBy? min,
  }) => Input_UsersFcmTokensAggregateOrderBy._({
    if (count != null) r'count': count,
    if (max != null) r'max': max,
    if (min != null) r'min': min,
  });

  Input_UsersFcmTokensAggregateOrderBy._(this._$data);

  factory Input_UsersFcmTokensAggregateOrderBy.fromJson(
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
          : Input_UsersFcmTokensMaxOrderBy.fromJson(
              (l$max as Map<String, dynamic>),
            );
    }
    if (data.containsKey('min')) {
      final l$min = data['min'];
      result$data['min'] = l$min == null
          ? null
          : Input_UsersFcmTokensMinOrderBy.fromJson(
              (l$min as Map<String, dynamic>),
            );
    }
    return Input_UsersFcmTokensAggregateOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OrderBy? get count => (_$data['count'] as Enum_OrderBy?);

  Input_UsersFcmTokensMaxOrderBy? get max =>
      (_$data['max'] as Input_UsersFcmTokensMaxOrderBy?);

  Input_UsersFcmTokensMinOrderBy? get min =>
      (_$data['min'] as Input_UsersFcmTokensMinOrderBy?);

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

  CopyWith_Input_UsersFcmTokensAggregateOrderBy<
    Input_UsersFcmTokensAggregateOrderBy
  >
  get copyWith => CopyWith_Input_UsersFcmTokensAggregateOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UsersFcmTokensAggregateOrderBy ||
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

abstract class CopyWith_Input_UsersFcmTokensAggregateOrderBy<TRes> {
  factory CopyWith_Input_UsersFcmTokensAggregateOrderBy(
    Input_UsersFcmTokensAggregateOrderBy instance,
    TRes Function(Input_UsersFcmTokensAggregateOrderBy) then,
  ) = _CopyWithImpl_Input_UsersFcmTokensAggregateOrderBy;

  factory CopyWith_Input_UsersFcmTokensAggregateOrderBy.stub(TRes res) =
      _CopyWithStubImpl_Input_UsersFcmTokensAggregateOrderBy;

  TRes call({
    Enum_OrderBy? count,
    Input_UsersFcmTokensMaxOrderBy? max,
    Input_UsersFcmTokensMinOrderBy? min,
  });
  CopyWith_Input_UsersFcmTokensMaxOrderBy<TRes> get max;
  CopyWith_Input_UsersFcmTokensMinOrderBy<TRes> get min;
}

class _CopyWithImpl_Input_UsersFcmTokensAggregateOrderBy<TRes>
    implements CopyWith_Input_UsersFcmTokensAggregateOrderBy<TRes> {
  _CopyWithImpl_Input_UsersFcmTokensAggregateOrderBy(
    this._instance,
    this._then,
  );

  final Input_UsersFcmTokensAggregateOrderBy _instance;

  final TRes Function(Input_UsersFcmTokensAggregateOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? count = _undefined,
    Object? max = _undefined,
    Object? min = _undefined,
  }) => _then(
    Input_UsersFcmTokensAggregateOrderBy._({
      ..._instance._$data,
      if (count != _undefined) 'count': (count as Enum_OrderBy?),
      if (max != _undefined) 'max': (max as Input_UsersFcmTokensMaxOrderBy?),
      if (min != _undefined) 'min': (min as Input_UsersFcmTokensMinOrderBy?),
    }),
  );

  CopyWith_Input_UsersFcmTokensMaxOrderBy<TRes> get max {
    final local$max = _instance.max;
    return local$max == null
        ? CopyWith_Input_UsersFcmTokensMaxOrderBy.stub(_then(_instance))
        : CopyWith_Input_UsersFcmTokensMaxOrderBy(
            local$max,
            (e) => call(max: e),
          );
  }

  CopyWith_Input_UsersFcmTokensMinOrderBy<TRes> get min {
    final local$min = _instance.min;
    return local$min == null
        ? CopyWith_Input_UsersFcmTokensMinOrderBy.stub(_then(_instance))
        : CopyWith_Input_UsersFcmTokensMinOrderBy(
            local$min,
            (e) => call(min: e),
          );
  }
}

class _CopyWithStubImpl_Input_UsersFcmTokensAggregateOrderBy<TRes>
    implements CopyWith_Input_UsersFcmTokensAggregateOrderBy<TRes> {
  _CopyWithStubImpl_Input_UsersFcmTokensAggregateOrderBy(this._res);

  TRes _res;

  call({
    Enum_OrderBy? count,
    Input_UsersFcmTokensMaxOrderBy? max,
    Input_UsersFcmTokensMinOrderBy? min,
  }) => _res;

  CopyWith_Input_UsersFcmTokensMaxOrderBy<TRes> get max =>
      CopyWith_Input_UsersFcmTokensMaxOrderBy.stub(_res);

  CopyWith_Input_UsersFcmTokensMinOrderBy<TRes> get min =>
      CopyWith_Input_UsersFcmTokensMinOrderBy.stub(_res);
}

class Input_UsersFcmTokensArrRelInsertInput {
  factory Input_UsersFcmTokensArrRelInsertInput({
    required List<Input_UsersFcmTokensInsertInput> data,
    Input_UsersFcmTokensOnConflict? onConflict,
  }) => Input_UsersFcmTokensArrRelInsertInput._({
    r'data': data,
    if (onConflict != null) r'onConflict': onConflict,
  });

  Input_UsersFcmTokensArrRelInsertInput._(this._$data);

  factory Input_UsersFcmTokensArrRelInsertInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$data = data['data'];
    result$data['data'] = (l$data as List<dynamic>)
        .map(
          (e) => Input_UsersFcmTokensInsertInput.fromJson(
            (e as Map<String, dynamic>),
          ),
        )
        .toList();
    if (data.containsKey('onConflict')) {
      final l$onConflict = data['onConflict'];
      result$data['onConflict'] = l$onConflict == null
          ? null
          : Input_UsersFcmTokensOnConflict.fromJson(
              (l$onConflict as Map<String, dynamic>),
            );
    }
    return Input_UsersFcmTokensArrRelInsertInput._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_UsersFcmTokensInsertInput> get data =>
      (_$data['data'] as List<Input_UsersFcmTokensInsertInput>);

  Input_UsersFcmTokensOnConflict? get onConflict =>
      (_$data['onConflict'] as Input_UsersFcmTokensOnConflict?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$data = data;
    result$data['data'] = l$data.map((e) => e.toJson()).toList();
    if (_$data.containsKey('onConflict')) {
      final l$onConflict = onConflict;
      result$data['onConflict'] = l$onConflict?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_UsersFcmTokensArrRelInsertInput<
    Input_UsersFcmTokensArrRelInsertInput
  >
  get copyWith =>
      CopyWith_Input_UsersFcmTokensArrRelInsertInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UsersFcmTokensArrRelInsertInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$data = data;
    final lOther$data = other.data;
    if (l$data.length != lOther$data.length) {
      return false;
    }
    for (int i = 0; i < l$data.length; i++) {
      final l$data$entry = l$data[i];
      final lOther$data$entry = lOther$data[i];
      if (l$data$entry != lOther$data$entry) {
        return false;
      }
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
      Object.hashAll(l$data.map((v) => v)),
      _$data.containsKey('onConflict') ? l$onConflict : const {},
    ]);
  }
}

abstract class CopyWith_Input_UsersFcmTokensArrRelInsertInput<TRes> {
  factory CopyWith_Input_UsersFcmTokensArrRelInsertInput(
    Input_UsersFcmTokensArrRelInsertInput instance,
    TRes Function(Input_UsersFcmTokensArrRelInsertInput) then,
  ) = _CopyWithImpl_Input_UsersFcmTokensArrRelInsertInput;

  factory CopyWith_Input_UsersFcmTokensArrRelInsertInput.stub(TRes res) =
      _CopyWithStubImpl_Input_UsersFcmTokensArrRelInsertInput;

  TRes call({
    List<Input_UsersFcmTokensInsertInput>? data,
    Input_UsersFcmTokensOnConflict? onConflict,
  });
  TRes data(
    Iterable<Input_UsersFcmTokensInsertInput> Function(
      Iterable<
        CopyWith_Input_UsersFcmTokensInsertInput<
          Input_UsersFcmTokensInsertInput
        >
      >,
    )
    _fn,
  );
  CopyWith_Input_UsersFcmTokensOnConflict<TRes> get onConflict;
}

class _CopyWithImpl_Input_UsersFcmTokensArrRelInsertInput<TRes>
    implements CopyWith_Input_UsersFcmTokensArrRelInsertInput<TRes> {
  _CopyWithImpl_Input_UsersFcmTokensArrRelInsertInput(
    this._instance,
    this._then,
  );

  final Input_UsersFcmTokensArrRelInsertInput _instance;

  final TRes Function(Input_UsersFcmTokensArrRelInsertInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? data = _undefined, Object? onConflict = _undefined}) =>
      _then(
        Input_UsersFcmTokensArrRelInsertInput._({
          ..._instance._$data,
          if (data != _undefined && data != null)
            'data': (data as List<Input_UsersFcmTokensInsertInput>),
          if (onConflict != _undefined)
            'onConflict': (onConflict as Input_UsersFcmTokensOnConflict?),
        }),
      );

  TRes data(
    Iterable<Input_UsersFcmTokensInsertInput> Function(
      Iterable<
        CopyWith_Input_UsersFcmTokensInsertInput<
          Input_UsersFcmTokensInsertInput
        >
      >,
    )
    _fn,
  ) => call(
    data: _fn(
      _instance.data.map(
        (e) => CopyWith_Input_UsersFcmTokensInsertInput(e, (i) => i),
      ),
    ).toList(),
  );

  CopyWith_Input_UsersFcmTokensOnConflict<TRes> get onConflict {
    final local$onConflict = _instance.onConflict;
    return local$onConflict == null
        ? CopyWith_Input_UsersFcmTokensOnConflict.stub(_then(_instance))
        : CopyWith_Input_UsersFcmTokensOnConflict(
            local$onConflict,
            (e) => call(onConflict: e),
          );
  }
}

class _CopyWithStubImpl_Input_UsersFcmTokensArrRelInsertInput<TRes>
    implements CopyWith_Input_UsersFcmTokensArrRelInsertInput<TRes> {
  _CopyWithStubImpl_Input_UsersFcmTokensArrRelInsertInput(this._res);

  TRes _res;

  call({
    List<Input_UsersFcmTokensInsertInput>? data,
    Input_UsersFcmTokensOnConflict? onConflict,
  }) => _res;

  data(_fn) => _res;

  CopyWith_Input_UsersFcmTokensOnConflict<TRes> get onConflict =>
      CopyWith_Input_UsersFcmTokensOnConflict.stub(_res);
}

class Input_UsersFcmTokensBoolExp {
  factory Input_UsersFcmTokensBoolExp({
    List<Input_UsersFcmTokensBoolExp>? $_and,
    Input_UsersFcmTokensBoolExp? $_not,
    List<Input_UsersFcmTokensBoolExp>? $_or,
    Input_TimestamptzComparisonExp? createdAt,
    Input_StringComparisonExp? token,
    Input_UuidComparisonExp? uid,
    Input_AuthUsersDataBoolExp? user,
  }) => Input_UsersFcmTokensBoolExp._({
    if ($_and != null) r'_and': $_and,
    if ($_not != null) r'_not': $_not,
    if ($_or != null) r'_or': $_or,
    if (createdAt != null) r'createdAt': createdAt,
    if (token != null) r'token': token,
    if (uid != null) r'uid': uid,
    if (user != null) r'user': user,
  });

  Input_UsersFcmTokensBoolExp._(this._$data);

  factory Input_UsersFcmTokensBoolExp.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('_and')) {
      final l$$_and = data['_and'];
      result$data['_and'] = (l$$_and as List<dynamic>?)
          ?.map(
            (e) => Input_UsersFcmTokensBoolExp.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('_not')) {
      final l$$_not = data['_not'];
      result$data['_not'] = l$$_not == null
          ? null
          : Input_UsersFcmTokensBoolExp.fromJson(
              (l$$_not as Map<String, dynamic>),
            );
    }
    if (data.containsKey('_or')) {
      final l$$_or = data['_or'];
      result$data['_or'] = (l$$_or as List<dynamic>?)
          ?.map(
            (e) => Input_UsersFcmTokensBoolExp.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('createdAt')) {
      final l$createdAt = data['createdAt'];
      result$data['createdAt'] = l$createdAt == null
          ? null
          : Input_TimestamptzComparisonExp.fromJson(
              (l$createdAt as Map<String, dynamic>),
            );
    }
    if (data.containsKey('token')) {
      final l$token = data['token'];
      result$data['token'] = l$token == null
          ? null
          : Input_StringComparisonExp.fromJson(
              (l$token as Map<String, dynamic>),
            );
    }
    if (data.containsKey('uid')) {
      final l$uid = data['uid'];
      result$data['uid'] = l$uid == null
          ? null
          : Input_UuidComparisonExp.fromJson((l$uid as Map<String, dynamic>));
    }
    if (data.containsKey('user')) {
      final l$user = data['user'];
      result$data['user'] = l$user == null
          ? null
          : Input_AuthUsersDataBoolExp.fromJson(
              (l$user as Map<String, dynamic>),
            );
    }
    return Input_UsersFcmTokensBoolExp._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_UsersFcmTokensBoolExp>? get $_and =>
      (_$data['_and'] as List<Input_UsersFcmTokensBoolExp>?);

  Input_UsersFcmTokensBoolExp? get $_not =>
      (_$data['_not'] as Input_UsersFcmTokensBoolExp?);

  List<Input_UsersFcmTokensBoolExp>? get $_or =>
      (_$data['_or'] as List<Input_UsersFcmTokensBoolExp>?);

  Input_TimestamptzComparisonExp? get createdAt =>
      (_$data['createdAt'] as Input_TimestamptzComparisonExp?);

  Input_StringComparisonExp? get token =>
      (_$data['token'] as Input_StringComparisonExp?);

  Input_UuidComparisonExp? get uid =>
      (_$data['uid'] as Input_UuidComparisonExp?);

  Input_AuthUsersDataBoolExp? get user =>
      (_$data['user'] as Input_AuthUsersDataBoolExp?);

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
    if (_$data.containsKey('createdAt')) {
      final l$createdAt = createdAt;
      result$data['createdAt'] = l$createdAt?.toJson();
    }
    if (_$data.containsKey('token')) {
      final l$token = token;
      result$data['token'] = l$token?.toJson();
    }
    if (_$data.containsKey('uid')) {
      final l$uid = uid;
      result$data['uid'] = l$uid?.toJson();
    }
    if (_$data.containsKey('user')) {
      final l$user = user;
      result$data['user'] = l$user?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_UsersFcmTokensBoolExp<Input_UsersFcmTokensBoolExp>
  get copyWith => CopyWith_Input_UsersFcmTokensBoolExp(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_UsersFcmTokensBoolExp ||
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
    final l$createdAt = createdAt;
    final lOther$createdAt = other.createdAt;
    if (_$data.containsKey('createdAt') !=
        other._$data.containsKey('createdAt')) {
      return false;
    }
    if (l$createdAt != lOther$createdAt) {
      return false;
    }
    final l$token = token;
    final lOther$token = other.token;
    if (_$data.containsKey('token') != other._$data.containsKey('token')) {
      return false;
    }
    if (l$token != lOther$token) {
      return false;
    }
    final l$uid = uid;
    final lOther$uid = other.uid;
    if (_$data.containsKey('uid') != other._$data.containsKey('uid')) {
      return false;
    }
    if (l$uid != lOther$uid) {
      return false;
    }
    final l$user = user;
    final lOther$user = other.user;
    if (_$data.containsKey('user') != other._$data.containsKey('user')) {
      return false;
    }
    if (l$user != lOther$user) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$$_and = $_and;
    final l$$_not = $_not;
    final l$$_or = $_or;
    final l$createdAt = createdAt;
    final l$token = token;
    final l$uid = uid;
    final l$user = user;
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
      _$data.containsKey('createdAt') ? l$createdAt : const {},
      _$data.containsKey('token') ? l$token : const {},
      _$data.containsKey('uid') ? l$uid : const {},
      _$data.containsKey('user') ? l$user : const {},
    ]);
  }
}
