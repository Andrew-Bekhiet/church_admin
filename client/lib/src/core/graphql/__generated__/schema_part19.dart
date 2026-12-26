// Part 19 of the schema
part of "schema.graphql.dart";

class _CopyWithImpl_Input_DisciplinesInsertInput<TRes>
    implements CopyWith_Input_DisciplinesInsertInput<TRes> {
  _CopyWithImpl_Input_DisciplinesInsertInput(this._instance, this._then);

  final Input_DisciplinesInsertInput _instance;

  final TRes Function(Input_DisciplinesInsertInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? college = _undefined,
    Object? collegeId = _undefined,
    Object? name = _undefined,
    Object? persons = _undefined,
    Object? qualification = _undefined,
    Object? qualificationId = _undefined,
  }) => _then(
    Input_DisciplinesInsertInput._({
      ..._instance._$data,
      if (college != _undefined)
        'college': (college as Input_CollegesObjRelInsertInput?),
      if (collegeId != _undefined) 'collegeId': (collegeId as UuidValue?),
      if (name != _undefined) 'name': (name as String?),
      if (persons != _undefined)
        'persons': (persons as Input_PersonsArrRelInsertInput?),
      if (qualification != _undefined)
        'qualification':
            (qualification as Input_QualificationsObjRelInsertInput?),
      if (qualificationId != _undefined)
        'qualificationId': (qualificationId as UuidValue?),
    }),
  );

  CopyWith_Input_CollegesObjRelInsertInput<TRes> get college {
    final local$college = _instance.college;
    return local$college == null
        ? CopyWith_Input_CollegesObjRelInsertInput.stub(_then(_instance))
        : CopyWith_Input_CollegesObjRelInsertInput(
            local$college,
            (e) => call(college: e),
          );
  }

  CopyWith_Input_PersonsArrRelInsertInput<TRes> get persons {
    final local$persons = _instance.persons;
    return local$persons == null
        ? CopyWith_Input_PersonsArrRelInsertInput.stub(_then(_instance))
        : CopyWith_Input_PersonsArrRelInsertInput(
            local$persons,
            (e) => call(persons: e),
          );
  }

  CopyWith_Input_QualificationsObjRelInsertInput<TRes> get qualification {
    final local$qualification = _instance.qualification;
    return local$qualification == null
        ? CopyWith_Input_QualificationsObjRelInsertInput.stub(_then(_instance))
        : CopyWith_Input_QualificationsObjRelInsertInput(
            local$qualification,
            (e) => call(qualification: e),
          );
  }
}

class _CopyWithStubImpl_Input_DisciplinesInsertInput<TRes>
    implements CopyWith_Input_DisciplinesInsertInput<TRes> {
  _CopyWithStubImpl_Input_DisciplinesInsertInput(this._res);

  TRes _res;

  call({
    Input_CollegesObjRelInsertInput? college,
    UuidValue? collegeId,
    String? name,
    Input_PersonsArrRelInsertInput? persons,
    Input_QualificationsObjRelInsertInput? qualification,
    UuidValue? qualificationId,
  }) => _res;

  CopyWith_Input_CollegesObjRelInsertInput<TRes> get college =>
      CopyWith_Input_CollegesObjRelInsertInput.stub(_res);

  CopyWith_Input_PersonsArrRelInsertInput<TRes> get persons =>
      CopyWith_Input_PersonsArrRelInsertInput.stub(_res);

  CopyWith_Input_QualificationsObjRelInsertInput<TRes> get qualification =>
      CopyWith_Input_QualificationsObjRelInsertInput.stub(_res);
}

class Input_DisciplinesObjRelInsertInput {
  factory Input_DisciplinesObjRelInsertInput({
    required Input_DisciplinesInsertInput data,
    Input_DisciplinesOnConflict? onConflict,
  }) => Input_DisciplinesObjRelInsertInput._({
    r'data': data,
    if (onConflict != null) r'onConflict': onConflict,
  });

  Input_DisciplinesObjRelInsertInput._(this._$data);

  factory Input_DisciplinesObjRelInsertInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$data = data['data'];
    result$data['data'] = Input_DisciplinesInsertInput.fromJson(
      (l$data as Map<String, dynamic>),
    );
    if (data.containsKey('onConflict')) {
      final l$onConflict = data['onConflict'];
      result$data['onConflict'] = l$onConflict == null
          ? null
          : Input_DisciplinesOnConflict.fromJson(
              (l$onConflict as Map<String, dynamic>),
            );
    }
    return Input_DisciplinesObjRelInsertInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_DisciplinesInsertInput get data =>
      (_$data['data'] as Input_DisciplinesInsertInput);

  Input_DisciplinesOnConflict? get onConflict =>
      (_$data['onConflict'] as Input_DisciplinesOnConflict?);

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

  CopyWith_Input_DisciplinesObjRelInsertInput<
    Input_DisciplinesObjRelInsertInput
  >
  get copyWith => CopyWith_Input_DisciplinesObjRelInsertInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DisciplinesObjRelInsertInput ||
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

abstract class CopyWith_Input_DisciplinesObjRelInsertInput<TRes> {
  factory CopyWith_Input_DisciplinesObjRelInsertInput(
    Input_DisciplinesObjRelInsertInput instance,
    TRes Function(Input_DisciplinesObjRelInsertInput) then,
  ) = _CopyWithImpl_Input_DisciplinesObjRelInsertInput;

  factory CopyWith_Input_DisciplinesObjRelInsertInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DisciplinesObjRelInsertInput;

  TRes call({
    Input_DisciplinesInsertInput? data,
    Input_DisciplinesOnConflict? onConflict,
  });
  CopyWith_Input_DisciplinesInsertInput<TRes> get data;
  CopyWith_Input_DisciplinesOnConflict<TRes> get onConflict;
}

class _CopyWithImpl_Input_DisciplinesObjRelInsertInput<TRes>
    implements CopyWith_Input_DisciplinesObjRelInsertInput<TRes> {
  _CopyWithImpl_Input_DisciplinesObjRelInsertInput(this._instance, this._then);

  final Input_DisciplinesObjRelInsertInput _instance;

  final TRes Function(Input_DisciplinesObjRelInsertInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? data = _undefined, Object? onConflict = _undefined}) =>
      _then(
        Input_DisciplinesObjRelInsertInput._({
          ..._instance._$data,
          if (data != _undefined && data != null)
            'data': (data as Input_DisciplinesInsertInput),
          if (onConflict != _undefined)
            'onConflict': (onConflict as Input_DisciplinesOnConflict?),
        }),
      );

  CopyWith_Input_DisciplinesInsertInput<TRes> get data {
    final local$data = _instance.data;
    return CopyWith_Input_DisciplinesInsertInput(
      local$data,
      (e) => call(data: e),
    );
  }

  CopyWith_Input_DisciplinesOnConflict<TRes> get onConflict {
    final local$onConflict = _instance.onConflict;
    return local$onConflict == null
        ? CopyWith_Input_DisciplinesOnConflict.stub(_then(_instance))
        : CopyWith_Input_DisciplinesOnConflict(
            local$onConflict,
            (e) => call(onConflict: e),
          );
  }
}

class _CopyWithStubImpl_Input_DisciplinesObjRelInsertInput<TRes>
    implements CopyWith_Input_DisciplinesObjRelInsertInput<TRes> {
  _CopyWithStubImpl_Input_DisciplinesObjRelInsertInput(this._res);

  TRes _res;

  call({
    Input_DisciplinesInsertInput? data,
    Input_DisciplinesOnConflict? onConflict,
  }) => _res;

  CopyWith_Input_DisciplinesInsertInput<TRes> get data =>
      CopyWith_Input_DisciplinesInsertInput.stub(_res);

  CopyWith_Input_DisciplinesOnConflict<TRes> get onConflict =>
      CopyWith_Input_DisciplinesOnConflict.stub(_res);
}

class Input_DisciplinesOnConflict {
  factory Input_DisciplinesOnConflict({
    required Enum_DisciplinesConstraint constraint,
    List<Enum_DisciplinesUpdateColumn>? updateColumns,
    Input_DisciplinesBoolExp? where,
  }) => Input_DisciplinesOnConflict._({
    r'constraint': constraint,
    if (updateColumns != null) r'updateColumns': updateColumns,
    if (where != null) r'where': where,
  });

  Input_DisciplinesOnConflict._(this._$data);

  factory Input_DisciplinesOnConflict.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$constraint = data['constraint'];
    result$data['constraint'] = fromJson_Enum_DisciplinesConstraint(
      (l$constraint as String),
    );
    if (data.containsKey('updateColumns')) {
      final l$updateColumns = data['updateColumns'];
      result$data['updateColumns'] = (l$updateColumns as List<dynamic>)
          .map((e) => fromJson_Enum_DisciplinesUpdateColumn((e as String)))
          .toList();
    }
    if (data.containsKey('where')) {
      final l$where = data['where'];
      result$data['where'] = l$where == null
          ? null
          : Input_DisciplinesBoolExp.fromJson(
              (l$where as Map<String, dynamic>),
            );
    }
    return Input_DisciplinesOnConflict._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_DisciplinesConstraint get constraint =>
      (_$data['constraint'] as Enum_DisciplinesConstraint);

  List<Enum_DisciplinesUpdateColumn>? get updateColumns =>
      (_$data['updateColumns'] as List<Enum_DisciplinesUpdateColumn>?);

  Input_DisciplinesBoolExp? get where =>
      (_$data['where'] as Input_DisciplinesBoolExp?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$constraint = constraint;
    result$data['constraint'] = toJson_Enum_DisciplinesConstraint(l$constraint);
    if (_$data.containsKey('updateColumns')) {
      final l$updateColumns = updateColumns;
      result$data['updateColumns'] =
          (l$updateColumns as List<Enum_DisciplinesUpdateColumn>)
              .map((e) => toJson_Enum_DisciplinesUpdateColumn(e))
              .toList();
    }
    if (_$data.containsKey('where')) {
      final l$where = where;
      result$data['where'] = l$where?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_DisciplinesOnConflict<Input_DisciplinesOnConflict>
  get copyWith => CopyWith_Input_DisciplinesOnConflict(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DisciplinesOnConflict ||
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

abstract class CopyWith_Input_DisciplinesOnConflict<TRes> {
  factory CopyWith_Input_DisciplinesOnConflict(
    Input_DisciplinesOnConflict instance,
    TRes Function(Input_DisciplinesOnConflict) then,
  ) = _CopyWithImpl_Input_DisciplinesOnConflict;

  factory CopyWith_Input_DisciplinesOnConflict.stub(TRes res) =
      _CopyWithStubImpl_Input_DisciplinesOnConflict;

  TRes call({
    Enum_DisciplinesConstraint? constraint,
    List<Enum_DisciplinesUpdateColumn>? updateColumns,
    Input_DisciplinesBoolExp? where,
  });
  CopyWith_Input_DisciplinesBoolExp<TRes> get where;
}

class _CopyWithImpl_Input_DisciplinesOnConflict<TRes>
    implements CopyWith_Input_DisciplinesOnConflict<TRes> {
  _CopyWithImpl_Input_DisciplinesOnConflict(this._instance, this._then);

  final Input_DisciplinesOnConflict _instance;

  final TRes Function(Input_DisciplinesOnConflict) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? constraint = _undefined,
    Object? updateColumns = _undefined,
    Object? where = _undefined,
  }) => _then(
    Input_DisciplinesOnConflict._({
      ..._instance._$data,
      if (constraint != _undefined && constraint != null)
        'constraint': (constraint as Enum_DisciplinesConstraint),
      if (updateColumns != _undefined && updateColumns != null)
        'updateColumns': (updateColumns as List<Enum_DisciplinesUpdateColumn>),
      if (where != _undefined) 'where': (where as Input_DisciplinesBoolExp?),
    }),
  );

  CopyWith_Input_DisciplinesBoolExp<TRes> get where {
    final local$where = _instance.where;
    return local$where == null
        ? CopyWith_Input_DisciplinesBoolExp.stub(_then(_instance))
        : CopyWith_Input_DisciplinesBoolExp(local$where, (e) => call(where: e));
  }
}

class _CopyWithStubImpl_Input_DisciplinesOnConflict<TRes>
    implements CopyWith_Input_DisciplinesOnConflict<TRes> {
  _CopyWithStubImpl_Input_DisciplinesOnConflict(this._res);

  TRes _res;

  call({
    Enum_DisciplinesConstraint? constraint,
    List<Enum_DisciplinesUpdateColumn>? updateColumns,
    Input_DisciplinesBoolExp? where,
  }) => _res;

  CopyWith_Input_DisciplinesBoolExp<TRes> get where =>
      CopyWith_Input_DisciplinesBoolExp.stub(_res);
}

class Input_DisciplinesOrderBy {
  factory Input_DisciplinesOrderBy({
    Input_CollegesOrderBy? college,
    Enum_OrderBy? collegeId,
    Enum_OrderBy? id,
    Enum_OrderBy? name,
    Input_PersonsAggregateOrderBy? personsAggregate,
    Input_QualificationsOrderBy? qualification,
    Enum_OrderBy? qualificationId,
  }) => Input_DisciplinesOrderBy._({
    if (college != null) r'college': college,
    if (collegeId != null) r'collegeId': collegeId,
    if (id != null) r'id': id,
    if (name != null) r'name': name,
    if (personsAggregate != null) r'personsAggregate': personsAggregate,
    if (qualification != null) r'qualification': qualification,
    if (qualificationId != null) r'qualificationId': qualificationId,
  });

  Input_DisciplinesOrderBy._(this._$data);

  factory Input_DisciplinesOrderBy.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('college')) {
      final l$college = data['college'];
      result$data['college'] = l$college == null
          ? null
          : Input_CollegesOrderBy.fromJson((l$college as Map<String, dynamic>));
    }
    if (data.containsKey('collegeId')) {
      final l$collegeId = data['collegeId'];
      result$data['collegeId'] = l$collegeId == null
          ? null
          : fromJson_Enum_OrderBy((l$collegeId as String));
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
    if (data.containsKey('personsAggregate')) {
      final l$personsAggregate = data['personsAggregate'];
      result$data['personsAggregate'] = l$personsAggregate == null
          ? null
          : Input_PersonsAggregateOrderBy.fromJson(
              (l$personsAggregate as Map<String, dynamic>),
            );
    }
    if (data.containsKey('qualification')) {
      final l$qualification = data['qualification'];
      result$data['qualification'] = l$qualification == null
          ? null
          : Input_QualificationsOrderBy.fromJson(
              (l$qualification as Map<String, dynamic>),
            );
    }
    if (data.containsKey('qualificationId')) {
      final l$qualificationId = data['qualificationId'];
      result$data['qualificationId'] = l$qualificationId == null
          ? null
          : fromJson_Enum_OrderBy((l$qualificationId as String));
    }
    return Input_DisciplinesOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_CollegesOrderBy? get college =>
      (_$data['college'] as Input_CollegesOrderBy?);

  Enum_OrderBy? get collegeId => (_$data['collegeId'] as Enum_OrderBy?);

  Enum_OrderBy? get id => (_$data['id'] as Enum_OrderBy?);

  Enum_OrderBy? get name => (_$data['name'] as Enum_OrderBy?);

  Input_PersonsAggregateOrderBy? get personsAggregate =>
      (_$data['personsAggregate'] as Input_PersonsAggregateOrderBy?);

  Input_QualificationsOrderBy? get qualification =>
      (_$data['qualification'] as Input_QualificationsOrderBy?);

  Enum_OrderBy? get qualificationId =>
      (_$data['qualificationId'] as Enum_OrderBy?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('college')) {
      final l$college = college;
      result$data['college'] = l$college?.toJson();
    }
    if (_$data.containsKey('collegeId')) {
      final l$collegeId = collegeId;
      result$data['collegeId'] = l$collegeId == null
          ? null
          : toJson_Enum_OrderBy(l$collegeId);
    }
    if (_$data.containsKey('id')) {
      final l$id = id;
      result$data['id'] = l$id == null ? null : toJson_Enum_OrderBy(l$id);
    }
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name == null ? null : toJson_Enum_OrderBy(l$name);
    }
    if (_$data.containsKey('personsAggregate')) {
      final l$personsAggregate = personsAggregate;
      result$data['personsAggregate'] = l$personsAggregate?.toJson();
    }
    if (_$data.containsKey('qualification')) {
      final l$qualification = qualification;
      result$data['qualification'] = l$qualification?.toJson();
    }
    if (_$data.containsKey('qualificationId')) {
      final l$qualificationId = qualificationId;
      result$data['qualificationId'] = l$qualificationId == null
          ? null
          : toJson_Enum_OrderBy(l$qualificationId);
    }
    return result$data;
  }

  CopyWith_Input_DisciplinesOrderBy<Input_DisciplinesOrderBy> get copyWith =>
      CopyWith_Input_DisciplinesOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DisciplinesOrderBy ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$college = college;
    final lOther$college = other.college;
    if (_$data.containsKey('college') != other._$data.containsKey('college')) {
      return false;
    }
    if (l$college != lOther$college) {
      return false;
    }
    final l$collegeId = collegeId;
    final lOther$collegeId = other.collegeId;
    if (_$data.containsKey('collegeId') !=
        other._$data.containsKey('collegeId')) {
      return false;
    }
    if (l$collegeId != lOther$collegeId) {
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
    final l$personsAggregate = personsAggregate;
    final lOther$personsAggregate = other.personsAggregate;
    if (_$data.containsKey('personsAggregate') !=
        other._$data.containsKey('personsAggregate')) {
      return false;
    }
    if (l$personsAggregate != lOther$personsAggregate) {
      return false;
    }
    final l$qualification = qualification;
    final lOther$qualification = other.qualification;
    if (_$data.containsKey('qualification') !=
        other._$data.containsKey('qualification')) {
      return false;
    }
    if (l$qualification != lOther$qualification) {
      return false;
    }
    final l$qualificationId = qualificationId;
    final lOther$qualificationId = other.qualificationId;
    if (_$data.containsKey('qualificationId') !=
        other._$data.containsKey('qualificationId')) {
      return false;
    }
    if (l$qualificationId != lOther$qualificationId) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$college = college;
    final l$collegeId = collegeId;
    final l$id = id;
    final l$name = name;
    final l$personsAggregate = personsAggregate;
    final l$qualification = qualification;
    final l$qualificationId = qualificationId;
    return Object.hashAll([
      _$data.containsKey('college') ? l$college : const {},
      _$data.containsKey('collegeId') ? l$collegeId : const {},
      _$data.containsKey('id') ? l$id : const {},
      _$data.containsKey('name') ? l$name : const {},
      _$data.containsKey('personsAggregate') ? l$personsAggregate : const {},
      _$data.containsKey('qualification') ? l$qualification : const {},
      _$data.containsKey('qualificationId') ? l$qualificationId : const {},
    ]);
  }
}

abstract class CopyWith_Input_DisciplinesOrderBy<TRes> {
  factory CopyWith_Input_DisciplinesOrderBy(
    Input_DisciplinesOrderBy instance,
    TRes Function(Input_DisciplinesOrderBy) then,
  ) = _CopyWithImpl_Input_DisciplinesOrderBy;

  factory CopyWith_Input_DisciplinesOrderBy.stub(TRes res) =
      _CopyWithStubImpl_Input_DisciplinesOrderBy;

  TRes call({
    Input_CollegesOrderBy? college,
    Enum_OrderBy? collegeId,
    Enum_OrderBy? id,
    Enum_OrderBy? name,
    Input_PersonsAggregateOrderBy? personsAggregate,
    Input_QualificationsOrderBy? qualification,
    Enum_OrderBy? qualificationId,
  });
  CopyWith_Input_CollegesOrderBy<TRes> get college;
  CopyWith_Input_PersonsAggregateOrderBy<TRes> get personsAggregate;
  CopyWith_Input_QualificationsOrderBy<TRes> get qualification;
}

class _CopyWithImpl_Input_DisciplinesOrderBy<TRes>
    implements CopyWith_Input_DisciplinesOrderBy<TRes> {
  _CopyWithImpl_Input_DisciplinesOrderBy(this._instance, this._then);

  final Input_DisciplinesOrderBy _instance;

  final TRes Function(Input_DisciplinesOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? college = _undefined,
    Object? collegeId = _undefined,
    Object? id = _undefined,
    Object? name = _undefined,
    Object? personsAggregate = _undefined,
    Object? qualification = _undefined,
    Object? qualificationId = _undefined,
  }) => _then(
    Input_DisciplinesOrderBy._({
      ..._instance._$data,
      if (college != _undefined) 'college': (college as Input_CollegesOrderBy?),
      if (collegeId != _undefined) 'collegeId': (collegeId as Enum_OrderBy?),
      if (id != _undefined) 'id': (id as Enum_OrderBy?),
      if (name != _undefined) 'name': (name as Enum_OrderBy?),
      if (personsAggregate != _undefined)
        'personsAggregate':
            (personsAggregate as Input_PersonsAggregateOrderBy?),
      if (qualification != _undefined)
        'qualification': (qualification as Input_QualificationsOrderBy?),
      if (qualificationId != _undefined)
        'qualificationId': (qualificationId as Enum_OrderBy?),
    }),
  );

  CopyWith_Input_CollegesOrderBy<TRes> get college {
    final local$college = _instance.college;
    return local$college == null
        ? CopyWith_Input_CollegesOrderBy.stub(_then(_instance))
        : CopyWith_Input_CollegesOrderBy(
            local$college,
            (e) => call(college: e),
          );
  }

  CopyWith_Input_PersonsAggregateOrderBy<TRes> get personsAggregate {
    final local$personsAggregate = _instance.personsAggregate;
    return local$personsAggregate == null
        ? CopyWith_Input_PersonsAggregateOrderBy.stub(_then(_instance))
        : CopyWith_Input_PersonsAggregateOrderBy(
            local$personsAggregate,
            (e) => call(personsAggregate: e),
          );
  }

  CopyWith_Input_QualificationsOrderBy<TRes> get qualification {
    final local$qualification = _instance.qualification;
    return local$qualification == null
        ? CopyWith_Input_QualificationsOrderBy.stub(_then(_instance))
        : CopyWith_Input_QualificationsOrderBy(
            local$qualification,
            (e) => call(qualification: e),
          );
  }
}

class _CopyWithStubImpl_Input_DisciplinesOrderBy<TRes>
    implements CopyWith_Input_DisciplinesOrderBy<TRes> {
  _CopyWithStubImpl_Input_DisciplinesOrderBy(this._res);

  TRes _res;

  call({
    Input_CollegesOrderBy? college,
    Enum_OrderBy? collegeId,
    Enum_OrderBy? id,
    Enum_OrderBy? name,
    Input_PersonsAggregateOrderBy? personsAggregate,
    Input_QualificationsOrderBy? qualification,
    Enum_OrderBy? qualificationId,
  }) => _res;

  CopyWith_Input_CollegesOrderBy<TRes> get college =>
      CopyWith_Input_CollegesOrderBy.stub(_res);

  CopyWith_Input_PersonsAggregateOrderBy<TRes> get personsAggregate =>
      CopyWith_Input_PersonsAggregateOrderBy.stub(_res);

  CopyWith_Input_QualificationsOrderBy<TRes> get qualification =>
      CopyWith_Input_QualificationsOrderBy.stub(_res);
}

class Input_DisciplinesPkColumnsInput {
  factory Input_DisciplinesPkColumnsInput({required UuidValue id}) =>
      Input_DisciplinesPkColumnsInput._({r'id': id});

  Input_DisciplinesPkColumnsInput._(this._$data);

  factory Input_DisciplinesPkColumnsInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = stringToUuid(l$id);
    return Input_DisciplinesPkColumnsInput._(result$data);
  }

  Map<String, dynamic> _$data;

  UuidValue get id => (_$data['id'] as UuidValue);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = uuidToString(l$id);
    return result$data;
  }

  CopyWith_Input_DisciplinesPkColumnsInput<Input_DisciplinesPkColumnsInput>
  get copyWith => CopyWith_Input_DisciplinesPkColumnsInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DisciplinesPkColumnsInput ||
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

abstract class CopyWith_Input_DisciplinesPkColumnsInput<TRes> {
  factory CopyWith_Input_DisciplinesPkColumnsInput(
    Input_DisciplinesPkColumnsInput instance,
    TRes Function(Input_DisciplinesPkColumnsInput) then,
  ) = _CopyWithImpl_Input_DisciplinesPkColumnsInput;

  factory CopyWith_Input_DisciplinesPkColumnsInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DisciplinesPkColumnsInput;

  TRes call({UuidValue? id});
}

class _CopyWithImpl_Input_DisciplinesPkColumnsInput<TRes>
    implements CopyWith_Input_DisciplinesPkColumnsInput<TRes> {
  _CopyWithImpl_Input_DisciplinesPkColumnsInput(this._instance, this._then);

  final Input_DisciplinesPkColumnsInput _instance;

  final TRes Function(Input_DisciplinesPkColumnsInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Input_DisciplinesPkColumnsInput._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as UuidValue),
    }),
  );
}

class _CopyWithStubImpl_Input_DisciplinesPkColumnsInput<TRes>
    implements CopyWith_Input_DisciplinesPkColumnsInput<TRes> {
  _CopyWithStubImpl_Input_DisciplinesPkColumnsInput(this._res);

  TRes _res;

  call({UuidValue? id}) => _res;
}

class Input_DisciplinesSetInput {
  factory Input_DisciplinesSetInput({String? name}) =>
      Input_DisciplinesSetInput._({if (name != null) r'name': name});

  Input_DisciplinesSetInput._(this._$data);

  factory Input_DisciplinesSetInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = (l$name as String?);
    }
    return Input_DisciplinesSetInput._(result$data);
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

  CopyWith_Input_DisciplinesSetInput<Input_DisciplinesSetInput> get copyWith =>
      CopyWith_Input_DisciplinesSetInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DisciplinesSetInput ||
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

abstract class CopyWith_Input_DisciplinesSetInput<TRes> {
  factory CopyWith_Input_DisciplinesSetInput(
    Input_DisciplinesSetInput instance,
    TRes Function(Input_DisciplinesSetInput) then,
  ) = _CopyWithImpl_Input_DisciplinesSetInput;

  factory CopyWith_Input_DisciplinesSetInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DisciplinesSetInput;

  TRes call({String? name});
}

class _CopyWithImpl_Input_DisciplinesSetInput<TRes>
    implements CopyWith_Input_DisciplinesSetInput<TRes> {
  _CopyWithImpl_Input_DisciplinesSetInput(this._instance, this._then);

  final Input_DisciplinesSetInput _instance;

  final TRes Function(Input_DisciplinesSetInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? name = _undefined}) => _then(
    Input_DisciplinesSetInput._({
      ..._instance._$data,
      if (name != _undefined) 'name': (name as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_DisciplinesSetInput<TRes>
    implements CopyWith_Input_DisciplinesSetInput<TRes> {
  _CopyWithStubImpl_Input_DisciplinesSetInput(this._res);

  TRes _res;

  call({String? name}) => _res;
}

class Input_DisciplinesStreamCursorInput {
  factory Input_DisciplinesStreamCursorInput({
    required Input_DisciplinesStreamCursorValueInput initialValue,
    Enum_CursorOrdering? ordering,
  }) => Input_DisciplinesStreamCursorInput._({
    r'initialValue': initialValue,
    if (ordering != null) r'ordering': ordering,
  });

  Input_DisciplinesStreamCursorInput._(this._$data);

  factory Input_DisciplinesStreamCursorInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$initialValue = data['initialValue'];
    result$data['initialValue'] =
        Input_DisciplinesStreamCursorValueInput.fromJson(
          (l$initialValue as Map<String, dynamic>),
        );
    if (data.containsKey('ordering')) {
      final l$ordering = data['ordering'];
      result$data['ordering'] = l$ordering == null
          ? null
          : fromJson_Enum_CursorOrdering((l$ordering as String));
    }
    return Input_DisciplinesStreamCursorInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_DisciplinesStreamCursorValueInput get initialValue =>
      (_$data['initialValue'] as Input_DisciplinesStreamCursorValueInput);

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

  CopyWith_Input_DisciplinesStreamCursorInput<
    Input_DisciplinesStreamCursorInput
  >
  get copyWith => CopyWith_Input_DisciplinesStreamCursorInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DisciplinesStreamCursorInput ||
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

abstract class CopyWith_Input_DisciplinesStreamCursorInput<TRes> {
  factory CopyWith_Input_DisciplinesStreamCursorInput(
    Input_DisciplinesStreamCursorInput instance,
    TRes Function(Input_DisciplinesStreamCursorInput) then,
  ) = _CopyWithImpl_Input_DisciplinesStreamCursorInput;

  factory CopyWith_Input_DisciplinesStreamCursorInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DisciplinesStreamCursorInput;

  TRes call({
    Input_DisciplinesStreamCursorValueInput? initialValue,
    Enum_CursorOrdering? ordering,
  });
  CopyWith_Input_DisciplinesStreamCursorValueInput<TRes> get initialValue;
}

class _CopyWithImpl_Input_DisciplinesStreamCursorInput<TRes>
    implements CopyWith_Input_DisciplinesStreamCursorInput<TRes> {
  _CopyWithImpl_Input_DisciplinesStreamCursorInput(this._instance, this._then);

  final Input_DisciplinesStreamCursorInput _instance;

  final TRes Function(Input_DisciplinesStreamCursorInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? initialValue = _undefined,
    Object? ordering = _undefined,
  }) => _then(
    Input_DisciplinesStreamCursorInput._({
      ..._instance._$data,
      if (initialValue != _undefined && initialValue != null)
        'initialValue':
            (initialValue as Input_DisciplinesStreamCursorValueInput),
      if (ordering != _undefined)
        'ordering': (ordering as Enum_CursorOrdering?),
    }),
  );

  CopyWith_Input_DisciplinesStreamCursorValueInput<TRes> get initialValue {
    final local$initialValue = _instance.initialValue;
    return CopyWith_Input_DisciplinesStreamCursorValueInput(
      local$initialValue,
      (e) => call(initialValue: e),
    );
  }
}

class _CopyWithStubImpl_Input_DisciplinesStreamCursorInput<TRes>
    implements CopyWith_Input_DisciplinesStreamCursorInput<TRes> {
  _CopyWithStubImpl_Input_DisciplinesStreamCursorInput(this._res);

  TRes _res;

  call({
    Input_DisciplinesStreamCursorValueInput? initialValue,
    Enum_CursorOrdering? ordering,
  }) => _res;

  CopyWith_Input_DisciplinesStreamCursorValueInput<TRes> get initialValue =>
      CopyWith_Input_DisciplinesStreamCursorValueInput.stub(_res);
}

class Input_DisciplinesStreamCursorValueInput {
  factory Input_DisciplinesStreamCursorValueInput({
    UuidValue? collegeId,
    UuidValue? id,
    String? name,
    UuidValue? qualificationId,
  }) => Input_DisciplinesStreamCursorValueInput._({
    if (collegeId != null) r'collegeId': collegeId,
    if (id != null) r'id': id,
    if (name != null) r'name': name,
    if (qualificationId != null) r'qualificationId': qualificationId,
  });

  Input_DisciplinesStreamCursorValueInput._(this._$data);

  factory Input_DisciplinesStreamCursorValueInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('collegeId')) {
      final l$collegeId = data['collegeId'];
      result$data['collegeId'] = l$collegeId == null
          ? null
          : stringToUuid(l$collegeId);
    }
    if (data.containsKey('id')) {
      final l$id = data['id'];
      result$data['id'] = l$id == null ? null : stringToUuid(l$id);
    }
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = (l$name as String?);
    }
    if (data.containsKey('qualificationId')) {
      final l$qualificationId = data['qualificationId'];
      result$data['qualificationId'] = l$qualificationId == null
          ? null
          : stringToUuid(l$qualificationId);
    }
    return Input_DisciplinesStreamCursorValueInput._(result$data);
  }

  Map<String, dynamic> _$data;

  UuidValue? get collegeId => (_$data['collegeId'] as UuidValue?);

  UuidValue? get id => (_$data['id'] as UuidValue?);

  String? get name => (_$data['name'] as String?);

  UuidValue? get qualificationId => (_$data['qualificationId'] as UuidValue?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('collegeId')) {
      final l$collegeId = collegeId;
      result$data['collegeId'] = l$collegeId == null
          ? null
          : uuidToString(l$collegeId);
    }
    if (_$data.containsKey('id')) {
      final l$id = id;
      result$data['id'] = l$id == null ? null : uuidToString(l$id);
    }
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name;
    }
    if (_$data.containsKey('qualificationId')) {
      final l$qualificationId = qualificationId;
      result$data['qualificationId'] = l$qualificationId == null
          ? null
          : uuidToString(l$qualificationId);
    }
    return result$data;
  }

  CopyWith_Input_DisciplinesStreamCursorValueInput<
    Input_DisciplinesStreamCursorValueInput
  >
  get copyWith =>
      CopyWith_Input_DisciplinesStreamCursorValueInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DisciplinesStreamCursorValueInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$collegeId = collegeId;
    final lOther$collegeId = other.collegeId;
    if (_$data.containsKey('collegeId') !=
        other._$data.containsKey('collegeId')) {
      return false;
    }
    if (l$collegeId != lOther$collegeId) {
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
    final l$qualificationId = qualificationId;
    final lOther$qualificationId = other.qualificationId;
    if (_$data.containsKey('qualificationId') !=
        other._$data.containsKey('qualificationId')) {
      return false;
    }
    if (l$qualificationId != lOther$qualificationId) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$collegeId = collegeId;
    final l$id = id;
    final l$name = name;
    final l$qualificationId = qualificationId;
    return Object.hashAll([
      _$data.containsKey('collegeId') ? l$collegeId : const {},
      _$data.containsKey('id') ? l$id : const {},
      _$data.containsKey('name') ? l$name : const {},
      _$data.containsKey('qualificationId') ? l$qualificationId : const {},
    ]);
  }
}

abstract class CopyWith_Input_DisciplinesStreamCursorValueInput<TRes> {
  factory CopyWith_Input_DisciplinesStreamCursorValueInput(
    Input_DisciplinesStreamCursorValueInput instance,
    TRes Function(Input_DisciplinesStreamCursorValueInput) then,
  ) = _CopyWithImpl_Input_DisciplinesStreamCursorValueInput;

  factory CopyWith_Input_DisciplinesStreamCursorValueInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DisciplinesStreamCursorValueInput;

  TRes call({
    UuidValue? collegeId,
    UuidValue? id,
    String? name,
    UuidValue? qualificationId,
  });
}

class _CopyWithImpl_Input_DisciplinesStreamCursorValueInput<TRes>
    implements CopyWith_Input_DisciplinesStreamCursorValueInput<TRes> {
  _CopyWithImpl_Input_DisciplinesStreamCursorValueInput(
    this._instance,
    this._then,
  );

  final Input_DisciplinesStreamCursorValueInput _instance;

  final TRes Function(Input_DisciplinesStreamCursorValueInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? collegeId = _undefined,
    Object? id = _undefined,
    Object? name = _undefined,
    Object? qualificationId = _undefined,
  }) => _then(
    Input_DisciplinesStreamCursorValueInput._({
      ..._instance._$data,
      if (collegeId != _undefined) 'collegeId': (collegeId as UuidValue?),
      if (id != _undefined) 'id': (id as UuidValue?),
      if (name != _undefined) 'name': (name as String?),
      if (qualificationId != _undefined)
        'qualificationId': (qualificationId as UuidValue?),
    }),
  );
}

class _CopyWithStubImpl_Input_DisciplinesStreamCursorValueInput<TRes>
    implements CopyWith_Input_DisciplinesStreamCursorValueInput<TRes> {
  _CopyWithStubImpl_Input_DisciplinesStreamCursorValueInput(this._res);

  TRes _res;

  call({
    UuidValue? collegeId,
    UuidValue? id,
    String? name,
    UuidValue? qualificationId,
  }) => _res;
}

class Input_DisciplinesUpdates {
  factory Input_DisciplinesUpdates({
    Input_DisciplinesSetInput? $_set,
    required Input_DisciplinesBoolExp where,
  }) => Input_DisciplinesUpdates._({
    if ($_set != null) r'_set': $_set,
    r'where': where,
  });

  Input_DisciplinesUpdates._(this._$data);

  factory Input_DisciplinesUpdates.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('_set')) {
      final l$$_set = data['_set'];
      result$data['_set'] = l$$_set == null
          ? null
          : Input_DisciplinesSetInput.fromJson(
              (l$$_set as Map<String, dynamic>),
            );
    }
    final l$where = data['where'];
    result$data['where'] = Input_DisciplinesBoolExp.fromJson(
      (l$where as Map<String, dynamic>),
    );
    return Input_DisciplinesUpdates._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_DisciplinesSetInput? get $_set =>
      (_$data['_set'] as Input_DisciplinesSetInput?);

  Input_DisciplinesBoolExp get where =>
      (_$data['where'] as Input_DisciplinesBoolExp);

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

  CopyWith_Input_DisciplinesUpdates<Input_DisciplinesUpdates> get copyWith =>
      CopyWith_Input_DisciplinesUpdates(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DisciplinesUpdates ||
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

abstract class CopyWith_Input_DisciplinesUpdates<TRes> {
  factory CopyWith_Input_DisciplinesUpdates(
    Input_DisciplinesUpdates instance,
    TRes Function(Input_DisciplinesUpdates) then,
  ) = _CopyWithImpl_Input_DisciplinesUpdates;

  factory CopyWith_Input_DisciplinesUpdates.stub(TRes res) =
      _CopyWithStubImpl_Input_DisciplinesUpdates;

  TRes call({
    Input_DisciplinesSetInput? $_set,
    Input_DisciplinesBoolExp? where,
  });
  CopyWith_Input_DisciplinesSetInput<TRes> get $_set;
  CopyWith_Input_DisciplinesBoolExp<TRes> get where;
}

class _CopyWithImpl_Input_DisciplinesUpdates<TRes>
    implements CopyWith_Input_DisciplinesUpdates<TRes> {
  _CopyWithImpl_Input_DisciplinesUpdates(this._instance, this._then);

  final Input_DisciplinesUpdates _instance;

  final TRes Function(Input_DisciplinesUpdates) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? $_set = _undefined, Object? where = _undefined}) => _then(
    Input_DisciplinesUpdates._({
      ..._instance._$data,
      if ($_set != _undefined) '_set': ($_set as Input_DisciplinesSetInput?),
      if (where != _undefined && where != null)
        'where': (where as Input_DisciplinesBoolExp),
    }),
  );

  CopyWith_Input_DisciplinesSetInput<TRes> get $_set {
    final local$$_set = _instance.$_set;
    return local$$_set == null
        ? CopyWith_Input_DisciplinesSetInput.stub(_then(_instance))
        : CopyWith_Input_DisciplinesSetInput(
            local$$_set,
            (e) => call($_set: e),
          );
  }

  CopyWith_Input_DisciplinesBoolExp<TRes> get where {
    final local$where = _instance.where;
    return CopyWith_Input_DisciplinesBoolExp(
      local$where,
      (e) => call(where: e),
    );
  }
}

class _CopyWithStubImpl_Input_DisciplinesUpdates<TRes>
    implements CopyWith_Input_DisciplinesUpdates<TRes> {
  _CopyWithStubImpl_Input_DisciplinesUpdates(this._res);

  TRes _res;

  call({Input_DisciplinesSetInput? $_set, Input_DisciplinesBoolExp? where}) =>
      _res;

  CopyWith_Input_DisciplinesSetInput<TRes> get $_set =>
      CopyWith_Input_DisciplinesSetInput.stub(_res);

  CopyWith_Input_DisciplinesBoolExp<TRes> get where =>
      CopyWith_Input_DisciplinesBoolExp.stub(_res);
}

class Input_DistrictsBoolExp {
  factory Input_DistrictsBoolExp({
    List<Input_DistrictsBoolExp>? $_and,
    Input_DistrictsBoolExp? $_not,
    List<Input_DistrictsBoolExp>? $_or,
    Input_UuidComparisonExp? id,
    Input_StringComparisonExp? name,
  }) => Input_DistrictsBoolExp._({
    if ($_and != null) r'_and': $_and,
    if ($_not != null) r'_not': $_not,
    if ($_or != null) r'_or': $_or,
    if (id != null) r'id': id,
    if (name != null) r'name': name,
  });

  Input_DistrictsBoolExp._(this._$data);

  factory Input_DistrictsBoolExp.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('_and')) {
      final l$$_and = data['_and'];
      result$data['_and'] = (l$$_and as List<dynamic>?)
          ?.map(
            (e) => Input_DistrictsBoolExp.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
    }
    if (data.containsKey('_not')) {
      final l$$_not = data['_not'];
      result$data['_not'] = l$$_not == null
          ? null
          : Input_DistrictsBoolExp.fromJson((l$$_not as Map<String, dynamic>));
    }
    if (data.containsKey('_or')) {
      final l$$_or = data['_or'];
      result$data['_or'] = (l$$_or as List<dynamic>?)
          ?.map(
            (e) => Input_DistrictsBoolExp.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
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
    return Input_DistrictsBoolExp._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_DistrictsBoolExp>? get $_and =>
      (_$data['_and'] as List<Input_DistrictsBoolExp>?);

  Input_DistrictsBoolExp? get $_not =>
      (_$data['_not'] as Input_DistrictsBoolExp?);

  List<Input_DistrictsBoolExp>? get $_or =>
      (_$data['_or'] as List<Input_DistrictsBoolExp>?);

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

  CopyWith_Input_DistrictsBoolExp<Input_DistrictsBoolExp> get copyWith =>
      CopyWith_Input_DistrictsBoolExp(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DistrictsBoolExp || runtimeType != other.runtimeType) {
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
      _$data.containsKey('id') ? l$id : const {},
      _$data.containsKey('name') ? l$name : const {},
    ]);
  }
}

abstract class CopyWith_Input_DistrictsBoolExp<TRes> {
  factory CopyWith_Input_DistrictsBoolExp(
    Input_DistrictsBoolExp instance,
    TRes Function(Input_DistrictsBoolExp) then,
  ) = _CopyWithImpl_Input_DistrictsBoolExp;

  factory CopyWith_Input_DistrictsBoolExp.stub(TRes res) =
      _CopyWithStubImpl_Input_DistrictsBoolExp;

  TRes call({
    List<Input_DistrictsBoolExp>? $_and,
    Input_DistrictsBoolExp? $_not,
    List<Input_DistrictsBoolExp>? $_or,
    Input_UuidComparisonExp? id,
    Input_StringComparisonExp? name,
  });
  TRes $_and(
    Iterable<Input_DistrictsBoolExp>? Function(
      Iterable<CopyWith_Input_DistrictsBoolExp<Input_DistrictsBoolExp>>?,
    )
    _fn,
  );
  CopyWith_Input_DistrictsBoolExp<TRes> get $_not;
  TRes $_or(
    Iterable<Input_DistrictsBoolExp>? Function(
      Iterable<CopyWith_Input_DistrictsBoolExp<Input_DistrictsBoolExp>>?,
    )
    _fn,
  );
  CopyWith_Input_UuidComparisonExp<TRes> get id;
  CopyWith_Input_StringComparisonExp<TRes> get name;
}

class _CopyWithImpl_Input_DistrictsBoolExp<TRes>
    implements CopyWith_Input_DistrictsBoolExp<TRes> {
  _CopyWithImpl_Input_DistrictsBoolExp(this._instance, this._then);

  final Input_DistrictsBoolExp _instance;

  final TRes Function(Input_DistrictsBoolExp) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? $_and = _undefined,
    Object? $_not = _undefined,
    Object? $_or = _undefined,
    Object? id = _undefined,
    Object? name = _undefined,
  }) => _then(
    Input_DistrictsBoolExp._({
      ..._instance._$data,
      if ($_and != _undefined) '_and': ($_and as List<Input_DistrictsBoolExp>?),
      if ($_not != _undefined) '_not': ($_not as Input_DistrictsBoolExp?),
      if ($_or != _undefined) '_or': ($_or as List<Input_DistrictsBoolExp>?),
      if (id != _undefined) 'id': (id as Input_UuidComparisonExp?),
      if (name != _undefined) 'name': (name as Input_StringComparisonExp?),
    }),
  );

  TRes $_and(
    Iterable<Input_DistrictsBoolExp>? Function(
      Iterable<CopyWith_Input_DistrictsBoolExp<Input_DistrictsBoolExp>>?,
    )
    _fn,
  ) => call(
    $_and: _fn(
      _instance.$_and?.map((e) => CopyWith_Input_DistrictsBoolExp(e, (i) => i)),
    )?.toList(),
  );

  CopyWith_Input_DistrictsBoolExp<TRes> get $_not {
    final local$$_not = _instance.$_not;
    return local$$_not == null
        ? CopyWith_Input_DistrictsBoolExp.stub(_then(_instance))
        : CopyWith_Input_DistrictsBoolExp(local$$_not, (e) => call($_not: e));
  }

  TRes $_or(
    Iterable<Input_DistrictsBoolExp>? Function(
      Iterable<CopyWith_Input_DistrictsBoolExp<Input_DistrictsBoolExp>>?,
    )
    _fn,
  ) => call(
    $_or: _fn(
      _instance.$_or?.map((e) => CopyWith_Input_DistrictsBoolExp(e, (i) => i)),
    )?.toList(),
  );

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

class _CopyWithStubImpl_Input_DistrictsBoolExp<TRes>
    implements CopyWith_Input_DistrictsBoolExp<TRes> {
  _CopyWithStubImpl_Input_DistrictsBoolExp(this._res);

  TRes _res;

  call({
    List<Input_DistrictsBoolExp>? $_and,
    Input_DistrictsBoolExp? $_not,
    List<Input_DistrictsBoolExp>? $_or,
    Input_UuidComparisonExp? id,
    Input_StringComparisonExp? name,
  }) => _res;

  $_and(_fn) => _res;

  CopyWith_Input_DistrictsBoolExp<TRes> get $_not =>
      CopyWith_Input_DistrictsBoolExp.stub(_res);

  $_or(_fn) => _res;

  CopyWith_Input_UuidComparisonExp<TRes> get id =>
      CopyWith_Input_UuidComparisonExp.stub(_res);

  CopyWith_Input_StringComparisonExp<TRes> get name =>
      CopyWith_Input_StringComparisonExp.stub(_res);
}

class Input_DistrictsInsertInput {
  factory Input_DistrictsInsertInput({String? name}) =>
      Input_DistrictsInsertInput._({if (name != null) r'name': name});

  Input_DistrictsInsertInput._(this._$data);

  factory Input_DistrictsInsertInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = (l$name as String?);
    }
    return Input_DistrictsInsertInput._(result$data);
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

  CopyWith_Input_DistrictsInsertInput<Input_DistrictsInsertInput>
  get copyWith => CopyWith_Input_DistrictsInsertInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DistrictsInsertInput ||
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

abstract class CopyWith_Input_DistrictsInsertInput<TRes> {
  factory CopyWith_Input_DistrictsInsertInput(
    Input_DistrictsInsertInput instance,
    TRes Function(Input_DistrictsInsertInput) then,
  ) = _CopyWithImpl_Input_DistrictsInsertInput;

  factory CopyWith_Input_DistrictsInsertInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DistrictsInsertInput;

  TRes call({String? name});
}

class _CopyWithImpl_Input_DistrictsInsertInput<TRes>
    implements CopyWith_Input_DistrictsInsertInput<TRes> {
  _CopyWithImpl_Input_DistrictsInsertInput(this._instance, this._then);

  final Input_DistrictsInsertInput _instance;

  final TRes Function(Input_DistrictsInsertInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? name = _undefined}) => _then(
    Input_DistrictsInsertInput._({
      ..._instance._$data,
      if (name != _undefined) 'name': (name as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_DistrictsInsertInput<TRes>
    implements CopyWith_Input_DistrictsInsertInput<TRes> {
  _CopyWithStubImpl_Input_DistrictsInsertInput(this._res);

  TRes _res;

  call({String? name}) => _res;
}

class Input_DistrictsObjRelInsertInput {
  factory Input_DistrictsObjRelInsertInput({
    required Input_DistrictsInsertInput data,
    Input_DistrictsOnConflict? onConflict,
  }) => Input_DistrictsObjRelInsertInput._({
    r'data': data,
    if (onConflict != null) r'onConflict': onConflict,
  });

  Input_DistrictsObjRelInsertInput._(this._$data);

  factory Input_DistrictsObjRelInsertInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$data = data['data'];
    result$data['data'] = Input_DistrictsInsertInput.fromJson(
      (l$data as Map<String, dynamic>),
    );
    if (data.containsKey('onConflict')) {
      final l$onConflict = data['onConflict'];
      result$data['onConflict'] = l$onConflict == null
          ? null
          : Input_DistrictsOnConflict.fromJson(
              (l$onConflict as Map<String, dynamic>),
            );
    }
    return Input_DistrictsObjRelInsertInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_DistrictsInsertInput get data =>
      (_$data['data'] as Input_DistrictsInsertInput);

  Input_DistrictsOnConflict? get onConflict =>
      (_$data['onConflict'] as Input_DistrictsOnConflict?);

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

  CopyWith_Input_DistrictsObjRelInsertInput<Input_DistrictsObjRelInsertInput>
  get copyWith => CopyWith_Input_DistrictsObjRelInsertInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DistrictsObjRelInsertInput ||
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

abstract class CopyWith_Input_DistrictsObjRelInsertInput<TRes> {
  factory CopyWith_Input_DistrictsObjRelInsertInput(
    Input_DistrictsObjRelInsertInput instance,
    TRes Function(Input_DistrictsObjRelInsertInput) then,
  ) = _CopyWithImpl_Input_DistrictsObjRelInsertInput;

  factory CopyWith_Input_DistrictsObjRelInsertInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DistrictsObjRelInsertInput;

  TRes call({
    Input_DistrictsInsertInput? data,
    Input_DistrictsOnConflict? onConflict,
  });
  CopyWith_Input_DistrictsInsertInput<TRes> get data;
  CopyWith_Input_DistrictsOnConflict<TRes> get onConflict;
}

class _CopyWithImpl_Input_DistrictsObjRelInsertInput<TRes>
    implements CopyWith_Input_DistrictsObjRelInsertInput<TRes> {
  _CopyWithImpl_Input_DistrictsObjRelInsertInput(this._instance, this._then);

  final Input_DistrictsObjRelInsertInput _instance;

  final TRes Function(Input_DistrictsObjRelInsertInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? data = _undefined, Object? onConflict = _undefined}) =>
      _then(
        Input_DistrictsObjRelInsertInput._({
          ..._instance._$data,
          if (data != _undefined && data != null)
            'data': (data as Input_DistrictsInsertInput),
          if (onConflict != _undefined)
            'onConflict': (onConflict as Input_DistrictsOnConflict?),
        }),
      );

  CopyWith_Input_DistrictsInsertInput<TRes> get data {
    final local$data = _instance.data;
    return CopyWith_Input_DistrictsInsertInput(
      local$data,
      (e) => call(data: e),
    );
  }

  CopyWith_Input_DistrictsOnConflict<TRes> get onConflict {
    final local$onConflict = _instance.onConflict;
    return local$onConflict == null
        ? CopyWith_Input_DistrictsOnConflict.stub(_then(_instance))
        : CopyWith_Input_DistrictsOnConflict(
            local$onConflict,
            (e) => call(onConflict: e),
          );
  }
}

class _CopyWithStubImpl_Input_DistrictsObjRelInsertInput<TRes>
    implements CopyWith_Input_DistrictsObjRelInsertInput<TRes> {
  _CopyWithStubImpl_Input_DistrictsObjRelInsertInput(this._res);

  TRes _res;

  call({
    Input_DistrictsInsertInput? data,
    Input_DistrictsOnConflict? onConflict,
  }) => _res;

  CopyWith_Input_DistrictsInsertInput<TRes> get data =>
      CopyWith_Input_DistrictsInsertInput.stub(_res);

  CopyWith_Input_DistrictsOnConflict<TRes> get onConflict =>
      CopyWith_Input_DistrictsOnConflict.stub(_res);
}

class Input_DistrictsOnConflict {
  factory Input_DistrictsOnConflict({
    required Enum_DistrictsConstraint constraint,
    List<Enum_DistrictsUpdateColumn>? updateColumns,
    Input_DistrictsBoolExp? where,
  }) => Input_DistrictsOnConflict._({
    r'constraint': constraint,
    if (updateColumns != null) r'updateColumns': updateColumns,
    if (where != null) r'where': where,
  });

  Input_DistrictsOnConflict._(this._$data);

  factory Input_DistrictsOnConflict.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$constraint = data['constraint'];
    result$data['constraint'] = fromJson_Enum_DistrictsConstraint(
      (l$constraint as String),
    );
    if (data.containsKey('updateColumns')) {
      final l$updateColumns = data['updateColumns'];
      result$data['updateColumns'] = (l$updateColumns as List<dynamic>)
          .map((e) => fromJson_Enum_DistrictsUpdateColumn((e as String)))
          .toList();
    }
    if (data.containsKey('where')) {
      final l$where = data['where'];
      result$data['where'] = l$where == null
          ? null
          : Input_DistrictsBoolExp.fromJson((l$where as Map<String, dynamic>));
    }
    return Input_DistrictsOnConflict._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_DistrictsConstraint get constraint =>
      (_$data['constraint'] as Enum_DistrictsConstraint);

  List<Enum_DistrictsUpdateColumn>? get updateColumns =>
      (_$data['updateColumns'] as List<Enum_DistrictsUpdateColumn>?);

  Input_DistrictsBoolExp? get where =>
      (_$data['where'] as Input_DistrictsBoolExp?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$constraint = constraint;
    result$data['constraint'] = toJson_Enum_DistrictsConstraint(l$constraint);
    if (_$data.containsKey('updateColumns')) {
      final l$updateColumns = updateColumns;
      result$data['updateColumns'] =
          (l$updateColumns as List<Enum_DistrictsUpdateColumn>)
              .map((e) => toJson_Enum_DistrictsUpdateColumn(e))
              .toList();
    }
    if (_$data.containsKey('where')) {
      final l$where = where;
      result$data['where'] = l$where?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_DistrictsOnConflict<Input_DistrictsOnConflict> get copyWith =>
      CopyWith_Input_DistrictsOnConflict(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DistrictsOnConflict ||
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

abstract class CopyWith_Input_DistrictsOnConflict<TRes> {
  factory CopyWith_Input_DistrictsOnConflict(
    Input_DistrictsOnConflict instance,
    TRes Function(Input_DistrictsOnConflict) then,
  ) = _CopyWithImpl_Input_DistrictsOnConflict;

  factory CopyWith_Input_DistrictsOnConflict.stub(TRes res) =
      _CopyWithStubImpl_Input_DistrictsOnConflict;

  TRes call({
    Enum_DistrictsConstraint? constraint,
    List<Enum_DistrictsUpdateColumn>? updateColumns,
    Input_DistrictsBoolExp? where,
  });
  CopyWith_Input_DistrictsBoolExp<TRes> get where;
}

class _CopyWithImpl_Input_DistrictsOnConflict<TRes>
    implements CopyWith_Input_DistrictsOnConflict<TRes> {
  _CopyWithImpl_Input_DistrictsOnConflict(this._instance, this._then);

  final Input_DistrictsOnConflict _instance;

  final TRes Function(Input_DistrictsOnConflict) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? constraint = _undefined,
    Object? updateColumns = _undefined,
    Object? where = _undefined,
  }) => _then(
    Input_DistrictsOnConflict._({
      ..._instance._$data,
      if (constraint != _undefined && constraint != null)
        'constraint': (constraint as Enum_DistrictsConstraint),
      if (updateColumns != _undefined && updateColumns != null)
        'updateColumns': (updateColumns as List<Enum_DistrictsUpdateColumn>),
      if (where != _undefined) 'where': (where as Input_DistrictsBoolExp?),
    }),
  );

  CopyWith_Input_DistrictsBoolExp<TRes> get where {
    final local$where = _instance.where;
    return local$where == null
        ? CopyWith_Input_DistrictsBoolExp.stub(_then(_instance))
        : CopyWith_Input_DistrictsBoolExp(local$where, (e) => call(where: e));
  }
}

class _CopyWithStubImpl_Input_DistrictsOnConflict<TRes>
    implements CopyWith_Input_DistrictsOnConflict<TRes> {
  _CopyWithStubImpl_Input_DistrictsOnConflict(this._res);

  TRes _res;

  call({
    Enum_DistrictsConstraint? constraint,
    List<Enum_DistrictsUpdateColumn>? updateColumns,
    Input_DistrictsBoolExp? where,
  }) => _res;

  CopyWith_Input_DistrictsBoolExp<TRes> get where =>
      CopyWith_Input_DistrictsBoolExp.stub(_res);
}

class Input_DistrictsOrderBy {
  factory Input_DistrictsOrderBy({Enum_OrderBy? id, Enum_OrderBy? name}) =>
      Input_DistrictsOrderBy._({
        if (id != null) r'id': id,
        if (name != null) r'name': name,
      });

  Input_DistrictsOrderBy._(this._$data);

  factory Input_DistrictsOrderBy.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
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
    return Input_DistrictsOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OrderBy? get id => (_$data['id'] as Enum_OrderBy?);

  Enum_OrderBy? get name => (_$data['name'] as Enum_OrderBy?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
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

  CopyWith_Input_DistrictsOrderBy<Input_DistrictsOrderBy> get copyWith =>
      CopyWith_Input_DistrictsOrderBy(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DistrictsOrderBy || runtimeType != other.runtimeType) {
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

abstract class CopyWith_Input_DistrictsOrderBy<TRes> {
  factory CopyWith_Input_DistrictsOrderBy(
    Input_DistrictsOrderBy instance,
    TRes Function(Input_DistrictsOrderBy) then,
  ) = _CopyWithImpl_Input_DistrictsOrderBy;

  factory CopyWith_Input_DistrictsOrderBy.stub(TRes res) =
      _CopyWithStubImpl_Input_DistrictsOrderBy;

  TRes call({Enum_OrderBy? id, Enum_OrderBy? name});
}

class _CopyWithImpl_Input_DistrictsOrderBy<TRes>
    implements CopyWith_Input_DistrictsOrderBy<TRes> {
  _CopyWithImpl_Input_DistrictsOrderBy(this._instance, this._then);

  final Input_DistrictsOrderBy _instance;

  final TRes Function(Input_DistrictsOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? name = _undefined}) => _then(
    Input_DistrictsOrderBy._({
      ..._instance._$data,
      if (id != _undefined) 'id': (id as Enum_OrderBy?),
      if (name != _undefined) 'name': (name as Enum_OrderBy?),
    }),
  );
}

class _CopyWithStubImpl_Input_DistrictsOrderBy<TRes>
    implements CopyWith_Input_DistrictsOrderBy<TRes> {
  _CopyWithStubImpl_Input_DistrictsOrderBy(this._res);

  TRes _res;

  call({Enum_OrderBy? id, Enum_OrderBy? name}) => _res;
}

class Input_DistrictsPkColumnsInput {
  factory Input_DistrictsPkColumnsInput({required UuidValue id}) =>
      Input_DistrictsPkColumnsInput._({r'id': id});

  Input_DistrictsPkColumnsInput._(this._$data);

  factory Input_DistrictsPkColumnsInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = stringToUuid(l$id);
    return Input_DistrictsPkColumnsInput._(result$data);
  }

  Map<String, dynamic> _$data;

  UuidValue get id => (_$data['id'] as UuidValue);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = uuidToString(l$id);
    return result$data;
  }

  CopyWith_Input_DistrictsPkColumnsInput<Input_DistrictsPkColumnsInput>
  get copyWith => CopyWith_Input_DistrictsPkColumnsInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DistrictsPkColumnsInput ||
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

abstract class CopyWith_Input_DistrictsPkColumnsInput<TRes> {
  factory CopyWith_Input_DistrictsPkColumnsInput(
    Input_DistrictsPkColumnsInput instance,
    TRes Function(Input_DistrictsPkColumnsInput) then,
  ) = _CopyWithImpl_Input_DistrictsPkColumnsInput;

  factory CopyWith_Input_DistrictsPkColumnsInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DistrictsPkColumnsInput;

  TRes call({UuidValue? id});
}

class _CopyWithImpl_Input_DistrictsPkColumnsInput<TRes>
    implements CopyWith_Input_DistrictsPkColumnsInput<TRes> {
  _CopyWithImpl_Input_DistrictsPkColumnsInput(this._instance, this._then);

  final Input_DistrictsPkColumnsInput _instance;

  final TRes Function(Input_DistrictsPkColumnsInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Input_DistrictsPkColumnsInput._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as UuidValue),
    }),
  );
}

class _CopyWithStubImpl_Input_DistrictsPkColumnsInput<TRes>
    implements CopyWith_Input_DistrictsPkColumnsInput<TRes> {
  _CopyWithStubImpl_Input_DistrictsPkColumnsInput(this._res);

  TRes _res;

  call({UuidValue? id}) => _res;
}

class Input_DistrictsSetInput {
  factory Input_DistrictsSetInput({String? name}) =>
      Input_DistrictsSetInput._({if (name != null) r'name': name});

  Input_DistrictsSetInput._(this._$data);

  factory Input_DistrictsSetInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = (l$name as String?);
    }
    return Input_DistrictsSetInput._(result$data);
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

  CopyWith_Input_DistrictsSetInput<Input_DistrictsSetInput> get copyWith =>
      CopyWith_Input_DistrictsSetInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DistrictsSetInput || runtimeType != other.runtimeType) {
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
