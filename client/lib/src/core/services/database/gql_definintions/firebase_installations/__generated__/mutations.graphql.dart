import '../../../../../graphql/__generated__/schema.graphql.dart';

import 'package:gql/ast.dart';

class Variables_Mutation_registerFirebaseInstallation {
  factory Variables_Mutation_registerFirebaseInstallation({
    required Input_RegisterFirebaseInstallationInput input,
  }) => Variables_Mutation_registerFirebaseInstallation._({r'input': input});

  Variables_Mutation_registerFirebaseInstallation._(this._$data);

  factory Variables_Mutation_registerFirebaseInstallation.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input_RegisterFirebaseInstallationInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables_Mutation_registerFirebaseInstallation._(result$data);
  }

  Map<String, dynamic> _$data;

  Input_RegisterFirebaseInstallationInput get input =>
      (_$data['input'] as Input_RegisterFirebaseInstallationInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  CopyWith_Variables_Mutation_registerFirebaseInstallation<
    Variables_Mutation_registerFirebaseInstallation
  >
  get copyWith =>
      CopyWith_Variables_Mutation_registerFirebaseInstallation(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables_Mutation_registerFirebaseInstallation ||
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

abstract class CopyWith_Variables_Mutation_registerFirebaseInstallation<TRes> {
  factory CopyWith_Variables_Mutation_registerFirebaseInstallation(
    Variables_Mutation_registerFirebaseInstallation instance,
    TRes Function(Variables_Mutation_registerFirebaseInstallation) then,
  ) = _CopyWithImpl_Variables_Mutation_registerFirebaseInstallation;

  factory CopyWith_Variables_Mutation_registerFirebaseInstallation.stub(
    TRes res,
  ) = _CopyWithStubImpl_Variables_Mutation_registerFirebaseInstallation;

  TRes call({Input_RegisterFirebaseInstallationInput? input});
}

class _CopyWithImpl_Variables_Mutation_registerFirebaseInstallation<TRes>
    implements CopyWith_Variables_Mutation_registerFirebaseInstallation<TRes> {
  _CopyWithImpl_Variables_Mutation_registerFirebaseInstallation(
    this._instance,
    this._then,
  );

  final Variables_Mutation_registerFirebaseInstallation _instance;

  final TRes Function(Variables_Mutation_registerFirebaseInstallation) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? input = _undefined}) => _then(
    Variables_Mutation_registerFirebaseInstallation._({
      ..._instance._$data,
      if (input != _undefined && input != null)
        'input': (input as Input_RegisterFirebaseInstallationInput),
    }),
  );
}

class _CopyWithStubImpl_Variables_Mutation_registerFirebaseInstallation<TRes>
    implements CopyWith_Variables_Mutation_registerFirebaseInstallation<TRes> {
  _CopyWithStubImpl_Variables_Mutation_registerFirebaseInstallation(this._res);

  TRes _res;

  call({Input_RegisterFirebaseInstallationInput? input}) => _res;
}

class Mutation_registerFirebaseInstallation {
  Mutation_registerFirebaseInstallation({
    required this.registerFirebaseInstallation,
    this.$__typename = 'RootMutationType',
  });

  factory Mutation_registerFirebaseInstallation.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$registerFirebaseInstallation = json['registerFirebaseInstallation'];
    final l$$__typename = json['__typename'];
    return Mutation_registerFirebaseInstallation(
      registerFirebaseInstallation: (l$registerFirebaseInstallation as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool registerFirebaseInstallation;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$registerFirebaseInstallation = registerFirebaseInstallation;
    _resultData['registerFirebaseInstallation'] =
        l$registerFirebaseInstallation;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$registerFirebaseInstallation = registerFirebaseInstallation;
    final l$$__typename = $__typename;
    return Object.hashAll([l$registerFirebaseInstallation, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation_registerFirebaseInstallation ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$registerFirebaseInstallation = registerFirebaseInstallation;
    final lOther$registerFirebaseInstallation =
        other.registerFirebaseInstallation;
    if (l$registerFirebaseInstallation != lOther$registerFirebaseInstallation) {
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

extension UtilityExtension_Mutation_registerFirebaseInstallation
    on Mutation_registerFirebaseInstallation {
  CopyWith_Mutation_registerFirebaseInstallation<
    Mutation_registerFirebaseInstallation
  >
  get copyWith =>
      CopyWith_Mutation_registerFirebaseInstallation(this, (i) => i);
}

abstract class CopyWith_Mutation_registerFirebaseInstallation<TRes> {
  factory CopyWith_Mutation_registerFirebaseInstallation(
    Mutation_registerFirebaseInstallation instance,
    TRes Function(Mutation_registerFirebaseInstallation) then,
  ) = _CopyWithImpl_Mutation_registerFirebaseInstallation;

  factory CopyWith_Mutation_registerFirebaseInstallation.stub(TRes res) =
      _CopyWithStubImpl_Mutation_registerFirebaseInstallation;

  TRes call({bool? registerFirebaseInstallation, String? $__typename});
}

class _CopyWithImpl_Mutation_registerFirebaseInstallation<TRes>
    implements CopyWith_Mutation_registerFirebaseInstallation<TRes> {
  _CopyWithImpl_Mutation_registerFirebaseInstallation(
    this._instance,
    this._then,
  );

  final Mutation_registerFirebaseInstallation _instance;

  final TRes Function(Mutation_registerFirebaseInstallation) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? registerFirebaseInstallation = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation_registerFirebaseInstallation(
      registerFirebaseInstallation:
          registerFirebaseInstallation == _undefined ||
              registerFirebaseInstallation == null
          ? _instance.registerFirebaseInstallation
          : (registerFirebaseInstallation as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl_Mutation_registerFirebaseInstallation<TRes>
    implements CopyWith_Mutation_registerFirebaseInstallation<TRes> {
  _CopyWithStubImpl_Mutation_registerFirebaseInstallation(this._res);

  TRes _res;

  call({bool? registerFirebaseInstallation, String? $__typename}) => _res;
}

const documentNodeMutationregisterFirebaseInstallation = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'registerFirebaseInstallation'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'RegisterFirebaseInstallationInput'),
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
            name: NameNode(value: 'registerFirebaseInstallation'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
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
);
