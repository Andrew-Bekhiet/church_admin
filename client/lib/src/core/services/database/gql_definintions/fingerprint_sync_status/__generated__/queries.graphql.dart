import 'package:church_admin/src/core/graphql/scalars.dart';
import 'package:gql/ast.dart';

class Query_fingerprintSyncStatuses {
  Query_fingerprintSyncStatuses({
    this.fingerprintSyncStatuses,
    this.$__typename = 'RootQueryType',
  });

  factory Query_fingerprintSyncStatuses.fromJson(Map<String, dynamic> json) {
    final l$fingerprintSyncStatuses = json['fingerprintSyncStatuses'];
    final l$$__typename = json['__typename'];
    return Query_fingerprintSyncStatuses(
      fingerprintSyncStatuses: l$fingerprintSyncStatuses == null
          ? null
          : Query_fingerprintSyncStatuses_fingerprintSyncStatuses.fromJson(
              (l$fingerprintSyncStatuses as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query_fingerprintSyncStatuses_fingerprintSyncStatuses?
  fingerprintSyncStatuses;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$fingerprintSyncStatuses = fingerprintSyncStatuses;
    _resultData['fingerprintSyncStatuses'] = l$fingerprintSyncStatuses
        ?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$fingerprintSyncStatuses = fingerprintSyncStatuses;
    final l$$__typename = $__typename;
    return Object.hashAll([l$fingerprintSyncStatuses, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query_fingerprintSyncStatuses ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$fingerprintSyncStatuses = fingerprintSyncStatuses;
    final lOther$fingerprintSyncStatuses = other.fingerprintSyncStatuses;
    if (l$fingerprintSyncStatuses != lOther$fingerprintSyncStatuses) {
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

extension UtilityExtension_Query_fingerprintSyncStatuses
    on Query_fingerprintSyncStatuses {
  CopyWith_Query_fingerprintSyncStatuses<Query_fingerprintSyncStatuses>
  get copyWith => CopyWith_Query_fingerprintSyncStatuses(this, (i) => i);
}

abstract class CopyWith_Query_fingerprintSyncStatuses<TRes> {
  factory CopyWith_Query_fingerprintSyncStatuses(
    Query_fingerprintSyncStatuses instance,
    TRes Function(Query_fingerprintSyncStatuses) then,
  ) = _CopyWithImpl_Query_fingerprintSyncStatuses;

  factory CopyWith_Query_fingerprintSyncStatuses.stub(TRes res) =
      _CopyWithStubImpl_Query_fingerprintSyncStatuses;

  TRes call({
    Query_fingerprintSyncStatuses_fingerprintSyncStatuses?
    fingerprintSyncStatuses,
    String? $__typename,
  });
  CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses<TRes>
  get fingerprintSyncStatuses;
}

class _CopyWithImpl_Query_fingerprintSyncStatuses<TRes>
    implements CopyWith_Query_fingerprintSyncStatuses<TRes> {
  _CopyWithImpl_Query_fingerprintSyncStatuses(this._instance, this._then);

  final Query_fingerprintSyncStatuses _instance;

  final TRes Function(Query_fingerprintSyncStatuses) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? fingerprintSyncStatuses = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query_fingerprintSyncStatuses(
      fingerprintSyncStatuses: fingerprintSyncStatuses == _undefined
          ? _instance.fingerprintSyncStatuses
          : (fingerprintSyncStatuses
                as Query_fingerprintSyncStatuses_fingerprintSyncStatuses?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses<TRes>
  get fingerprintSyncStatuses {
    final local$fingerprintSyncStatuses = _instance.fingerprintSyncStatuses;
    return local$fingerprintSyncStatuses == null
        ? CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses.stub(
            _then(_instance),
          )
        : CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses(
            local$fingerprintSyncStatuses,
            (e) => call(fingerprintSyncStatuses: e),
          );
  }
}

class _CopyWithStubImpl_Query_fingerprintSyncStatuses<TRes>
    implements CopyWith_Query_fingerprintSyncStatuses<TRes> {
  _CopyWithStubImpl_Query_fingerprintSyncStatuses(this._res);

  TRes _res;

  call({
    Query_fingerprintSyncStatuses_fingerprintSyncStatuses?
    fingerprintSyncStatuses,
    String? $__typename,
  }) => _res;

  CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses<TRes>
  get fingerprintSyncStatuses =>
      CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses.stub(_res);
}

const documentNodeQueryfingerprintSyncStatuses = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'fingerprintSyncStatuses'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'fingerprintSyncStatuses'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'results'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'keyset'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'lastSyncedAt'),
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

class Query_fingerprintSyncStatuses_fingerprintSyncStatuses {
  Query_fingerprintSyncStatuses_fingerprintSyncStatuses({
    this.results,
    this.$__typename = 'KeysetPageOfFingerprintSyncStatus',
  });

  factory Query_fingerprintSyncStatuses_fingerprintSyncStatuses.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$results = json['results'];
    final l$$__typename = json['__typename'];
    return Query_fingerprintSyncStatuses_fingerprintSyncStatuses(
      results: (l$results as List<dynamic>?)
          ?.map(
            (e) =>
                Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results.fromJson(
                  (e as Map<String, dynamic>),
                ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results>?
  results;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$results = results;
    _resultData['results'] = l$results?.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$results = results;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$results == null ? null : Object.hashAll(l$results.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query_fingerprintSyncStatuses_fingerprintSyncStatuses ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$results = results;
    final lOther$results = other.results;
    if (l$results != null && lOther$results != null) {
      if (l$results.length != lOther$results.length) {
        return false;
      }
      for (int i = 0; i < l$results.length; i++) {
        final l$results$entry = l$results[i];
        final lOther$results$entry = lOther$results[i];
        if (l$results$entry != lOther$results$entry) {
          return false;
        }
      }
    } else if (l$results != lOther$results) {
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

extension UtilityExtension_Query_fingerprintSyncStatuses_fingerprintSyncStatuses
    on Query_fingerprintSyncStatuses_fingerprintSyncStatuses {
  CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses<
    Query_fingerprintSyncStatuses_fingerprintSyncStatuses
  >
  get copyWith =>
      CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses(
        this,
        (i) => i,
      );
}

abstract class CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses<
  TRes
> {
  factory CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses(
    Query_fingerprintSyncStatuses_fingerprintSyncStatuses instance,
    TRes Function(Query_fingerprintSyncStatuses_fingerprintSyncStatuses) then,
  ) = _CopyWithImpl_Query_fingerprintSyncStatuses_fingerprintSyncStatuses;

  factory CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses.stub(
    TRes res,
  ) = _CopyWithStubImpl_Query_fingerprintSyncStatuses_fingerprintSyncStatuses;

  TRes call({
    List<Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results>?
    results,
    String? $__typename,
  });
  TRes results(
    Iterable<Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results>?
    Function(
      Iterable<
        CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results<
          Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results
        >
      >?,
    )
    _fn,
  );
}

class _CopyWithImpl_Query_fingerprintSyncStatuses_fingerprintSyncStatuses<TRes>
    implements
        CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses<TRes> {
  _CopyWithImpl_Query_fingerprintSyncStatuses_fingerprintSyncStatuses(
    this._instance,
    this._then,
  );

  final Query_fingerprintSyncStatuses_fingerprintSyncStatuses _instance;

  final TRes Function(Query_fingerprintSyncStatuses_fingerprintSyncStatuses)
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? results = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query_fingerprintSyncStatuses_fingerprintSyncStatuses(
      results: results == _undefined
          ? _instance.results
          : (results
                as List<
                  Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results
                >?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes results(
    Iterable<Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results>?
    Function(
      Iterable<
        CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results<
          Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results
        >
      >?,
    )
    _fn,
  ) => call(
    results: _fn(
      _instance.results?.map(
        (e) =>
            CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results(
              e,
              (i) => i,
            ),
      ),
    )?.toList(),
  );
}

class _CopyWithStubImpl_Query_fingerprintSyncStatuses_fingerprintSyncStatuses<
  TRes
>
    implements
        CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses<TRes> {
  _CopyWithStubImpl_Query_fingerprintSyncStatuses_fingerprintSyncStatuses(
    this._res,
  );

  TRes _res;

  call({
    List<Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results>?
    results,
    String? $__typename,
  }) => _res;

  results(_fn) => _res;
}

class Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results {
  Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results({
    this.keyset,
    required this.lastSyncedAt,
    this.$__typename = 'FingerprintSyncStatus',
  });

  factory Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$keyset = json['keyset'];
    final l$lastSyncedAt = json['lastSyncedAt'];
    final l$$__typename = json['__typename'];
    return Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results(
      keyset: (l$keyset as String?),
      lastSyncedAt: tstzFromString(l$lastSyncedAt),
      $__typename: (l$$__typename as String),
    );
  }

  final String? keyset;

  final DateTime lastSyncedAt;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$keyset = keyset;
    _resultData['keyset'] = l$keyset;
    final l$lastSyncedAt = lastSyncedAt;
    _resultData['lastSyncedAt'] = tstzToString(l$lastSyncedAt);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$keyset = keyset;
    final l$lastSyncedAt = lastSyncedAt;
    final l$$__typename = $__typename;
    return Object.hashAll([l$keyset, l$lastSyncedAt, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other
            is! Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$keyset = keyset;
    final lOther$keyset = other.keyset;
    if (l$keyset != lOther$keyset) {
      return false;
    }
    final l$lastSyncedAt = lastSyncedAt;
    final lOther$lastSyncedAt = other.lastSyncedAt;
    if (l$lastSyncedAt != lOther$lastSyncedAt) {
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

extension UtilityExtension_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results
    on Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results {
  CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results<
    Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results
  >
  get copyWith =>
      CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results(
        this,
        (i) => i,
      );
}

abstract class CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results<
  TRes
> {
  factory CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results(
    Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results instance,
    TRes Function(Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results)
    then,
  ) = _CopyWithImpl_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results;

  factory CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results.stub(
    TRes res,
  ) = _CopyWithStubImpl_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results;

  TRes call({String? keyset, DateTime? lastSyncedAt, String? $__typename});
}

class _CopyWithImpl_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results<
  TRes
>
    implements
        CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results<
          TRes
        > {
  _CopyWithImpl_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results(
    this._instance,
    this._then,
  );

  final Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results _instance;

  final TRes Function(
    Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results,
  )
  _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? keyset = _undefined,
    Object? lastSyncedAt = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results(
      keyset: keyset == _undefined ? _instance.keyset : (keyset as String?),
      lastSyncedAt: lastSyncedAt == _undefined || lastSyncedAt == null
          ? _instance.lastSyncedAt
          : (lastSyncedAt as DateTime),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results<
  TRes
>
    implements
        CopyWith_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results<
          TRes
        > {
  _CopyWithStubImpl_Query_fingerprintSyncStatuses_fingerprintSyncStatuses_results(
    this._res,
  );

  TRes _res;

  call({String? keyset, DateTime? lastSyncedAt, String? $__typename}) => _res;
}
