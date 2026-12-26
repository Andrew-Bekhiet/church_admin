import '../../../../../../graphql/__generated__/schema.graphql.dart';

import 'package:church_admin/src/core/graphql/scalars.dart';
import 'package:gql/ast.dart';

class Variables_Mutation_createDiscipline {
  factory Variables_Mutation_createDiscipline({
    required Input_DisciplinesInsertInput object,
  }) => Variables_Mutation_createDiscipline._({r'object': object});

  Variables_Mutation_createDiscipline._(this._$data);

  factory Variables_Mutation_createDiscipline.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$object = data['object'];
    result$data['object'] = Input_DisciplinesInsertInput.fromJson(
      (l$object as Map<String, dynamic>),
    );
    return Variables_Mutation_createDiscipline._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_DisciplinesInsertInput get object =>
      (_$data['object'] as Input_DisciplinesInsertInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$object = object;
    result$data['object'] = l$object.toJson();
    return result$data;
  }

  CopyWith_Variables_Mutation_createDiscipline<
    Variables_Mutation_createDiscipline
  >
  get copyWith => CopyWith_Variables_Mutation_createDiscipline(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables_Mutation_createDiscipline ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$object = object;
    final lOther$object = other.object;
    if (l$object != lOther$object) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$object = object;
    return Object.hashAll([l$object]);
  }
}

abstract class CopyWith_Variables_Mutation_createDiscipline<TRes> {
  factory CopyWith_Variables_Mutation_createDiscipline(
    Variables_Mutation_createDiscipline instance,
    TRes Function(Variables_Mutation_createDiscipline) then,
  ) = _CopyWithImpl_Variables_Mutation_createDiscipline;

  factory CopyWith_Variables_Mutation_createDiscipline.stub(TRes res) =
      _CopyWithStubImpl_Variables_Mutation_createDiscipline;

  TRes call({Input_DisciplinesInsertInput? object});
}

class _CopyWithImpl_Variables_Mutation_createDiscipline<TRes>
    implements CopyWith_Variables_Mutation_createDiscipline<TRes> {
  _CopyWithImpl_Variables_Mutation_createDiscipline(this._instance, this._then);

  final Variables_Mutation_createDiscipline _instance;

  final TRes Function(Variables_Mutation_createDiscipline) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? object = _undefined}) => _then(
    Variables_Mutation_createDiscipline._({
      ..._instance._$data,
      if (object != _undefined && object != null)
        'object': (object as Input_DisciplinesInsertInput),
    }),
  );
}

class _CopyWithStubImpl_Variables_Mutation_createDiscipline<TRes>
    implements CopyWith_Variables_Mutation_createDiscipline<TRes> {
  _CopyWithStubImpl_Variables_Mutation_createDiscipline(this._res);

  TRes _res;

  call({Input_DisciplinesInsertInput? object}) => _res;
}

class Mutation_createDiscipline {
  Mutation_createDiscipline({this.insertDisciplinesOne});

  factory Mutation_createDiscipline.fromJson(Map<String, dynamic> json) {
    final l$insertDisciplinesOne = json['insertDisciplinesOne'];
    return Mutation_createDiscipline(
      insertDisciplinesOne: l$insertDisciplinesOne == null
          ? null
          : Mutation_createDiscipline_insertDisciplinesOne.fromJson(
              (l$insertDisciplinesOne as Map<String, dynamic>),
            ),
    );
  }

  final Mutation_createDiscipline_insertDisciplinesOne? insertDisciplinesOne;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$insertDisciplinesOne = insertDisciplinesOne;
    _resultData['insertDisciplinesOne'] = l$insertDisciplinesOne?.toJson();
    return _resultData;
  }

  @override
  int get hashCode {
    final l$insertDisciplinesOne = insertDisciplinesOne;
    return Object.hashAll([l$insertDisciplinesOne]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation_createDiscipline ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$insertDisciplinesOne = insertDisciplinesOne;
    final lOther$insertDisciplinesOne = other.insertDisciplinesOne;
    if (l$insertDisciplinesOne != lOther$insertDisciplinesOne) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension_Mutation_createDiscipline
    on Mutation_createDiscipline {
  CopyWith_Mutation_createDiscipline<Mutation_createDiscipline> get copyWith =>
      CopyWith_Mutation_createDiscipline(this, (i) => i);
}

abstract class CopyWith_Mutation_createDiscipline<TRes> {
  factory CopyWith_Mutation_createDiscipline(
    Mutation_createDiscipline instance,
    TRes Function(Mutation_createDiscipline) then,
  ) = _CopyWithImpl_Mutation_createDiscipline;

  factory CopyWith_Mutation_createDiscipline.stub(TRes res) =
      _CopyWithStubImpl_Mutation_createDiscipline;

  TRes call({
    Mutation_createDiscipline_insertDisciplinesOne? insertDisciplinesOne,
  });
  CopyWith_Mutation_createDiscipline_insertDisciplinesOne<TRes>
  get insertDisciplinesOne;
}

class _CopyWithImpl_Mutation_createDiscipline<TRes>
    implements CopyWith_Mutation_createDiscipline<TRes> {
  _CopyWithImpl_Mutation_createDiscipline(this._instance, this._then);

  final Mutation_createDiscipline _instance;

  final TRes Function(Mutation_createDiscipline) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? insertDisciplinesOne = _undefined}) => _then(
    Mutation_createDiscipline(
      insertDisciplinesOne: insertDisciplinesOne == _undefined
          ? _instance.insertDisciplinesOne
          : (insertDisciplinesOne
                as Mutation_createDiscipline_insertDisciplinesOne?),
    ),
  );

  CopyWith_Mutation_createDiscipline_insertDisciplinesOne<TRes>
  get insertDisciplinesOne {
    final local$insertDisciplinesOne = _instance.insertDisciplinesOne;
    return local$insertDisciplinesOne == null
        ? CopyWith_Mutation_createDiscipline_insertDisciplinesOne.stub(
            _then(_instance),
          )
        : CopyWith_Mutation_createDiscipline_insertDisciplinesOne(
            local$insertDisciplinesOne,
            (e) => call(insertDisciplinesOne: e),
          );
  }
}

class _CopyWithStubImpl_Mutation_createDiscipline<TRes>
    implements CopyWith_Mutation_createDiscipline<TRes> {
  _CopyWithStubImpl_Mutation_createDiscipline(this._res);

  TRes _res;

  call({
    Mutation_createDiscipline_insertDisciplinesOne? insertDisciplinesOne,
  }) => _res;

  CopyWith_Mutation_createDiscipline_insertDisciplinesOne<TRes>
  get insertDisciplinesOne =>
      CopyWith_Mutation_createDiscipline_insertDisciplinesOne.stub(_res);
}

const documentNodeMutationcreateDiscipline = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'createDiscipline'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'object')),
          type: NamedTypeNode(
            name: NameNode(value: 'DisciplinesInsertInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'insertDisciplinesOne'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'object'),
                value: VariableNode(name: NameNode(value: 'object')),
              ),
              ArgumentNode(
                name: NameNode(value: 'onConflict'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'constraint'),
                      value: EnumValueNode(
                        name: NameNode(value: 'disciplines_name_key'),
                      ),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'updateColumns'),
                      value: EnumValueNode(name: NameNode(value: 'name')),
                    ),
                  ],
                ),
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

class Mutation_createDiscipline_insertDisciplinesOne {
  Mutation_createDiscipline_insertDisciplinesOne({
    required this.id,
    required this.name,
    this.$__typename = 'Disciplines',
  });

  factory Mutation_createDiscipline_insertDisciplinesOne.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Mutation_createDiscipline_insertDisciplinesOne(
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
    if (other is! Mutation_createDiscipline_insertDisciplinesOne ||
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

extension UtilityExtension_Mutation_createDiscipline_insertDisciplinesOne
    on Mutation_createDiscipline_insertDisciplinesOne {
  CopyWith_Mutation_createDiscipline_insertDisciplinesOne<
    Mutation_createDiscipline_insertDisciplinesOne
  >
  get copyWith =>
      CopyWith_Mutation_createDiscipline_insertDisciplinesOne(this, (i) => i);
}

abstract class CopyWith_Mutation_createDiscipline_insertDisciplinesOne<TRes> {
  factory CopyWith_Mutation_createDiscipline_insertDisciplinesOne(
    Mutation_createDiscipline_insertDisciplinesOne instance,
    TRes Function(Mutation_createDiscipline_insertDisciplinesOne) then,
  ) = _CopyWithImpl_Mutation_createDiscipline_insertDisciplinesOne;

  factory CopyWith_Mutation_createDiscipline_insertDisciplinesOne.stub(
    TRes res,
  ) = _CopyWithStubImpl_Mutation_createDiscipline_insertDisciplinesOne;

  TRes call({UuidValue? id, String? name, String? $__typename});
}

class _CopyWithImpl_Mutation_createDiscipline_insertDisciplinesOne<TRes>
    implements CopyWith_Mutation_createDiscipline_insertDisciplinesOne<TRes> {
  _CopyWithImpl_Mutation_createDiscipline_insertDisciplinesOne(
    this._instance,
    this._then,
  );

  final Mutation_createDiscipline_insertDisciplinesOne _instance;

  final TRes Function(Mutation_createDiscipline_insertDisciplinesOne) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation_createDiscipline_insertDisciplinesOne(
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

class _CopyWithStubImpl_Mutation_createDiscipline_insertDisciplinesOne<TRes>
    implements CopyWith_Mutation_createDiscipline_insertDisciplinesOne<TRes> {
  _CopyWithStubImpl_Mutation_createDiscipline_insertDisciplinesOne(this._res);

  TRes _res;

  call({UuidValue? id, String? name, String? $__typename}) => _res;
}
