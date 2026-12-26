// Part 19 of the schema
part of "schema.graphql.dart";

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
    Enum_OrderBy? id,
    Enum_OrderBy? name,
    Input_PersonsAggregateOrderBy? personsAggregate,
  }) => Input_DisciplinesOrderBy._({
    if (id != null) r'id': id,
    if (name != null) r'name': name,
    if (personsAggregate != null) r'personsAggregate': personsAggregate,
  });

  Input_DisciplinesOrderBy._(this._$data);

  factory Input_DisciplinesOrderBy.fromJson(Map<String, dynamic> data) {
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
    if (data.containsKey('personsAggregate')) {
      final l$personsAggregate = data['personsAggregate'];
      result$data['personsAggregate'] = l$personsAggregate == null
          ? null
          : Input_PersonsAggregateOrderBy.fromJson(
              (l$personsAggregate as Map<String, dynamic>),
            );
    }
    return Input_DisciplinesOrderBy._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_OrderBy? get id => (_$data['id'] as Enum_OrderBy?);

  Enum_OrderBy? get name => (_$data['name'] as Enum_OrderBy?);

  Input_PersonsAggregateOrderBy? get personsAggregate =>
      (_$data['personsAggregate'] as Input_PersonsAggregateOrderBy?);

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
    if (_$data.containsKey('personsAggregate')) {
      final l$personsAggregate = personsAggregate;
      result$data['personsAggregate'] = l$personsAggregate?.toJson();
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
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$personsAggregate = personsAggregate;
    return Object.hashAll([
      _$data.containsKey('id') ? l$id : const {},
      _$data.containsKey('name') ? l$name : const {},
      _$data.containsKey('personsAggregate') ? l$personsAggregate : const {},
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
    Enum_OrderBy? id,
    Enum_OrderBy? name,
    Input_PersonsAggregateOrderBy? personsAggregate,
  });
  CopyWith_Input_PersonsAggregateOrderBy<TRes> get personsAggregate;
}

class _CopyWithImpl_Input_DisciplinesOrderBy<TRes>
    implements CopyWith_Input_DisciplinesOrderBy<TRes> {
  _CopyWithImpl_Input_DisciplinesOrderBy(this._instance, this._then);

  final Input_DisciplinesOrderBy _instance;

  final TRes Function(Input_DisciplinesOrderBy) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? personsAggregate = _undefined,
  }) => _then(
    Input_DisciplinesOrderBy._({
      ..._instance._$data,
      if (id != _undefined) 'id': (id as Enum_OrderBy?),
      if (name != _undefined) 'name': (name as Enum_OrderBy?),
      if (personsAggregate != _undefined)
        'personsAggregate':
            (personsAggregate as Input_PersonsAggregateOrderBy?),
    }),
  );

  CopyWith_Input_PersonsAggregateOrderBy<TRes> get personsAggregate {
    final local$personsAggregate = _instance.personsAggregate;
    return local$personsAggregate == null
        ? CopyWith_Input_PersonsAggregateOrderBy.stub(_then(_instance))
        : CopyWith_Input_PersonsAggregateOrderBy(
            local$personsAggregate,
            (e) => call(personsAggregate: e),
          );
  }
}

class _CopyWithStubImpl_Input_DisciplinesOrderBy<TRes>
    implements CopyWith_Input_DisciplinesOrderBy<TRes> {
  _CopyWithStubImpl_Input_DisciplinesOrderBy(this._res);

  TRes _res;

  call({
    Enum_OrderBy? id,
    Enum_OrderBy? name,
    Input_PersonsAggregateOrderBy? personsAggregate,
  }) => _res;

  CopyWith_Input_PersonsAggregateOrderBy<TRes> get personsAggregate =>
      CopyWith_Input_PersonsAggregateOrderBy.stub(_res);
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
    UuidValue? id,
    String? name,
  }) => Input_DisciplinesStreamCursorValueInput._({
    if (id != null) r'id': id,
    if (name != null) r'name': name,
  });

  Input_DisciplinesStreamCursorValueInput._(this._$data);

  factory Input_DisciplinesStreamCursorValueInput.fromJson(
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
    return Input_DisciplinesStreamCursorValueInput._(result$data);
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

abstract class CopyWith_Input_DisciplinesStreamCursorValueInput<TRes> {
  factory CopyWith_Input_DisciplinesStreamCursorValueInput(
    Input_DisciplinesStreamCursorValueInput instance,
    TRes Function(Input_DisciplinesStreamCursorValueInput) then,
  ) = _CopyWithImpl_Input_DisciplinesStreamCursorValueInput;

  factory CopyWith_Input_DisciplinesStreamCursorValueInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DisciplinesStreamCursorValueInput;

  TRes call({UuidValue? id, String? name});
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

  TRes call({Object? id = _undefined, Object? name = _undefined}) => _then(
    Input_DisciplinesStreamCursorValueInput._({
      ..._instance._$data,
      if (id != _undefined) 'id': (id as UuidValue?),
      if (name != _undefined) 'name': (name as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_DisciplinesStreamCursorValueInput<TRes>
    implements CopyWith_Input_DisciplinesStreamCursorValueInput<TRes> {
  _CopyWithStubImpl_Input_DisciplinesStreamCursorValueInput(this._res);

  TRes _res;

  call({UuidValue? id, String? name}) => _res;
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

abstract class CopyWith_Input_DistrictsSetInput<TRes> {
  factory CopyWith_Input_DistrictsSetInput(
    Input_DistrictsSetInput instance,
    TRes Function(Input_DistrictsSetInput) then,
  ) = _CopyWithImpl_Input_DistrictsSetInput;

  factory CopyWith_Input_DistrictsSetInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DistrictsSetInput;

  TRes call({String? name});
}

class _CopyWithImpl_Input_DistrictsSetInput<TRes>
    implements CopyWith_Input_DistrictsSetInput<TRes> {
  _CopyWithImpl_Input_DistrictsSetInput(this._instance, this._then);

  final Input_DistrictsSetInput _instance;

  final TRes Function(Input_DistrictsSetInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? name = _undefined}) => _then(
    Input_DistrictsSetInput._({
      ..._instance._$data,
      if (name != _undefined) 'name': (name as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_DistrictsSetInput<TRes>
    implements CopyWith_Input_DistrictsSetInput<TRes> {
  _CopyWithStubImpl_Input_DistrictsSetInput(this._res);

  TRes _res;

  call({String? name}) => _res;
}

class Input_DistrictsStreamCursorInput {
  factory Input_DistrictsStreamCursorInput({
    required Input_DistrictsStreamCursorValueInput initialValue,
    Enum_CursorOrdering? ordering,
  }) => Input_DistrictsStreamCursorInput._({
    r'initialValue': initialValue,
    if (ordering != null) r'ordering': ordering,
  });

  Input_DistrictsStreamCursorInput._(this._$data);

  factory Input_DistrictsStreamCursorInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$initialValue = data['initialValue'];
    result$data['initialValue'] =
        Input_DistrictsStreamCursorValueInput.fromJson(
          (l$initialValue as Map<String, dynamic>),
        );
    if (data.containsKey('ordering')) {
      final l$ordering = data['ordering'];
      result$data['ordering'] = l$ordering == null
          ? null
          : fromJson_Enum_CursorOrdering((l$ordering as String));
    }
    return Input_DistrictsStreamCursorInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_DistrictsStreamCursorValueInput get initialValue =>
      (_$data['initialValue'] as Input_DistrictsStreamCursorValueInput);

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

  CopyWith_Input_DistrictsStreamCursorInput<Input_DistrictsStreamCursorInput>
  get copyWith => CopyWith_Input_DistrictsStreamCursorInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DistrictsStreamCursorInput ||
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

abstract class CopyWith_Input_DistrictsStreamCursorInput<TRes> {
  factory CopyWith_Input_DistrictsStreamCursorInput(
    Input_DistrictsStreamCursorInput instance,
    TRes Function(Input_DistrictsStreamCursorInput) then,
  ) = _CopyWithImpl_Input_DistrictsStreamCursorInput;

  factory CopyWith_Input_DistrictsStreamCursorInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DistrictsStreamCursorInput;

  TRes call({
    Input_DistrictsStreamCursorValueInput? initialValue,
    Enum_CursorOrdering? ordering,
  });
  CopyWith_Input_DistrictsStreamCursorValueInput<TRes> get initialValue;
}

class _CopyWithImpl_Input_DistrictsStreamCursorInput<TRes>
    implements CopyWith_Input_DistrictsStreamCursorInput<TRes> {
  _CopyWithImpl_Input_DistrictsStreamCursorInput(this._instance, this._then);

  final Input_DistrictsStreamCursorInput _instance;

  final TRes Function(Input_DistrictsStreamCursorInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? initialValue = _undefined,
    Object? ordering = _undefined,
  }) => _then(
    Input_DistrictsStreamCursorInput._({
      ..._instance._$data,
      if (initialValue != _undefined && initialValue != null)
        'initialValue': (initialValue as Input_DistrictsStreamCursorValueInput),
      if (ordering != _undefined)
        'ordering': (ordering as Enum_CursorOrdering?),
    }),
  );

  CopyWith_Input_DistrictsStreamCursorValueInput<TRes> get initialValue {
    final local$initialValue = _instance.initialValue;
    return CopyWith_Input_DistrictsStreamCursorValueInput(
      local$initialValue,
      (e) => call(initialValue: e),
    );
  }
}

class _CopyWithStubImpl_Input_DistrictsStreamCursorInput<TRes>
    implements CopyWith_Input_DistrictsStreamCursorInput<TRes> {
  _CopyWithStubImpl_Input_DistrictsStreamCursorInput(this._res);

  TRes _res;

  call({
    Input_DistrictsStreamCursorValueInput? initialValue,
    Enum_CursorOrdering? ordering,
  }) => _res;

  CopyWith_Input_DistrictsStreamCursorValueInput<TRes> get initialValue =>
      CopyWith_Input_DistrictsStreamCursorValueInput.stub(_res);
}

class Input_DistrictsStreamCursorValueInput {
  factory Input_DistrictsStreamCursorValueInput({
    UuidValue? id,
    String? name,
  }) => Input_DistrictsStreamCursorValueInput._({
    if (id != null) r'id': id,
    if (name != null) r'name': name,
  });

  Input_DistrictsStreamCursorValueInput._(this._$data);

  factory Input_DistrictsStreamCursorValueInput.fromJson(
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
    return Input_DistrictsStreamCursorValueInput._(result$data);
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

  CopyWith_Input_DistrictsStreamCursorValueInput<
    Input_DistrictsStreamCursorValueInput
  >
  get copyWith =>
      CopyWith_Input_DistrictsStreamCursorValueInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DistrictsStreamCursorValueInput ||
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

abstract class CopyWith_Input_DistrictsStreamCursorValueInput<TRes> {
  factory CopyWith_Input_DistrictsStreamCursorValueInput(
    Input_DistrictsStreamCursorValueInput instance,
    TRes Function(Input_DistrictsStreamCursorValueInput) then,
  ) = _CopyWithImpl_Input_DistrictsStreamCursorValueInput;

  factory CopyWith_Input_DistrictsStreamCursorValueInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DistrictsStreamCursorValueInput;

  TRes call({UuidValue? id, String? name});
}

class _CopyWithImpl_Input_DistrictsStreamCursorValueInput<TRes>
    implements CopyWith_Input_DistrictsStreamCursorValueInput<TRes> {
  _CopyWithImpl_Input_DistrictsStreamCursorValueInput(
    this._instance,
    this._then,
  );

  final Input_DistrictsStreamCursorValueInput _instance;

  final TRes Function(Input_DistrictsStreamCursorValueInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? name = _undefined}) => _then(
    Input_DistrictsStreamCursorValueInput._({
      ..._instance._$data,
      if (id != _undefined) 'id': (id as UuidValue?),
      if (name != _undefined) 'name': (name as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_DistrictsStreamCursorValueInput<TRes>
    implements CopyWith_Input_DistrictsStreamCursorValueInput<TRes> {
  _CopyWithStubImpl_Input_DistrictsStreamCursorValueInput(this._res);

  TRes _res;

  call({UuidValue? id, String? name}) => _res;
}

class Input_DistrictsUpdates {
  factory Input_DistrictsUpdates({
    Input_DistrictsSetInput? $_set,
    required Input_DistrictsBoolExp where,
  }) => Input_DistrictsUpdates._({
    if ($_set != null) r'_set': $_set,
    r'where': where,
  });

  Input_DistrictsUpdates._(this._$data);

  factory Input_DistrictsUpdates.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('_set')) {
      final l$$_set = data['_set'];
      result$data['_set'] = l$$_set == null
          ? null
          : Input_DistrictsSetInput.fromJson((l$$_set as Map<String, dynamic>));
    }
    final l$where = data['where'];
    result$data['where'] = Input_DistrictsBoolExp.fromJson(
      (l$where as Map<String, dynamic>),
    );
    return Input_DistrictsUpdates._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_DistrictsSetInput? get $_set =>
      (_$data['_set'] as Input_DistrictsSetInput?);

  Input_DistrictsBoolExp get where =>
      (_$data['where'] as Input_DistrictsBoolExp);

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

  CopyWith_Input_DistrictsUpdates<Input_DistrictsUpdates> get copyWith =>
      CopyWith_Input_DistrictsUpdates(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DistrictsUpdates || runtimeType != other.runtimeType) {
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

abstract class CopyWith_Input_DistrictsUpdates<TRes> {
  factory CopyWith_Input_DistrictsUpdates(
    Input_DistrictsUpdates instance,
    TRes Function(Input_DistrictsUpdates) then,
  ) = _CopyWithImpl_Input_DistrictsUpdates;

  factory CopyWith_Input_DistrictsUpdates.stub(TRes res) =
      _CopyWithStubImpl_Input_DistrictsUpdates;

  TRes call({Input_DistrictsSetInput? $_set, Input_DistrictsBoolExp? where});
  CopyWith_Input_DistrictsSetInput<TRes> get $_set;
  CopyWith_Input_DistrictsBoolExp<TRes> get where;
}

class _CopyWithImpl_Input_DistrictsUpdates<TRes>
    implements CopyWith_Input_DistrictsUpdates<TRes> {
  _CopyWithImpl_Input_DistrictsUpdates(this._instance, this._then);

  final Input_DistrictsUpdates _instance;

  final TRes Function(Input_DistrictsUpdates) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? $_set = _undefined, Object? where = _undefined}) => _then(
    Input_DistrictsUpdates._({
      ..._instance._$data,
      if ($_set != _undefined) '_set': ($_set as Input_DistrictsSetInput?),
      if (where != _undefined && where != null)
        'where': (where as Input_DistrictsBoolExp),
    }),
  );

  CopyWith_Input_DistrictsSetInput<TRes> get $_set {
    final local$$_set = _instance.$_set;
    return local$$_set == null
        ? CopyWith_Input_DistrictsSetInput.stub(_then(_instance))
        : CopyWith_Input_DistrictsSetInput(local$$_set, (e) => call($_set: e));
  }

  CopyWith_Input_DistrictsBoolExp<TRes> get where {
    final local$where = _instance.where;
    return CopyWith_Input_DistrictsBoolExp(local$where, (e) => call(where: e));
  }
}

class _CopyWithStubImpl_Input_DistrictsUpdates<TRes>
    implements CopyWith_Input_DistrictsUpdates<TRes> {
  _CopyWithStubImpl_Input_DistrictsUpdates(this._res);

  TRes _res;

  call({Input_DistrictsSetInput? $_set, Input_DistrictsBoolExp? where}) => _res;

  CopyWith_Input_DistrictsSetInput<TRes> get $_set =>
      CopyWith_Input_DistrictsSetInput.stub(_res);

  CopyWith_Input_DistrictsBoolExp<TRes> get where =>
      CopyWith_Input_DistrictsBoolExp.stub(_res);
}

class Input_FamiliesBoolExp {
  factory Input_FamiliesBoolExp({
    List<Input_FamiliesBoolExp>? $_and,
    Input_FamiliesBoolExp? $_not,
    List<Input_FamiliesBoolExp>? $_or,
    Input_AddressesBoolExp? address,
    Input_StringComparisonExp? blurhash,
    Input_FamiliesFamiliesBoolExp? children,
    Input_ChurchesBoolExp? church,
    Input_UuidComparisonExp? churchId,
    Input_BigintComparisonExp? color,
    Input_ResolvedContactsBoolExp? contacts,
    Input_DataChecksBoolExp? dataCheck,
    Input_StringComparisonExp? deceasedSpouseName,
    Input_HistoryEditHistoryBoolExp? editHistory,
    Input_HistoryEditHistoryAggregateBoolExp? editHistoryAggregate,
    Input_UuidComparisonExp? id,
    Input_HistoryLatestEditsBoolExp? lastEdit,
    Input_HistoryLatestFatherVisitsBoolExp? lastFatherVisit,
    Input_HistoryLatestVisitsBoolExp? lastVisit,
    Input_DateComparisonExp? marriageDate,
    Input_StringComparisonExp? name,
    Input_StringComparisonExp? notes,
    Input_FamiliesFamiliesBoolExp? parents,
    Input_PersonsBoolExp? persons,
    Input_PersonsAggregateBoolExp? personsAggregate,
    Input_TimestamptzComparisonExp? photoUpdatedAt,
    Input_StringComparisonExp? status,
    Input_StoresBoolExp? stores,
    Input_StoresAggregateBoolExp? storesAggregate,
    Input_ContactsBoolExp? unclaimedContacts,
    Input_BooleanComparisonExp? userCanEdit,
    Input_HistoryVisitHistoryBoolExp? visitHistory,
    Input_HistoryVisitHistoryAggregateBoolExp? visitHistoryAggregate,
  }) => Input_FamiliesBoolExp._({
    if ($_and != null) r'_and': $_and,
    if ($_not != null) r'_not': $_not,
    if ($_or != null) r'_or': $_or,
    if (address != null) r'address': address,
    if (blurhash != null) r'blurhash': blurhash,
    if (children != null) r'children': children,
    if (church != null) r'church': church,
    if (churchId != null) r'churchId': churchId,
    if (color != null) r'color': color,
    if (contacts != null) r'contacts': contacts,
    if (dataCheck != null) r'dataCheck': dataCheck,
    if (deceasedSpouseName != null) r'deceasedSpouseName': deceasedSpouseName,
    if (editHistory != null) r'editHistory': editHistory,
    if (editHistoryAggregate != null)
      r'editHistoryAggregate': editHistoryAggregate,
    if (id != null) r'id': id,
    if (lastEdit != null) r'lastEdit': lastEdit,
    if (lastFatherVisit != null) r'lastFatherVisit': lastFatherVisit,
    if (lastVisit != null) r'lastVisit': lastVisit,
    if (marriageDate != null) r'marriageDate': marriageDate,
    if (name != null) r'name': name,
    if (notes != null) r'notes': notes,
    if (parents != null) r'parents': parents,
    if (persons != null) r'persons': persons,
    if (personsAggregate != null) r'personsAggregate': personsAggregate,
    if (photoUpdatedAt != null) r'photoUpdatedAt': photoUpdatedAt,
    if (status != null) r'status': status,
    if (stores != null) r'stores': stores,
    if (storesAggregate != null) r'storesAggregate': storesAggregate,
    if (unclaimedContacts != null) r'unclaimedContacts': unclaimedContacts,
    if (userCanEdit != null) r'userCanEdit': userCanEdit,
    if (visitHistory != null) r'visitHistory': visitHistory,
    if (visitHistoryAggregate != null)
      r'visitHistoryAggregate': visitHistoryAggregate,
  });

  Input_FamiliesBoolExp._(this._$data);

  factory Input_FamiliesBoolExp.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('_and')) {
      final l$$_and = data['_and'];
      result$data['_and'] = (l$$_and as List<dynamic>?)
          ?.map(
            (e) => Input_FamiliesBoolExp.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
    }
    if (data.containsKey('_not')) {
      final l$$_not = data['_not'];
      result$data['_not'] = l$$_not == null
          ? null
          : Input_FamiliesBoolExp.fromJson((l$$_not as Map<String, dynamic>));
    }
    if (data.containsKey('_or')) {
      final l$$_or = data['_or'];
      result$data['_or'] = (l$$_or as List<dynamic>?)
          ?.map(
            (e) => Input_FamiliesBoolExp.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
    }
    if (data.containsKey('address')) {
      final l$address = data['address'];
      result$data['address'] = l$address == null
          ? null
          : Input_AddressesBoolExp.fromJson(
              (l$address as Map<String, dynamic>),
            );
    }
    if (data.containsKey('blurhash')) {
      final l$blurhash = data['blurhash'];
      result$data['blurhash'] = l$blurhash == null
          ? null
          : Input_StringComparisonExp.fromJson(
              (l$blurhash as Map<String, dynamic>),
            );
    }
    if (data.containsKey('children')) {
      final l$children = data['children'];
      result$data['children'] = l$children == null
          ? null
          : Input_FamiliesFamiliesBoolExp.fromJson(
              (l$children as Map<String, dynamic>),
            );
    }
    if (data.containsKey('church')) {
      final l$church = data['church'];
      result$data['church'] = l$church == null
          ? null
          : Input_ChurchesBoolExp.fromJson((l$church as Map<String, dynamic>));
    }
    if (data.containsKey('churchId')) {
      final l$churchId = data['churchId'];
      result$data['churchId'] = l$churchId == null
          ? null
          : Input_UuidComparisonExp.fromJson(
              (l$churchId as Map<String, dynamic>),
            );
    }
    if (data.containsKey('color')) {
      final l$color = data['color'];
      result$data['color'] = l$color == null
          ? null
          : Input_BigintComparisonExp.fromJson(
              (l$color as Map<String, dynamic>),
            );
    }
    if (data.containsKey('contacts')) {
      final l$contacts = data['contacts'];
      result$data['contacts'] = l$contacts == null
          ? null
          : Input_ResolvedContactsBoolExp.fromJson(
              (l$contacts as Map<String, dynamic>),
            );
    }
    if (data.containsKey('dataCheck')) {
      final l$dataCheck = data['dataCheck'];
      result$data['dataCheck'] = l$dataCheck == null
          ? null
          : Input_DataChecksBoolExp.fromJson(
              (l$dataCheck as Map<String, dynamic>),
            );
    }
    if (data.containsKey('deceasedSpouseName')) {
      final l$deceasedSpouseName = data['deceasedSpouseName'];
      result$data['deceasedSpouseName'] = l$deceasedSpouseName == null
          ? null
          : Input_StringComparisonExp.fromJson(
              (l$deceasedSpouseName as Map<String, dynamic>),
            );
    }
    if (data.containsKey('editHistory')) {
      final l$editHistory = data['editHistory'];
      result$data['editHistory'] = l$editHistory == null
          ? null
          : Input_HistoryEditHistoryBoolExp.fromJson(
              (l$editHistory as Map<String, dynamic>),
            );
    }
    if (data.containsKey('editHistoryAggregate')) {
      final l$editHistoryAggregate = data['editHistoryAggregate'];
      result$data['editHistoryAggregate'] = l$editHistoryAggregate == null
          ? null
          : Input_HistoryEditHistoryAggregateBoolExp.fromJson(
              (l$editHistoryAggregate as Map<String, dynamic>),
            );
    }
    if (data.containsKey('id')) {
      final l$id = data['id'];
      result$data['id'] = l$id == null
          ? null
          : Input_UuidComparisonExp.fromJson((l$id as Map<String, dynamic>));
    }
    if (data.containsKey('lastEdit')) {
      final l$lastEdit = data['lastEdit'];
      result$data['lastEdit'] = l$lastEdit == null
          ? null
          : Input_HistoryLatestEditsBoolExp.fromJson(
              (l$lastEdit as Map<String, dynamic>),
            );
    }
    if (data.containsKey('lastFatherVisit')) {
      final l$lastFatherVisit = data['lastFatherVisit'];
      result$data['lastFatherVisit'] = l$lastFatherVisit == null
          ? null
          : Input_HistoryLatestFatherVisitsBoolExp.fromJson(
              (l$lastFatherVisit as Map<String, dynamic>),
            );
    }
    if (data.containsKey('lastVisit')) {
      final l$lastVisit = data['lastVisit'];
      result$data['lastVisit'] = l$lastVisit == null
          ? null
          : Input_HistoryLatestVisitsBoolExp.fromJson(
              (l$lastVisit as Map<String, dynamic>),
            );
    }
    if (data.containsKey('marriageDate')) {
      final l$marriageDate = data['marriageDate'];
      result$data['marriageDate'] = l$marriageDate == null
          ? null
          : Input_DateComparisonExp.fromJson(
              (l$marriageDate as Map<String, dynamic>),
            );
    }
    if (data.containsKey('name')) {
      final l$name = data['name'];
      result$data['name'] = l$name == null
          ? null
          : Input_StringComparisonExp.fromJson(
              (l$name as Map<String, dynamic>),
            );
    }
    if (data.containsKey('notes')) {
      final l$notes = data['notes'];
      result$data['notes'] = l$notes == null
          ? null
          : Input_StringComparisonExp.fromJson(
              (l$notes as Map<String, dynamic>),
            );
    }
    if (data.containsKey('parents')) {
      final l$parents = data['parents'];
      result$data['parents'] = l$parents == null
          ? null
          : Input_FamiliesFamiliesBoolExp.fromJson(
              (l$parents as Map<String, dynamic>),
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
    if (data.containsKey('photoUpdatedAt')) {
      final l$photoUpdatedAt = data['photoUpdatedAt'];
      result$data['photoUpdatedAt'] = l$photoUpdatedAt == null
          ? null
          : Input_TimestamptzComparisonExp.fromJson(
              (l$photoUpdatedAt as Map<String, dynamic>),
            );
    }
    if (data.containsKey('status')) {
      final l$status = data['status'];
      result$data['status'] = l$status == null
          ? null
          : Input_StringComparisonExp.fromJson(
              (l$status as Map<String, dynamic>),
            );
    }
    if (data.containsKey('stores')) {
      final l$stores = data['stores'];
      result$data['stores'] = l$stores == null
          ? null
          : Input_StoresBoolExp.fromJson((l$stores as Map<String, dynamic>));
    }
    if (data.containsKey('storesAggregate')) {
      final l$storesAggregate = data['storesAggregate'];
      result$data['storesAggregate'] = l$storesAggregate == null
          ? null
          : Input_StoresAggregateBoolExp.fromJson(
              (l$storesAggregate as Map<String, dynamic>),
            );
    }
    if (data.containsKey('unclaimedContacts')) {
      final l$unclaimedContacts = data['unclaimedContacts'];
      result$data['unclaimedContacts'] = l$unclaimedContacts == null
          ? null
          : Input_ContactsBoolExp.fromJson(
              (l$unclaimedContacts as Map<String, dynamic>),
            );
    }
    if (data.containsKey('userCanEdit')) {
      final l$userCanEdit = data['userCanEdit'];
      result$data['userCanEdit'] = l$userCanEdit == null
          ? null
          : Input_BooleanComparisonExp.fromJson(
              (l$userCanEdit as Map<String, dynamic>),
            );
    }
    if (data.containsKey('visitHistory')) {
      final l$visitHistory = data['visitHistory'];
      result$data['visitHistory'] = l$visitHistory == null
          ? null
          : Input_HistoryVisitHistoryBoolExp.fromJson(
              (l$visitHistory as Map<String, dynamic>),
            );
    }
    if (data.containsKey('visitHistoryAggregate')) {
      final l$visitHistoryAggregate = data['visitHistoryAggregate'];
      result$data['visitHistoryAggregate'] = l$visitHistoryAggregate == null
          ? null
          : Input_HistoryVisitHistoryAggregateBoolExp.fromJson(
              (l$visitHistoryAggregate as Map<String, dynamic>),
            );
    }
    return Input_FamiliesBoolExp._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_FamiliesBoolExp>? get $_and =>
      (_$data['_and'] as List<Input_FamiliesBoolExp>?);

  Input_FamiliesBoolExp? get $_not =>
      (_$data['_not'] as Input_FamiliesBoolExp?);

  List<Input_FamiliesBoolExp>? get $_or =>
      (_$data['_or'] as List<Input_FamiliesBoolExp>?);

  Input_AddressesBoolExp? get address =>
      (_$data['address'] as Input_AddressesBoolExp?);

  Input_StringComparisonExp? get blurhash =>
      (_$data['blurhash'] as Input_StringComparisonExp?);

  Input_FamiliesFamiliesBoolExp? get children =>
      (_$data['children'] as Input_FamiliesFamiliesBoolExp?);

  Input_ChurchesBoolExp? get church =>
      (_$data['church'] as Input_ChurchesBoolExp?);

  Input_UuidComparisonExp? get churchId =>
      (_$data['churchId'] as Input_UuidComparisonExp?);

  Input_BigintComparisonExp? get color =>
      (_$data['color'] as Input_BigintComparisonExp?);

  Input_ResolvedContactsBoolExp? get contacts =>
      (_$data['contacts'] as Input_ResolvedContactsBoolExp?);

  Input_DataChecksBoolExp? get dataCheck =>
      (_$data['dataCheck'] as Input_DataChecksBoolExp?);

  Input_StringComparisonExp? get deceasedSpouseName =>
      (_$data['deceasedSpouseName'] as Input_StringComparisonExp?);

  Input_HistoryEditHistoryBoolExp? get editHistory =>
      (_$data['editHistory'] as Input_HistoryEditHistoryBoolExp?);

  Input_HistoryEditHistoryAggregateBoolExp? get editHistoryAggregate =>
      (_$data['editHistoryAggregate']
          as Input_HistoryEditHistoryAggregateBoolExp?);

  Input_UuidComparisonExp? get id => (_$data['id'] as Input_UuidComparisonExp?);

  Input_HistoryLatestEditsBoolExp? get lastEdit =>
      (_$data['lastEdit'] as Input_HistoryLatestEditsBoolExp?);

  Input_HistoryLatestFatherVisitsBoolExp? get lastFatherVisit =>
      (_$data['lastFatherVisit'] as Input_HistoryLatestFatherVisitsBoolExp?);

  Input_HistoryLatestVisitsBoolExp? get lastVisit =>
      (_$data['lastVisit'] as Input_HistoryLatestVisitsBoolExp?);

  Input_DateComparisonExp? get marriageDate =>
      (_$data['marriageDate'] as Input_DateComparisonExp?);

  Input_StringComparisonExp? get name =>
      (_$data['name'] as Input_StringComparisonExp?);

  Input_StringComparisonExp? get notes =>
      (_$data['notes'] as Input_StringComparisonExp?);

  Input_FamiliesFamiliesBoolExp? get parents =>
      (_$data['parents'] as Input_FamiliesFamiliesBoolExp?);

  Input_PersonsBoolExp? get persons =>
      (_$data['persons'] as Input_PersonsBoolExp?);

  Input_PersonsAggregateBoolExp? get personsAggregate =>
      (_$data['personsAggregate'] as Input_PersonsAggregateBoolExp?);

  Input_TimestamptzComparisonExp? get photoUpdatedAt =>
      (_$data['photoUpdatedAt'] as Input_TimestamptzComparisonExp?);

  Input_StringComparisonExp? get status =>
      (_$data['status'] as Input_StringComparisonExp?);

  Input_StoresBoolExp? get stores => (_$data['stores'] as Input_StoresBoolExp?);

  Input_StoresAggregateBoolExp? get storesAggregate =>
      (_$data['storesAggregate'] as Input_StoresAggregateBoolExp?);

  Input_ContactsBoolExp? get unclaimedContacts =>
      (_$data['unclaimedContacts'] as Input_ContactsBoolExp?);

  Input_BooleanComparisonExp? get userCanEdit =>
      (_$data['userCanEdit'] as Input_BooleanComparisonExp?);

  Input_HistoryVisitHistoryBoolExp? get visitHistory =>
      (_$data['visitHistory'] as Input_HistoryVisitHistoryBoolExp?);

  Input_HistoryVisitHistoryAggregateBoolExp? get visitHistoryAggregate =>
      (_$data['visitHistoryAggregate']
          as Input_HistoryVisitHistoryAggregateBoolExp?);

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
    if (_$data.containsKey('address')) {
      final l$address = address;
      result$data['address'] = l$address?.toJson();
    }
    if (_$data.containsKey('blurhash')) {
      final l$blurhash = blurhash;
      result$data['blurhash'] = l$blurhash?.toJson();
    }
    if (_$data.containsKey('children')) {
      final l$children = children;
      result$data['children'] = l$children?.toJson();
    }
    if (_$data.containsKey('church')) {
      final l$church = church;
      result$data['church'] = l$church?.toJson();
    }
    if (_$data.containsKey('churchId')) {
      final l$churchId = churchId;
      result$data['churchId'] = l$churchId?.toJson();
    }
    if (_$data.containsKey('color')) {
      final l$color = color;
      result$data['color'] = l$color?.toJson();
    }
    if (_$data.containsKey('contacts')) {
      final l$contacts = contacts;
      result$data['contacts'] = l$contacts?.toJson();
    }
    if (_$data.containsKey('dataCheck')) {
      final l$dataCheck = dataCheck;
      result$data['dataCheck'] = l$dataCheck?.toJson();
    }
    if (_$data.containsKey('deceasedSpouseName')) {
      final l$deceasedSpouseName = deceasedSpouseName;
      result$data['deceasedSpouseName'] = l$deceasedSpouseName?.toJson();
    }
    if (_$data.containsKey('editHistory')) {
      final l$editHistory = editHistory;
      result$data['editHistory'] = l$editHistory?.toJson();
    }
    if (_$data.containsKey('editHistoryAggregate')) {
      final l$editHistoryAggregate = editHistoryAggregate;
      result$data['editHistoryAggregate'] = l$editHistoryAggregate?.toJson();
    }
    if (_$data.containsKey('id')) {
      final l$id = id;
      result$data['id'] = l$id?.toJson();
    }
    if (_$data.containsKey('lastEdit')) {
      final l$lastEdit = lastEdit;
      result$data['lastEdit'] = l$lastEdit?.toJson();
    }
    if (_$data.containsKey('lastFatherVisit')) {
      final l$lastFatherVisit = lastFatherVisit;
      result$data['lastFatherVisit'] = l$lastFatherVisit?.toJson();
    }
    if (_$data.containsKey('lastVisit')) {
      final l$lastVisit = lastVisit;
      result$data['lastVisit'] = l$lastVisit?.toJson();
    }
    if (_$data.containsKey('marriageDate')) {
      final l$marriageDate = marriageDate;
      result$data['marriageDate'] = l$marriageDate?.toJson();
    }
    if (_$data.containsKey('name')) {
      final l$name = name;
      result$data['name'] = l$name?.toJson();
    }
    if (_$data.containsKey('notes')) {
      final l$notes = notes;
      result$data['notes'] = l$notes?.toJson();
    }
    if (_$data.containsKey('parents')) {
      final l$parents = parents;
      result$data['parents'] = l$parents?.toJson();
    }
    if (_$data.containsKey('persons')) {
      final l$persons = persons;
      result$data['persons'] = l$persons?.toJson();
    }
    if (_$data.containsKey('personsAggregate')) {
      final l$personsAggregate = personsAggregate;
      result$data['personsAggregate'] = l$personsAggregate?.toJson();
    }
    if (_$data.containsKey('photoUpdatedAt')) {
      final l$photoUpdatedAt = photoUpdatedAt;
      result$data['photoUpdatedAt'] = l$photoUpdatedAt?.toJson();
    }
    if (_$data.containsKey('status')) {
      final l$status = status;
      result$data['status'] = l$status?.toJson();
    }
    if (_$data.containsKey('stores')) {
      final l$stores = stores;
      result$data['stores'] = l$stores?.toJson();
    }
    if (_$data.containsKey('storesAggregate')) {
      final l$storesAggregate = storesAggregate;
      result$data['storesAggregate'] = l$storesAggregate?.toJson();
    }
    if (_$data.containsKey('unclaimedContacts')) {
      final l$unclaimedContacts = unclaimedContacts;
      result$data['unclaimedContacts'] = l$unclaimedContacts?.toJson();
    }
    if (_$data.containsKey('userCanEdit')) {
      final l$userCanEdit = userCanEdit;
      result$data['userCanEdit'] = l$userCanEdit?.toJson();
    }
    if (_$data.containsKey('visitHistory')) {
      final l$visitHistory = visitHistory;
      result$data['visitHistory'] = l$visitHistory?.toJson();
    }
    if (_$data.containsKey('visitHistoryAggregate')) {
      final l$visitHistoryAggregate = visitHistoryAggregate;
      result$data['visitHistoryAggregate'] = l$visitHistoryAggregate?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_FamiliesBoolExp<Input_FamiliesBoolExp> get copyWith =>
      CopyWith_Input_FamiliesBoolExp(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_FamiliesBoolExp || runtimeType != other.runtimeType) {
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
    final l$address = address;
    final lOther$address = other.address;
    if (_$data.containsKey('address') != other._$data.containsKey('address')) {
      return false;
    }
    if (l$address != lOther$address) {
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
    final l$children = children;
    final lOther$children = other.children;
    if (_$data.containsKey('children') !=
        other._$data.containsKey('children')) {
      return false;
    }
    if (l$children != lOther$children) {
      return false;
    }
    final l$church = church;
    final lOther$church = other.church;
    if (_$data.containsKey('church') != other._$data.containsKey('church')) {
      return false;
    }
    if (l$church != lOther$church) {
      return false;
    }
    final l$churchId = churchId;
    final lOther$churchId = other.churchId;
    if (_$data.containsKey('churchId') !=
        other._$data.containsKey('churchId')) {
      return false;
    }
    if (l$churchId != lOther$churchId) {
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
    final l$contacts = contacts;
    final lOther$contacts = other.contacts;
    if (_$data.containsKey('contacts') !=
        other._$data.containsKey('contacts')) {
      return false;
    }
    if (l$contacts != lOther$contacts) {
      return false;
    }
    final l$dataCheck = dataCheck;
    final lOther$dataCheck = other.dataCheck;
    if (_$data.containsKey('dataCheck') !=
        other._$data.containsKey('dataCheck')) {
      return false;
    }
    if (l$dataCheck != lOther$dataCheck) {
      return false;
    }
    final l$deceasedSpouseName = deceasedSpouseName;
    final lOther$deceasedSpouseName = other.deceasedSpouseName;
    if (_$data.containsKey('deceasedSpouseName') !=
        other._$data.containsKey('deceasedSpouseName')) {
      return false;
    }
    if (l$deceasedSpouseName != lOther$deceasedSpouseName) {
      return false;
    }
    final l$editHistory = editHistory;
    final lOther$editHistory = other.editHistory;
    if (_$data.containsKey('editHistory') !=
        other._$data.containsKey('editHistory')) {
      return false;
    }
    if (l$editHistory != lOther$editHistory) {
      return false;
    }
    final l$editHistoryAggregate = editHistoryAggregate;
    final lOther$editHistoryAggregate = other.editHistoryAggregate;
    if (_$data.containsKey('editHistoryAggregate') !=
        other._$data.containsKey('editHistoryAggregate')) {
      return false;
    }
    if (l$editHistoryAggregate != lOther$editHistoryAggregate) {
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
    final l$lastEdit = lastEdit;
    final lOther$lastEdit = other.lastEdit;
    if (_$data.containsKey('lastEdit') !=
        other._$data.containsKey('lastEdit')) {
      return false;
    }
    if (l$lastEdit != lOther$lastEdit) {
      return false;
    }
    final l$lastFatherVisit = lastFatherVisit;
    final lOther$lastFatherVisit = other.lastFatherVisit;
    if (_$data.containsKey('lastFatherVisit') !=
        other._$data.containsKey('lastFatherVisit')) {
      return false;
    }
    if (l$lastFatherVisit != lOther$lastFatherVisit) {
      return false;
    }
    final l$lastVisit = lastVisit;
    final lOther$lastVisit = other.lastVisit;
    if (_$data.containsKey('lastVisit') !=
        other._$data.containsKey('lastVisit')) {
      return false;
    }
    if (l$lastVisit != lOther$lastVisit) {
      return false;
    }
    final l$marriageDate = marriageDate;
    final lOther$marriageDate = other.marriageDate;
    if (_$data.containsKey('marriageDate') !=
        other._$data.containsKey('marriageDate')) {
      return false;
    }
    if (l$marriageDate != lOther$marriageDate) {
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
    final l$notes = notes;
    final lOther$notes = other.notes;
    if (_$data.containsKey('notes') != other._$data.containsKey('notes')) {
      return false;
    }
    if (l$notes != lOther$notes) {
      return false;
    }
    final l$parents = parents;
    final lOther$parents = other.parents;
    if (_$data.containsKey('parents') != other._$data.containsKey('parents')) {
      return false;
    }
    if (l$parents != lOther$parents) {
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
    final l$photoUpdatedAt = photoUpdatedAt;
    final lOther$photoUpdatedAt = other.photoUpdatedAt;
    if (_$data.containsKey('photoUpdatedAt') !=
        other._$data.containsKey('photoUpdatedAt')) {
      return false;
    }
    if (l$photoUpdatedAt != lOther$photoUpdatedAt) {
      return false;
    }
    final l$status = status;
    final lOther$status = other.status;
    if (_$data.containsKey('status') != other._$data.containsKey('status')) {
      return false;
    }
    if (l$status != lOther$status) {
      return false;
    }
    final l$stores = stores;
    final lOther$stores = other.stores;
    if (_$data.containsKey('stores') != other._$data.containsKey('stores')) {
      return false;
    }
    if (l$stores != lOther$stores) {
      return false;
    }
    final l$storesAggregate = storesAggregate;
    final lOther$storesAggregate = other.storesAggregate;
    if (_$data.containsKey('storesAggregate') !=
        other._$data.containsKey('storesAggregate')) {
      return false;
    }
    if (l$storesAggregate != lOther$storesAggregate) {
      return false;
    }
    final l$unclaimedContacts = unclaimedContacts;
    final lOther$unclaimedContacts = other.unclaimedContacts;
    if (_$data.containsKey('unclaimedContacts') !=
        other._$data.containsKey('unclaimedContacts')) {
      return false;
    }
    if (l$unclaimedContacts != lOther$unclaimedContacts) {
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
    final l$visitHistory = visitHistory;
    final lOther$visitHistory = other.visitHistory;
    if (_$data.containsKey('visitHistory') !=
        other._$data.containsKey('visitHistory')) {
      return false;
    }
    if (l$visitHistory != lOther$visitHistory) {
      return false;
    }
    final l$visitHistoryAggregate = visitHistoryAggregate;
    final lOther$visitHistoryAggregate = other.visitHistoryAggregate;
    if (_$data.containsKey('visitHistoryAggregate') !=
        other._$data.containsKey('visitHistoryAggregate')) {
      return false;
    }
    if (l$visitHistoryAggregate != lOther$visitHistoryAggregate) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$$_and = $_and;
    final l$$_not = $_not;
    final l$$_or = $_or;
    final l$address = address;
    final l$blurhash = blurhash;
    final l$children = children;
    final l$church = church;
    final l$churchId = churchId;
    final l$color = color;
    final l$contacts = contacts;
    final l$dataCheck = dataCheck;
    final l$deceasedSpouseName = deceasedSpouseName;
    final l$editHistory = editHistory;
    final l$editHistoryAggregate = editHistoryAggregate;
    final l$id = id;
    final l$lastEdit = lastEdit;
    final l$lastFatherVisit = lastFatherVisit;
    final l$lastVisit = lastVisit;
    final l$marriageDate = marriageDate;
    final l$name = name;
    final l$notes = notes;
    final l$parents = parents;
    final l$persons = persons;
    final l$personsAggregate = personsAggregate;
    final l$photoUpdatedAt = photoUpdatedAt;
    final l$status = status;
    final l$stores = stores;
    final l$storesAggregate = storesAggregate;
    final l$unclaimedContacts = unclaimedContacts;
    final l$userCanEdit = userCanEdit;
    final l$visitHistory = visitHistory;
    final l$visitHistoryAggregate = visitHistoryAggregate;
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
      _$data.containsKey('address') ? l$address : const {},
      _$data.containsKey('blurhash') ? l$blurhash : const {},
      _$data.containsKey('children') ? l$children : const {},
      _$data.containsKey('church') ? l$church : const {},
      _$data.containsKey('churchId') ? l$churchId : const {},
      _$data.containsKey('color') ? l$color : const {},
      _$data.containsKey('contacts') ? l$contacts : const {},
      _$data.containsKey('dataCheck') ? l$dataCheck : const {},
      _$data.containsKey('deceasedSpouseName')
          ? l$deceasedSpouseName
          : const {},
      _$data.containsKey('editHistory') ? l$editHistory : const {},
      _$data.containsKey('editHistoryAggregate')
          ? l$editHistoryAggregate
          : const {},
      _$data.containsKey('id') ? l$id : const {},
      _$data.containsKey('lastEdit') ? l$lastEdit : const {},
      _$data.containsKey('lastFatherVisit') ? l$lastFatherVisit : const {},
      _$data.containsKey('lastVisit') ? l$lastVisit : const {},
      _$data.containsKey('marriageDate') ? l$marriageDate : const {},
      _$data.containsKey('name') ? l$name : const {},
      _$data.containsKey('notes') ? l$notes : const {},
      _$data.containsKey('parents') ? l$parents : const {},
      _$data.containsKey('persons') ? l$persons : const {},
      _$data.containsKey('personsAggregate') ? l$personsAggregate : const {},
      _$data.containsKey('photoUpdatedAt') ? l$photoUpdatedAt : const {},
      _$data.containsKey('status') ? l$status : const {},
      _$data.containsKey('stores') ? l$stores : const {},
      _$data.containsKey('storesAggregate') ? l$storesAggregate : const {},
      _$data.containsKey('unclaimedContacts') ? l$unclaimedContacts : const {},
      _$data.containsKey('userCanEdit') ? l$userCanEdit : const {},
      _$data.containsKey('visitHistory') ? l$visitHistory : const {},
      _$data.containsKey('visitHistoryAggregate')
          ? l$visitHistoryAggregate
          : const {},
    ]);
  }
}
