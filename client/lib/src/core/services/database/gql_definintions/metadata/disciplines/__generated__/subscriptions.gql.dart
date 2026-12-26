import '../../../../../../graphql/__generated__/schema.graphql.dart';

import 'package:church_admin/src/core/graphql/scalars.dart';
import 'package:gql/ast.dart';

class Variables_Subscription_watchAllDisciplines {
  factory Variables_Subscription_watchAllDisciplines({
    List<Input_DisciplinesBoolExp>? where,
    List<Input_DisciplinesOrderBy>? orderBy,
    int? limit,
  }) => Variables_Subscription_watchAllDisciplines._({
    if (where != null) r'where': where,
    if (orderBy != null) r'orderBy': orderBy,
    if (limit != null) r'limit': limit,
  });

  Variables_Subscription_watchAllDisciplines._(this._$data);

  factory Variables_Subscription_watchAllDisciplines.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('where')) {
      final l$where = data['where'];
      result$data['where'] = (l$where as List<dynamic>?)
          ?.map(
            (e) =>
                Input_DisciplinesBoolExp.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
    }
    if (data.containsKey('orderBy')) {
      final l$orderBy = data['orderBy'];
      result$data['orderBy'] = (l$orderBy as List<dynamic>?)
          ?.map(
            (e) =>
                Input_DisciplinesOrderBy.fromJson((e as Map<String, dynamic>)),
          )
          .toList();
    }
    if (data.containsKey('limit')) {
      final l$limit = data['limit'];
      result$data['limit'] = (l$limit as int?);
    }
    return Variables_Subscription_watchAllDisciplines._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_DisciplinesBoolExp>? get where =>
      (_$data['where'] as List<Input_DisciplinesBoolExp>?);

  List<Input_DisciplinesOrderBy>? get orderBy =>
      (_$data['orderBy'] as List<Input_DisciplinesOrderBy>?);

  int? get limit => (_$data['limit'] as int?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('where')) {
      final l$where = where;
      result$data['where'] = l$where?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('orderBy')) {
      final l$orderBy = orderBy;
      result$data['orderBy'] = l$orderBy?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('limit')) {
      final l$limit = limit;
      result$data['limit'] = l$limit;
    }
    return result$data;
  }

  CopyWith_Variables_Subscription_watchAllDisciplines<
    Variables_Subscription_watchAllDisciplines
  >
  get copyWith =>
      CopyWith_Variables_Subscription_watchAllDisciplines(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables_Subscription_watchAllDisciplines ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$where = where;
    final lOther$where = other.where;
    if (_$data.containsKey('where') != other._$data.containsKey('where')) {
      return false;
    }
    if (l$where != null && lOther$where != null) {
      if (l$where.length != lOther$where.length) {
        return false;
      }
      for (int i = 0; i < l$where.length; i++) {
        final l$where$entry = l$where[i];
        final lOther$where$entry = lOther$where[i];
        if (l$where$entry != lOther$where$entry) {
          return false;
        }
      }
    } else if (l$where != lOther$where) {
      return false;
    }
    final l$orderBy = orderBy;
    final lOther$orderBy = other.orderBy;
    if (_$data.containsKey('orderBy') != other._$data.containsKey('orderBy')) {
      return false;
    }
    if (l$orderBy != null && lOther$orderBy != null) {
      if (l$orderBy.length != lOther$orderBy.length) {
        return false;
      }
      for (int i = 0; i < l$orderBy.length; i++) {
        final l$orderBy$entry = l$orderBy[i];
        final lOther$orderBy$entry = lOther$orderBy[i];
        if (l$orderBy$entry != lOther$orderBy$entry) {
          return false;
        }
      }
    } else if (l$orderBy != lOther$orderBy) {
      return false;
    }
    final l$limit = limit;
    final lOther$limit = other.limit;
    if (_$data.containsKey('limit') != other._$data.containsKey('limit')) {
      return false;
    }
    if (l$limit != lOther$limit) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$where = where;
    final l$orderBy = orderBy;
    final l$limit = limit;
    return Object.hashAll([
      _$data.containsKey('where')
          ? l$where == null
                ? null
                : Object.hashAll(l$where.map((v) => v))
          : const {},
      _$data.containsKey('orderBy')
          ? l$orderBy == null
                ? null
                : Object.hashAll(l$orderBy.map((v) => v))
          : const {},
      _$data.containsKey('limit') ? l$limit : const {},
    ]);
  }
}

abstract class CopyWith_Variables_Subscription_watchAllDisciplines<TRes> {
  factory CopyWith_Variables_Subscription_watchAllDisciplines(
    Variables_Subscription_watchAllDisciplines instance,
    TRes Function(Variables_Subscription_watchAllDisciplines) then,
  ) = _CopyWithImpl_Variables_Subscription_watchAllDisciplines;

  factory CopyWith_Variables_Subscription_watchAllDisciplines.stub(TRes res) =
      _CopyWithStubImpl_Variables_Subscription_watchAllDisciplines;

  TRes call({
    List<Input_DisciplinesBoolExp>? where,
    List<Input_DisciplinesOrderBy>? orderBy,
    int? limit,
  });
}

class _CopyWithImpl_Variables_Subscription_watchAllDisciplines<TRes>
    implements CopyWith_Variables_Subscription_watchAllDisciplines<TRes> {
  _CopyWithImpl_Variables_Subscription_watchAllDisciplines(
    this._instance,
    this._then,
  );

  final Variables_Subscription_watchAllDisciplines _instance;

  final TRes Function(Variables_Subscription_watchAllDisciplines) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? where = _undefined,
    Object? orderBy = _undefined,
    Object? limit = _undefined,
  }) => _then(
    Variables_Subscription_watchAllDisciplines._({
      ..._instance._$data,
      if (where != _undefined)
        'where': (where as List<Input_DisciplinesBoolExp>?),
      if (orderBy != _undefined)
        'orderBy': (orderBy as List<Input_DisciplinesOrderBy>?),
      if (limit != _undefined) 'limit': (limit as int?),
    }),
  );
}

class _CopyWithStubImpl_Variables_Subscription_watchAllDisciplines<TRes>
    implements CopyWith_Variables_Subscription_watchAllDisciplines<TRes> {
  _CopyWithStubImpl_Variables_Subscription_watchAllDisciplines(this._res);

  TRes _res;

  call({
    List<Input_DisciplinesBoolExp>? where,
    List<Input_DisciplinesOrderBy>? orderBy,
    int? limit,
  }) => _res;
}

class Subscription_watchAllDisciplines {
  Subscription_watchAllDisciplines({required this.disciplines});

  factory Subscription_watchAllDisciplines.fromJson(Map<String, dynamic> json) {
    final l$disciplines = json['disciplines'];
    return Subscription_watchAllDisciplines(
      disciplines: (l$disciplines as List<dynamic>)
          .map(
            (e) => Subscription_watchAllDisciplines_disciplines.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
    );
  }

  final List<Subscription_watchAllDisciplines_disciplines> disciplines;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$disciplines = disciplines;
    _resultData['disciplines'] = l$disciplines.map((e) => e.toJson()).toList();
    return _resultData;
  }

  @override
  int get hashCode {
    final l$disciplines = disciplines;
    return Object.hashAll([Object.hashAll(l$disciplines.map((v) => v))]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Subscription_watchAllDisciplines ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$disciplines = disciplines;
    final lOther$disciplines = other.disciplines;
    if (l$disciplines.length != lOther$disciplines.length) {
      return false;
    }
    for (int i = 0; i < l$disciplines.length; i++) {
      final l$disciplines$entry = l$disciplines[i];
      final lOther$disciplines$entry = lOther$disciplines[i];
      if (l$disciplines$entry != lOther$disciplines$entry) {
        return false;
      }
    }
    return true;
  }
}

extension UtilityExtension_Subscription_watchAllDisciplines
    on Subscription_watchAllDisciplines {
  CopyWith_Subscription_watchAllDisciplines<Subscription_watchAllDisciplines>
  get copyWith => CopyWith_Subscription_watchAllDisciplines(this, (i) => i);
}

abstract class CopyWith_Subscription_watchAllDisciplines<TRes> {
  factory CopyWith_Subscription_watchAllDisciplines(
    Subscription_watchAllDisciplines instance,
    TRes Function(Subscription_watchAllDisciplines) then,
  ) = _CopyWithImpl_Subscription_watchAllDisciplines;

  factory CopyWith_Subscription_watchAllDisciplines.stub(TRes res) =
      _CopyWithStubImpl_Subscription_watchAllDisciplines;

  TRes call({List<Subscription_watchAllDisciplines_disciplines>? disciplines});
  TRes disciplines(
    Iterable<Subscription_watchAllDisciplines_disciplines> Function(
      Iterable<
        CopyWith_Subscription_watchAllDisciplines_disciplines<
          Subscription_watchAllDisciplines_disciplines
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl_Subscription_watchAllDisciplines<TRes>
    implements CopyWith_Subscription_watchAllDisciplines<TRes> {
  _CopyWithImpl_Subscription_watchAllDisciplines(this._instance, this._then);

  final Subscription_watchAllDisciplines _instance;

  final TRes Function(Subscription_watchAllDisciplines) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? disciplines = _undefined}) => _then(
    Subscription_watchAllDisciplines(
      disciplines: disciplines == _undefined || disciplines == null
          ? _instance.disciplines
          : (disciplines as List<Subscription_watchAllDisciplines_disciplines>),
    ),
  );

  TRes disciplines(
    Iterable<Subscription_watchAllDisciplines_disciplines> Function(
      Iterable<
        CopyWith_Subscription_watchAllDisciplines_disciplines<
          Subscription_watchAllDisciplines_disciplines
        >
      >,
    )
    _fn,
  ) => call(
    disciplines: _fn(
      _instance.disciplines.map(
        (e) =>
            CopyWith_Subscription_watchAllDisciplines_disciplines(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl_Subscription_watchAllDisciplines<TRes>
    implements CopyWith_Subscription_watchAllDisciplines<TRes> {
  _CopyWithStubImpl_Subscription_watchAllDisciplines(this._res);

  TRes _res;

  call({List<Subscription_watchAllDisciplines_disciplines>? disciplines}) =>
      _res;

  disciplines(_fn) => _res;
}

const documentNodeSubscriptionwatchAllDisciplines = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.subscription,
      name: NameNode(value: 'watchAllDisciplines'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'where')),
          type: ListTypeNode(
            type: NamedTypeNode(
              name: NameNode(value: 'DisciplinesBoolExp'),
              isNonNull: true,
            ),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: ObjectValueNode(fields: [])),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'orderBy')),
          type: ListTypeNode(
            type: NamedTypeNode(
              name: NameNode(value: 'DisciplinesOrderBy'),
              isNonNull: true,
            ),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(
            value: ObjectValueNode(
              fields: [
                ObjectFieldNode(
                  name: NameNode(value: 'name'),
                  value: EnumValueNode(name: NameNode(value: 'ASC')),
                ),
              ],
            ),
          ),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'limit')),
          type: NamedTypeNode(name: NameNode(value: 'Int'), isNonNull: false),
          defaultValue: DefaultValueNode(value: IntValueNode(value: '25')),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'disciplines'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'where'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: '_and'),
                      value: VariableNode(name: NameNode(value: 'where')),
                    ),
                  ],
                ),
              ),
              ArgumentNode(
                name: NameNode(value: 'orderBy'),
                value: VariableNode(name: NameNode(value: 'orderBy')),
              ),
              ArgumentNode(
                name: NameNode(value: 'limit'),
                value: VariableNode(name: NameNode(value: 'limit')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'id'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'name'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  ],
);

class Subscription_watchAllDisciplines_disciplines {
  Subscription_watchAllDisciplines_disciplines({
    required this.id,
    required this.name,
    this.$__typename = 'Disciplines',
  });

  factory Subscription_watchAllDisciplines_disciplines.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Subscription_watchAllDisciplines_disciplines(
      id: stringToUuid(l$id),
      name: (l$name as String),
      $__typename: (l$$__typename as String),
    );
  }

  final UuidValue id;

  final String name;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = uuidToString(l$id);
    final l$name = name;
    _resultData['name'] = l$name;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$name, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Subscription_watchAllDisciplines_disciplines ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension_Subscription_watchAllDisciplines_disciplines
    on Subscription_watchAllDisciplines_disciplines {
  CopyWith_Subscription_watchAllDisciplines_disciplines<
    Subscription_watchAllDisciplines_disciplines
  >
  get copyWith =>
      CopyWith_Subscription_watchAllDisciplines_disciplines(this, (i) => i);
}

abstract class CopyWith_Subscription_watchAllDisciplines_disciplines<TRes> {
  factory CopyWith_Subscription_watchAllDisciplines_disciplines(
    Subscription_watchAllDisciplines_disciplines instance,
    TRes Function(Subscription_watchAllDisciplines_disciplines) then,
  ) = _CopyWithImpl_Subscription_watchAllDisciplines_disciplines;

  factory CopyWith_Subscription_watchAllDisciplines_disciplines.stub(TRes res) =
      _CopyWithStubImpl_Subscription_watchAllDisciplines_disciplines;

  TRes call({UuidValue? id, String? name, String? $__typename});
}

class _CopyWithImpl_Subscription_watchAllDisciplines_disciplines<TRes>
    implements CopyWith_Subscription_watchAllDisciplines_disciplines<TRes> {
  _CopyWithImpl_Subscription_watchAllDisciplines_disciplines(
    this._instance,
    this._then,
  );

  final Subscription_watchAllDisciplines_disciplines _instance;

  final TRes Function(Subscription_watchAllDisciplines_disciplines) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Subscription_watchAllDisciplines_disciplines(
      id: id == _undefined || id == null ? _instance.id : (id as UuidValue),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl_Subscription_watchAllDisciplines_disciplines<TRes>
    implements CopyWith_Subscription_watchAllDisciplines_disciplines<TRes> {
  _CopyWithStubImpl_Subscription_watchAllDisciplines_disciplines(this._res);

  TRes _res;

  call({UuidValue? id, String? name, String? $__typename}) => _res;
}
