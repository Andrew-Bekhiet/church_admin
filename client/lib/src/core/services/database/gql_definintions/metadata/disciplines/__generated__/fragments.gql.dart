import 'package:church_admin/src/core/graphql/scalars/uuid.dart';
import 'package:gql/ast.dart';

class Fragment_Discipline {
  Fragment_Discipline({
    required this.id,
    required this.name,
    this.qualification,
    this.college,
    this.$__typename = 'Disciplines',
  });

  factory Fragment_Discipline.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$qualification = json['qualification'];
    final l$college = json['college'];
    final l$$__typename = json['__typename'];
    return Fragment_Discipline(
      id: stringToUuid(l$id),
      name: (l$name as String),
      qualification: l$qualification == null
          ? null
          : Fragment_Discipline_qualification.fromJson(
              (l$qualification as Map<String, dynamic>),
            ),
      college: l$college == null
          ? null
          : Fragment_Discipline_college.fromJson(
              (l$college as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final UuidValue id;

  final String name;

  final Fragment_Discipline_qualification? qualification;

  final Fragment_Discipline_college? college;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = uuidToString(l$id);
    final l$name = name;
    _resultData['name'] = l$name;
    final l$qualification = qualification;
    _resultData['qualification'] = l$qualification?.toJson();
    final l$college = college;
    _resultData['college'] = l$college?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$qualification = qualification;
    final l$college = college;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$qualification,
      l$college,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment_Discipline || runtimeType != other.runtimeType) {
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
    final l$qualification = qualification;
    final lOther$qualification = other.qualification;
    if (l$qualification != lOther$qualification) {
      return false;
    }
    final l$college = college;
    final lOther$college = other.college;
    if (l$college != lOther$college) {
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

extension UtilityExtension_Fragment_Discipline on Fragment_Discipline {
  CopyWith_Fragment_Discipline<Fragment_Discipline> get copyWith =>
      CopyWith_Fragment_Discipline(this, (i) => i);
}

abstract class CopyWith_Fragment_Discipline<TRes> {
  factory CopyWith_Fragment_Discipline(
    Fragment_Discipline instance,
    TRes Function(Fragment_Discipline) then,
  ) = _CopyWithImpl_Fragment_Discipline;

  factory CopyWith_Fragment_Discipline.stub(TRes res) =
      _CopyWithStubImpl_Fragment_Discipline;

  TRes call({
    UuidValue? id,
    String? name,
    Fragment_Discipline_qualification? qualification,
    Fragment_Discipline_college? college,
    String? $__typename,
  });
  CopyWith_Fragment_Discipline_qualification<TRes> get qualification;
  CopyWith_Fragment_Discipline_college<TRes> get college;
}

class _CopyWithImpl_Fragment_Discipline<TRes>
    implements CopyWith_Fragment_Discipline<TRes> {
  _CopyWithImpl_Fragment_Discipline(this._instance, this._then);

  final Fragment_Discipline _instance;

  final TRes Function(Fragment_Discipline) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? qualification = _undefined,
    Object? college = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment_Discipline(
      id: id == _undefined || id == null ? _instance.id : (id as UuidValue),
      name: name == _undefined || name == null
          ? _instance.name
          : (name as String),
      qualification: qualification == _undefined
          ? _instance.qualification
          : (qualification as Fragment_Discipline_qualification?),
      college: college == _undefined
          ? _instance.college
          : (college as Fragment_Discipline_college?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith_Fragment_Discipline_qualification<TRes> get qualification {
    final local$qualification = _instance.qualification;
    return local$qualification == null
        ? CopyWith_Fragment_Discipline_qualification.stub(_then(_instance))
        : CopyWith_Fragment_Discipline_qualification(
            local$qualification,
            (e) => call(qualification: e),
          );
  }

  CopyWith_Fragment_Discipline_college<TRes> get college {
    final local$college = _instance.college;
    return local$college == null
        ? CopyWith_Fragment_Discipline_college.stub(_then(_instance))
        : CopyWith_Fragment_Discipline_college(
            local$college,
            (e) => call(college: e),
          );
  }
}

class _CopyWithStubImpl_Fragment_Discipline<TRes>
    implements CopyWith_Fragment_Discipline<TRes> {
  _CopyWithStubImpl_Fragment_Discipline(this._res);

  TRes _res;

  call({
    UuidValue? id,
    String? name,
    Fragment_Discipline_qualification? qualification,
    Fragment_Discipline_college? college,
    String? $__typename,
  }) => _res;

  CopyWith_Fragment_Discipline_qualification<TRes> get qualification =>
      CopyWith_Fragment_Discipline_qualification.stub(_res);

  CopyWith_Fragment_Discipline_college<TRes> get college =>
      CopyWith_Fragment_Discipline_college.stub(_res);
}

const fragmentDefinitionDiscipline = FragmentDefinitionNode(
  name: NameNode(value: 'Discipline'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Disciplines'), isNonNull: false),
  ),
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
        name: NameNode(value: 'qualification'),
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
      FieldNode(
        name: NameNode(value: 'college'),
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
      FieldNode(
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentDiscipline = DocumentNode(
  definitions: [fragmentDefinitionDiscipline],
);

class Fragment_Discipline_qualification {
  Fragment_Discipline_qualification({
    required this.id,
    required this.name,
    this.$__typename = 'Qualifications',
  });

  factory Fragment_Discipline_qualification.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment_Discipline_qualification(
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
    if (other is! Fragment_Discipline_qualification ||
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

extension UtilityExtension_Fragment_Discipline_qualification
    on Fragment_Discipline_qualification {
  CopyWith_Fragment_Discipline_qualification<Fragment_Discipline_qualification>
  get copyWith => CopyWith_Fragment_Discipline_qualification(this, (i) => i);
}

abstract class CopyWith_Fragment_Discipline_qualification<TRes> {
  factory CopyWith_Fragment_Discipline_qualification(
    Fragment_Discipline_qualification instance,
    TRes Function(Fragment_Discipline_qualification) then,
  ) = _CopyWithImpl_Fragment_Discipline_qualification;

  factory CopyWith_Fragment_Discipline_qualification.stub(TRes res) =
      _CopyWithStubImpl_Fragment_Discipline_qualification;

  TRes call({UuidValue? id, String? name, String? $__typename});
}

class _CopyWithImpl_Fragment_Discipline_qualification<TRes>
    implements CopyWith_Fragment_Discipline_qualification<TRes> {
  _CopyWithImpl_Fragment_Discipline_qualification(this._instance, this._then);

  final Fragment_Discipline_qualification _instance;

  final TRes Function(Fragment_Discipline_qualification) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment_Discipline_qualification(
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

class _CopyWithStubImpl_Fragment_Discipline_qualification<TRes>
    implements CopyWith_Fragment_Discipline_qualification<TRes> {
  _CopyWithStubImpl_Fragment_Discipline_qualification(this._res);

  TRes _res;

  call({UuidValue? id, String? name, String? $__typename}) => _res;
}

class Fragment_Discipline_college {
  Fragment_Discipline_college({
    required this.id,
    required this.name,
    this.$__typename = 'Colleges',
  });

  factory Fragment_Discipline_college.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$$__typename = json['__typename'];
    return Fragment_Discipline_college(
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
    if (other is! Fragment_Discipline_college ||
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

extension UtilityExtension_Fragment_Discipline_college
    on Fragment_Discipline_college {
  CopyWith_Fragment_Discipline_college<Fragment_Discipline_college>
  get copyWith => CopyWith_Fragment_Discipline_college(this, (i) => i);
}

abstract class CopyWith_Fragment_Discipline_college<TRes> {
  factory CopyWith_Fragment_Discipline_college(
    Fragment_Discipline_college instance,
    TRes Function(Fragment_Discipline_college) then,
  ) = _CopyWithImpl_Fragment_Discipline_college;

  factory CopyWith_Fragment_Discipline_college.stub(TRes res) =
      _CopyWithStubImpl_Fragment_Discipline_college;

  TRes call({UuidValue? id, String? name, String? $__typename});
}

class _CopyWithImpl_Fragment_Discipline_college<TRes>
    implements CopyWith_Fragment_Discipline_college<TRes> {
  _CopyWithImpl_Fragment_Discipline_college(this._instance, this._then);

  final Fragment_Discipline_college _instance;

  final TRes Function(Fragment_Discipline_college) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? name = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Fragment_Discipline_college(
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

class _CopyWithStubImpl_Fragment_Discipline_college<TRes>
    implements CopyWith_Fragment_Discipline_college<TRes> {
  _CopyWithStubImpl_Fragment_Discipline_college(this._res);

  TRes _res;

  call({UuidValue? id, String? name, String? $__typename}) => _res;
}
