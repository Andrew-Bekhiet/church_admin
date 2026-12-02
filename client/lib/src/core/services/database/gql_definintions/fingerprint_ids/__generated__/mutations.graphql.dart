import '../../../../../graphql/__generated__/schema.graphql.dart';
import '../../gql/__generated__/fragments.graphql.dart';
import 'fragments.graphql.dart';

import 'package:gql/ast.dart';

class Variables_Mutation_addPersonFingerprintId {
  factory Variables_Mutation_addPersonFingerprintId({
    required Input_AddPersonFingerprintIdInput input,
  }) => Variables_Mutation_addPersonFingerprintId._({r'input': input});

  Variables_Mutation_addPersonFingerprintId._(this._$data);

  factory Variables_Mutation_addPersonFingerprintId.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input_AddPersonFingerprintIdInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables_Mutation_addPersonFingerprintId._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_AddPersonFingerprintIdInput get input =>
      (_$data['input'] as Input_AddPersonFingerprintIdInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith_Variables_Mutation_addPersonFingerprintId<
    Variables_Mutation_addPersonFingerprintId
  >
  get copyWith =>
      CopyWith_Variables_Mutation_addPersonFingerprintId(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables_Mutation_addPersonFingerprintId ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

abstract class CopyWith_Variables_Mutation_addPersonFingerprintId<TRes> {
  factory CopyWith_Variables_Mutation_addPersonFingerprintId(
    Variables_Mutation_addPersonFingerprintId instance,
    TRes Function(Variables_Mutation_addPersonFingerprintId) then,
  ) = _CopyWithImpl_Variables_Mutation_addPersonFingerprintId;

  factory CopyWith_Variables_Mutation_addPersonFingerprintId.stub(TRes res) =
      _CopyWithStubImpl_Variables_Mutation_addPersonFingerprintId;

  TRes call({Input_AddPersonFingerprintIdInput? input});
}

class _CopyWithImpl_Variables_Mutation_addPersonFingerprintId<TRes>
    implements CopyWith_Variables_Mutation_addPersonFingerprintId<TRes> {
  _CopyWithImpl_Variables_Mutation_addPersonFingerprintId(
    this._instance,
    this._then,
  );

  final Variables_Mutation_addPersonFingerprintId _instance;

  final TRes Function(Variables_Mutation_addPersonFingerprintId) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables_Mutation_addPersonFingerprintId._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input_AddPersonFingerprintIdInput),
    }),
  );
}

class _CopyWithStubImpl_Variables_Mutation_addPersonFingerprintId<TRes>
    implements CopyWith_Variables_Mutation_addPersonFingerprintId<TRes> {
  _CopyWithStubImpl_Variables_Mutation_addPersonFingerprintId(this._res);

  TRes _res;

  call({Input_AddPersonFingerprintIdInput? input}) => _res;
}

class Mutation_addPersonFingerprintId {
  Mutation_addPersonFingerprintId({
    this.addPersonFingerprintId,
    this.$__typename = 'RootMutationType',
  });

  factory Mutation_addPersonFingerprintId.fromJson(Map<String, dynamic> json) {
    final l$addPersonFingerprintId = json['addPersonFingerprintId'];
    final l$$__typename = json['__typename'];
    return Mutation_addPersonFingerprintId(
      addPersonFingerprintId: l$addPersonFingerprintId == null
          ? null
          : Mutation_addPersonFingerprintId_addPersonFingerprintId.fromJson(
              (l$addPersonFingerprintId as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation_addPersonFingerprintId_addPersonFingerprintId?
  addPersonFingerprintId;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$addPersonFingerprintId = addPersonFingerprintId;
    _resultData['addPersonFingerprintId'] = l$addPersonFingerprintId?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$addPersonFingerprintId = addPersonFingerprintId;
    final l$$__typename = $__typename;
    return Object.hashAll([l$addPersonFingerprintId, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation_addPersonFingerprintId ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$addPersonFingerprintId = addPersonFingerprintId;
    final lOther$addPersonFingerprintId = other.addPersonFingerprintId;
    if (l$addPersonFingerprintId != lOther$addPersonFingerprintId) {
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

extension UtilityExtension_Mutation_addPersonFingerprintId
    on Mutation_addPersonFingerprintId {
  CopyWith_Mutation_addPersonFingerprintId<Mutation_addPersonFingerprintId>
  get copyWith => CopyWith_Mutation_addPersonFingerprintId(this, (i) => i);
}

abstract class CopyWith_Mutation_addPersonFingerprintId<TRes> {
  factory CopyWith_Mutation_addPersonFingerprintId(
    Mutation_addPersonFingerprintId instance,
    TRes Function(Mutation_addPersonFingerprintId) then,
  ) = _CopyWithImpl_Mutation_addPersonFingerprintId;

  factory CopyWith_Mutation_addPersonFingerprintId.stub(TRes res) =
      _CopyWithStubImpl_Mutation_addPersonFingerprintId;

  TRes call({
    Mutation_addPersonFingerprintId_addPersonFingerprintId?
    addPersonFingerprintId,
    String? $__typename,
  });
  CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId<TRes>
  get addPersonFingerprintId;
}

class _CopyWithImpl_Mutation_addPersonFingerprintId<TRes>
    implements CopyWith_Mutation_addPersonFingerprintId<TRes> {
  _CopyWithImpl_Mutation_addPersonFingerprintId(this._instance, this._then);

  final Mutation_addPersonFingerprintId _instance;

  final TRes Function(Mutation_addPersonFingerprintId) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? addPersonFingerprintId = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation_addPersonFingerprintId(
      addPersonFingerprintId: addPersonFingerprintId == _undefined
          ? _instance.addPersonFingerprintId
          : (addPersonFingerprintId
                as Mutation_addPersonFingerprintId_addPersonFingerprintId?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId<TRes>
  get addPersonFingerprintId {
    final local$addPersonFingerprintId = _instance.addPersonFingerprintId;
    return local$addPersonFingerprintId == null
        ? CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId.stub(
            _then(_instance),
          )
        : CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId(
            local$addPersonFingerprintId,
            (e) => call(addPersonFingerprintId: e),
          );
  }
}

class _CopyWithStubImpl_Mutation_addPersonFingerprintId<TRes>
    implements CopyWith_Mutation_addPersonFingerprintId<TRes> {
  _CopyWithStubImpl_Mutation_addPersonFingerprintId(this._res);

  TRes _res;

  call({
    Mutation_addPersonFingerprintId_addPersonFingerprintId?
    addPersonFingerprintId,
    String? $__typename,
  }) => _res;

  CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId<TRes>
  get addPersonFingerprintId =>
      CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId.stub(
        _res,
      );
}

const documentNodeMutationaddPersonFingerprintId = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'addPersonFingerprintId'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'AddPersonFingerprintIdInput'),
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
            name: NameNode(value: 'addPersonFingerprintId'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'result'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'PersonFingerprintId'),
                        directives: [],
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
    fragmentDefinitionPersonFingerprintId,
    fragmentDefinitionUser,
  ],
);

class Mutation_addPersonFingerprintId_addPersonFingerprintId {
  Mutation_addPersonFingerprintId_addPersonFingerprintId({
    this.result,
    this.$__typename = 'AddPersonFingerprintIdResult',
  });

  factory Mutation_addPersonFingerprintId_addPersonFingerprintId.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$result = json['result'];
    final l$$__typename = json['__typename'];
    return Mutation_addPersonFingerprintId_addPersonFingerprintId(
      result: l$result == null
          ? null
          : Fragment_PersonFingerprintId.fromJson(
              (l$result as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment_PersonFingerprintId? result;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$result = result;
    _resultData['result'] = l$result?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$result = result;
    final l$$__typename = $__typename;
    return Object.hashAll([l$result, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation_addPersonFingerprintId_addPersonFingerprintId ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$result = result;
    final lOther$result = other.result;
    if (l$result != lOther$result) {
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

extension UtilityExtension_Mutation_addPersonFingerprintId_addPersonFingerprintId
    on Mutation_addPersonFingerprintId_addPersonFingerprintId {
  CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId<
    Mutation_addPersonFingerprintId_addPersonFingerprintId
  >
  get copyWith =>
      CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId(
        this,
        (i) => i,
      );
}

abstract class CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId<
  TRes
> {
  factory CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId(
    Mutation_addPersonFingerprintId_addPersonFingerprintId instance,
    TRes Function(Mutation_addPersonFingerprintId_addPersonFingerprintId) then,
  ) = _CopyWithImpl_Mutation_addPersonFingerprintId_addPersonFingerprintId;

  factory CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId.stub(
    TRes res,
  ) = _CopyWithStubImpl_Mutation_addPersonFingerprintId_addPersonFingerprintId;

  TRes call({Fragment_PersonFingerprintId? result, String? $__typename});
  CopyWith_Fragment_PersonFingerprintId<TRes> get result;
}

class _CopyWithImpl_Mutation_addPersonFingerprintId_addPersonFingerprintId<TRes>
    implements
        CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId<TRes> {
  _CopyWithImpl_Mutation_addPersonFingerprintId_addPersonFingerprintId(
    this._instance,
    this._then,
  );

  final Mutation_addPersonFingerprintId_addPersonFingerprintId _instance;

  final TRes Function(Mutation_addPersonFingerprintId_addPersonFingerprintId)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? result = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation_addPersonFingerprintId_addPersonFingerprintId(
          result: result == _undefined
              ? _instance.result
              : (result as Fragment_PersonFingerprintId?),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith_Fragment_PersonFingerprintId<TRes> get result {
    final local$result = _instance.result;
    return local$result == null
        ? CopyWith_Fragment_PersonFingerprintId.stub(_then(_instance))
        : CopyWith_Fragment_PersonFingerprintId(
            local$result,
            (e) => call(result: e),
          );
  }
}

class _CopyWithStubImpl_Mutation_addPersonFingerprintId_addPersonFingerprintId<
  TRes
>
    implements
        CopyWith_Mutation_addPersonFingerprintId_addPersonFingerprintId<TRes> {
  _CopyWithStubImpl_Mutation_addPersonFingerprintId_addPersonFingerprintId(
    this._res,
  );

  TRes _res;

  call({Fragment_PersonFingerprintId? result, String? $__typename}) => _res;

  CopyWith_Fragment_PersonFingerprintId<TRes> get result =>
      CopyWith_Fragment_PersonFingerprintId.stub(_res);
}

class Variables_Mutation_removePersonFingerprintId {
  factory Variables_Mutation_removePersonFingerprintId({required String id}) =>
      Variables_Mutation_removePersonFingerprintId._({r'id': id});

  Variables_Mutation_removePersonFingerprintId._(this._$data);

  factory Variables_Mutation_removePersonFingerprintId.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables_Mutation_removePersonFingerprintId._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  CopyWith_Variables_Mutation_removePersonFingerprintId<
    Variables_Mutation_removePersonFingerprintId
  >
  get copyWith =>
      CopyWith_Variables_Mutation_removePersonFingerprintId(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables_Mutation_removePersonFingerprintId ||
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

abstract class CopyWith_Variables_Mutation_removePersonFingerprintId<TRes> {
  factory CopyWith_Variables_Mutation_removePersonFingerprintId(
    Variables_Mutation_removePersonFingerprintId instance,
    TRes Function(Variables_Mutation_removePersonFingerprintId) then,
  ) = _CopyWithImpl_Variables_Mutation_removePersonFingerprintId;

  factory CopyWith_Variables_Mutation_removePersonFingerprintId.stub(TRes res) =
      _CopyWithStubImpl_Variables_Mutation_removePersonFingerprintId;

  TRes call({String? id});
}

class _CopyWithImpl_Variables_Mutation_removePersonFingerprintId<TRes>
    implements CopyWith_Variables_Mutation_removePersonFingerprintId<TRes> {
  _CopyWithImpl_Variables_Mutation_removePersonFingerprintId(
    this._instance,
    this._then,
  );

  final Variables_Mutation_removePersonFingerprintId _instance;

  final TRes Function(Variables_Mutation_removePersonFingerprintId) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined}) => _then(
    Variables_Mutation_removePersonFingerprintId._({
      ..._instance._$data,
      if (id != _undefined && id != null) 'id': (id as String),
    }),
  );
}

class _CopyWithStubImpl_Variables_Mutation_removePersonFingerprintId<TRes>
    implements CopyWith_Variables_Mutation_removePersonFingerprintId<TRes> {
  _CopyWithStubImpl_Variables_Mutation_removePersonFingerprintId(this._res);

  TRes _res;

  call({String? id}) => _res;
}

class Mutation_removePersonFingerprintId {
  Mutation_removePersonFingerprintId({
    this.removePersonFingerprintId,
    this.$__typename = 'RootMutationType',
  });

  factory Mutation_removePersonFingerprintId.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$removePersonFingerprintId = json['removePersonFingerprintId'];
    final l$$__typename = json['__typename'];
    return Mutation_removePersonFingerprintId(
      removePersonFingerprintId: l$removePersonFingerprintId == null
          ? null
          : Mutation_removePersonFingerprintId_removePersonFingerprintId.fromJson(
              (l$removePersonFingerprintId as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation_removePersonFingerprintId_removePersonFingerprintId?
  removePersonFingerprintId;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$removePersonFingerprintId = removePersonFingerprintId;
    _resultData['removePersonFingerprintId'] = l$removePersonFingerprintId
        ?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$removePersonFingerprintId = removePersonFingerprintId;
    final l$$__typename = $__typename;
    return Object.hashAll([l$removePersonFingerprintId, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation_removePersonFingerprintId ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$removePersonFingerprintId = removePersonFingerprintId;
    final lOther$removePersonFingerprintId = other.removePersonFingerprintId;
    if (l$removePersonFingerprintId != lOther$removePersonFingerprintId) {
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

extension UtilityExtension_Mutation_removePersonFingerprintId
    on Mutation_removePersonFingerprintId {
  CopyWith_Mutation_removePersonFingerprintId<
    Mutation_removePersonFingerprintId
  >
  get copyWith => CopyWith_Mutation_removePersonFingerprintId(this, (i) => i);
}

abstract class CopyWith_Mutation_removePersonFingerprintId<TRes> {
  factory CopyWith_Mutation_removePersonFingerprintId(
    Mutation_removePersonFingerprintId instance,
    TRes Function(Mutation_removePersonFingerprintId) then,
  ) = _CopyWithImpl_Mutation_removePersonFingerprintId;

  factory CopyWith_Mutation_removePersonFingerprintId.stub(TRes res) =
      _CopyWithStubImpl_Mutation_removePersonFingerprintId;

  TRes call({
    Mutation_removePersonFingerprintId_removePersonFingerprintId?
    removePersonFingerprintId,
    String? $__typename,
  });
  CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId<TRes>
  get removePersonFingerprintId;
}

class _CopyWithImpl_Mutation_removePersonFingerprintId<TRes>
    implements CopyWith_Mutation_removePersonFingerprintId<TRes> {
  _CopyWithImpl_Mutation_removePersonFingerprintId(this._instance, this._then);

  final Mutation_removePersonFingerprintId _instance;

  final TRes Function(Mutation_removePersonFingerprintId) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? removePersonFingerprintId = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation_removePersonFingerprintId(
      removePersonFingerprintId: removePersonFingerprintId == _undefined
          ? _instance.removePersonFingerprintId
          : (removePersonFingerprintId
                as Mutation_removePersonFingerprintId_removePersonFingerprintId?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId<TRes>
  get removePersonFingerprintId {
    final local$removePersonFingerprintId = _instance.removePersonFingerprintId;
    return local$removePersonFingerprintId == null
        ? CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId.stub(
            _then(_instance),
          )
        : CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId(
            local$removePersonFingerprintId,
            (e) => call(removePersonFingerprintId: e),
          );
  }
}

class _CopyWithStubImpl_Mutation_removePersonFingerprintId<TRes>
    implements CopyWith_Mutation_removePersonFingerprintId<TRes> {
  _CopyWithStubImpl_Mutation_removePersonFingerprintId(this._res);

  TRes _res;

  call({
    Mutation_removePersonFingerprintId_removePersonFingerprintId?
    removePersonFingerprintId,
    String? $__typename,
  }) => _res;

  CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId<TRes>
  get removePersonFingerprintId =>
      CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId.stub(
        _res,
      );
}

const documentNodeMutationremovePersonFingerprintId = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'removePersonFingerprintId'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'removePersonFingerprintId'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'id'),
                value: VariableNode(name: NameNode(value: 'id')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'result'),
                  alias: null,
                  arguments: [],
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
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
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
);

class Mutation_removePersonFingerprintId_removePersonFingerprintId {
  Mutation_removePersonFingerprintId_removePersonFingerprintId({
    this.result,
    this.$__typename = 'RemovePersonFingerprintIdResult',
  });

  factory Mutation_removePersonFingerprintId_removePersonFingerprintId.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$result = json['result'];
    final l$$__typename = json['__typename'];
    return Mutation_removePersonFingerprintId_removePersonFingerprintId(
      result: l$result == null
          ? null
          : Mutation_removePersonFingerprintId_removePersonFingerprintId_result.fromJson(
              (l$result as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation_removePersonFingerprintId_removePersonFingerprintId_result?
  result;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$result = result;
    _resultData['result'] = l$result?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$result = result;
    final l$$__typename = $__typename;
    return Object.hashAll([l$result, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other
            is! Mutation_removePersonFingerprintId_removePersonFingerprintId ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$result = result;
    final lOther$result = other.result;
    if (l$result != lOther$result) {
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

extension UtilityExtension_Mutation_removePersonFingerprintId_removePersonFingerprintId
    on Mutation_removePersonFingerprintId_removePersonFingerprintId {
  CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId<
    Mutation_removePersonFingerprintId_removePersonFingerprintId
  >
  get copyWith =>
      CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId(
        this,
        (i) => i,
      );
}

abstract class CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId<
  TRes
> {
  factory CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId(
    Mutation_removePersonFingerprintId_removePersonFingerprintId instance,
    TRes Function(Mutation_removePersonFingerprintId_removePersonFingerprintId)
    then,
  ) = _CopyWithImpl_Mutation_removePersonFingerprintId_removePersonFingerprintId;

  factory CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId.stub(
    TRes res,
  ) = _CopyWithStubImpl_Mutation_removePersonFingerprintId_removePersonFingerprintId;

  TRes call({
    Mutation_removePersonFingerprintId_removePersonFingerprintId_result? result,
    String? $__typename,
  });
  CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result<
    TRes
  >
  get result;
}

class _CopyWithImpl_Mutation_removePersonFingerprintId_removePersonFingerprintId<
  TRes
>
    implements
        CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId<
          TRes
        > {
  _CopyWithImpl_Mutation_removePersonFingerprintId_removePersonFingerprintId(
    this._instance,
    this._then,
  );

  final Mutation_removePersonFingerprintId_removePersonFingerprintId _instance;

  final TRes Function(
    Mutation_removePersonFingerprintId_removePersonFingerprintId,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? result = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation_removePersonFingerprintId_removePersonFingerprintId(
      result: result == _undefined
          ? _instance.result
          : (result
                as Mutation_removePersonFingerprintId_removePersonFingerprintId_result?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result<
    TRes
  >
  get result {
    final local$result = _instance.result;
    return local$result == null
        ? CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result.stub(
            _then(_instance),
          )
        : CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result(
            local$result,
            (e) => call(result: e),
          );
  }
}

class _CopyWithStubImpl_Mutation_removePersonFingerprintId_removePersonFingerprintId<
  TRes
>
    implements
        CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId<
          TRes
        > {
  _CopyWithStubImpl_Mutation_removePersonFingerprintId_removePersonFingerprintId(
    this._res,
  );

  TRes _res;

  call({
    Mutation_removePersonFingerprintId_removePersonFingerprintId_result? result,
    String? $__typename,
  }) => _res;

  CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result<
    TRes
  >
  get result =>
      CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result.stub(
        _res,
      );
}

class Mutation_removePersonFingerprintId_removePersonFingerprintId_result {
  Mutation_removePersonFingerprintId_removePersonFingerprintId_result({
    required this.id,
    this.$__typename = 'PersonFingerprintId',
  });

  factory Mutation_removePersonFingerprintId_removePersonFingerprintId_result.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation_removePersonFingerprintId_removePersonFingerprintId_result(
      id: (l$id as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other
            is! Mutation_removePersonFingerprintId_removePersonFingerprintId_result ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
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

extension UtilityExtension_Mutation_removePersonFingerprintId_removePersonFingerprintId_result
    on Mutation_removePersonFingerprintId_removePersonFingerprintId_result {
  CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result<
    Mutation_removePersonFingerprintId_removePersonFingerprintId_result
  >
  get copyWith =>
      CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result(
        this,
        (i) => i,
      );
}

abstract class CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result<
  TRes
> {
  factory CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result(
    Mutation_removePersonFingerprintId_removePersonFingerprintId_result
    instance,
    TRes Function(
      Mutation_removePersonFingerprintId_removePersonFingerprintId_result,
    )
    then,
  ) = _CopyWithImpl_Mutation_removePersonFingerprintId_removePersonFingerprintId_result;

  factory CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result.stub(
    TRes res,
  ) = _CopyWithStubImpl_Mutation_removePersonFingerprintId_removePersonFingerprintId_result;

  TRes call({String? id, String? $__typename});
}

class _CopyWithImpl_Mutation_removePersonFingerprintId_removePersonFingerprintId_result<
  TRes
>
    implements
        CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result<
          TRes
        > {
  _CopyWithImpl_Mutation_removePersonFingerprintId_removePersonFingerprintId_result(
    this._instance,
    this._then,
  );

  final Mutation_removePersonFingerprintId_removePersonFingerprintId_result
  _instance;

  final TRes Function(
    Mutation_removePersonFingerprintId_removePersonFingerprintId_result,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? id = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation_removePersonFingerprintId_removePersonFingerprintId_result(
          id: id == _undefined || id == null ? _instance.id : (id as String),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );
}

class _CopyWithStubImpl_Mutation_removePersonFingerprintId_removePersonFingerprintId_result<
  TRes
>
    implements
        CopyWith_Mutation_removePersonFingerprintId_removePersonFingerprintId_result<
          TRes
        > {
  _CopyWithStubImpl_Mutation_removePersonFingerprintId_removePersonFingerprintId_result(
    this._res,
  );

  TRes _res;

  call({String? id, String? $__typename}) => _res;
}
