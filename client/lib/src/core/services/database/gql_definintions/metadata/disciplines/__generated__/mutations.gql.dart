import '../../../../../../graphql/__generated__/schema.graphql.dart';
import 'fragments.gql.dart';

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
          : Fragment_Discipline.fromJson(
              (l$insertDisciplinesOne as Map<String, dynamic>),
            ),
    );
  }

  final Fragment_Discipline? insertDisciplinesOne;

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

  TRes call({Fragment_Discipline? insertDisciplinesOne});
  CopyWith_Fragment_Discipline<TRes> get insertDisciplinesOne;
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
          : (insertDisciplinesOne as Fragment_Discipline?),
    ),
  );

  CopyWith_Fragment_Discipline<TRes> get insertDisciplinesOne {
    final local$insertDisciplinesOne = _instance.insertDisciplinesOne;
    return local$insertDisciplinesOne == null
        ? CopyWith_Fragment_Discipline.stub(_then(_instance))
        : CopyWith_Fragment_Discipline(
            local$insertDisciplinesOne,
            (e) => call(insertDisciplinesOne: e),
          );
  }
}

class _CopyWithStubImpl_Mutation_createDiscipline<TRes>
    implements CopyWith_Mutation_createDiscipline<TRes> {
  _CopyWithStubImpl_Mutation_createDiscipline(this._res);

  TRes _res;

  call({Fragment_Discipline? insertDisciplinesOne}) => _res;

  CopyWith_Fragment_Discipline<TRes> get insertDisciplinesOne =>
      CopyWith_Fragment_Discipline.stub(_res);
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
                        name: NameNode(
                          value: 'disciplines_name_qualification_id_college_id_key',
                        ),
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
                FragmentSpreadNode(
                  name: NameNode(value: 'Discipline'),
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
        ],
      ),
    ),
    fragmentDefinitionDiscipline,
  ],
);
