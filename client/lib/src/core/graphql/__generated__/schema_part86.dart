// Part 86 of the schema
part of "schema.graphql.dart";

abstract class CopyWith_Input_InvitationFilterId<TRes> {
  factory CopyWith_Input_InvitationFilterId(
    Input_InvitationFilterId instance,
    TRes Function(Input_InvitationFilterId) then,
  ) = _CopyWithImpl_Input_InvitationFilterId;

  factory CopyWith_Input_InvitationFilterId.stub(TRes res) =
      _CopyWithStubImpl_Input_InvitationFilterId;

  TRes call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
  });
}

class _CopyWithImpl_Input_InvitationFilterId<TRes>
    implements CopyWith_Input_InvitationFilterId<TRes> {
  _CopyWithImpl_Input_InvitationFilterId(this._instance, this._then);

  final Input_InvitationFilterId _instance;

  final TRes Function(Input_InvitationFilterId) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? isNil = _undefined,
    Object? eq = _undefined,
    Object? notEq = _undefined,
    Object? $in = _undefined,
    Object? lessThan = _undefined,
    Object? greaterThan = _undefined,
    Object? lessThanOrEqual = _undefined,
    Object? greaterThanOrEqual = _undefined,
    Object? isDistinctFrom = _undefined,
    Object? isNotDistinctFrom = _undefined,
  }) => _then(
    Input_InvitationFilterId._({
      ..._instance._$data,
      if (isNil != _undefined) 'isNil': (isNil as bool?),
      if (eq != _undefined) 'eq': (eq as String?),
      if (notEq != _undefined) 'notEq': (notEq as String?),
      if ($in != _undefined) 'in': ($in as List<String>?),
      if (lessThan != _undefined) 'lessThan': (lessThan as String?),
      if (greaterThan != _undefined) 'greaterThan': (greaterThan as String?),
      if (lessThanOrEqual != _undefined)
        'lessThanOrEqual': (lessThanOrEqual as String?),
      if (greaterThanOrEqual != _undefined)
        'greaterThanOrEqual': (greaterThanOrEqual as String?),
      if (isDistinctFrom != _undefined)
        'isDistinctFrom': (isDistinctFrom as String?),
      if (isNotDistinctFrom != _undefined)
        'isNotDistinctFrom': (isNotDistinctFrom as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_InvitationFilterId<TRes>
    implements CopyWith_Input_InvitationFilterId<TRes> {
  _CopyWithStubImpl_Input_InvitationFilterId(this._res);

  TRes _res;

  call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
  }) => _res;
}

class Input_InvitationFilterInput {
  factory Input_InvitationFilterInput({
    List<Input_InvitationFilterInput>? and,
    List<Input_InvitationFilterInput>? or,
    List<Input_InvitationFilterInput>? not,
    Input_InvitationFilterId? id,
    Input_InvitationFilterUserUid? userUid,
    Input_InvitationFilterCreatedBy? createdBy,
    Input_InvitationFilterCreatedAt? createdAt,
    Input_InvitationFilterExpiresAt? expiresAt,
    Input_InvitationFilterClaimedAt? claimedAt,
    Input_InvitationFilterCode? code,
    Input_UserFilterInput? creator,
    Input_UserFilterInput? user,
  }) => Input_InvitationFilterInput._({
    if (and != null) r'and': and,
    if (or != null) r'or': or,
    if (not != null) r'not': not,
    if (id != null) r'id': id,
    if (userUid != null) r'userUid': userUid,
    if (createdBy != null) r'createdBy': createdBy,
    if (createdAt != null) r'createdAt': createdAt,
    if (expiresAt != null) r'expiresAt': expiresAt,
    if (claimedAt != null) r'claimedAt': claimedAt,
    if (code != null) r'code': code,
    if (creator != null) r'creator': creator,
    if (user != null) r'user': user,
  });

  Input_InvitationFilterInput._(this._$data);

  factory Input_InvitationFilterInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('and')) {
      final l$and = data['and'];
      result$data['and'] = (l$and as List<dynamic>?)
          ?.map(
            (e) => Input_InvitationFilterInput.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('or')) {
      final l$or = data['or'];
      result$data['or'] = (l$or as List<dynamic>?)
          ?.map(
            (e) => Input_InvitationFilterInput.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('not')) {
      final l$not = data['not'];
      result$data['not'] = (l$not as List<dynamic>?)
          ?.map(
            (e) => Input_InvitationFilterInput.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('id')) {
      final l$id = data['id'];
      result$data['id'] = l$id == null
          ? null
          : Input_InvitationFilterId.fromJson((l$id as Map<String, dynamic>));
    }
    if (data.containsKey('userUid')) {
      final l$userUid = data['userUid'];
      result$data['userUid'] = l$userUid == null
          ? null
          : Input_InvitationFilterUserUid.fromJson(
              (l$userUid as Map<String, dynamic>),
            );
    }
    if (data.containsKey('createdBy')) {
      final l$createdBy = data['createdBy'];
      result$data['createdBy'] = l$createdBy == null
          ? null
          : Input_InvitationFilterCreatedBy.fromJson(
              (l$createdBy as Map<String, dynamic>),
            );
    }
    if (data.containsKey('createdAt')) {
      final l$createdAt = data['createdAt'];
      result$data['createdAt'] = l$createdAt == null
          ? null
          : Input_InvitationFilterCreatedAt.fromJson(
              (l$createdAt as Map<String, dynamic>),
            );
    }
    if (data.containsKey('expiresAt')) {
      final l$expiresAt = data['expiresAt'];
      result$data['expiresAt'] = l$expiresAt == null
          ? null
          : Input_InvitationFilterExpiresAt.fromJson(
              (l$expiresAt as Map<String, dynamic>),
            );
    }
    if (data.containsKey('claimedAt')) {
      final l$claimedAt = data['claimedAt'];
      result$data['claimedAt'] = l$claimedAt == null
          ? null
          : Input_InvitationFilterClaimedAt.fromJson(
              (l$claimedAt as Map<String, dynamic>),
            );
    }
    if (data.containsKey('code')) {
      final l$code = data['code'];
      result$data['code'] = l$code == null
          ? null
          : Input_InvitationFilterCode.fromJson(
              (l$code as Map<String, dynamic>),
            );
    }
    if (data.containsKey('creator')) {
      final l$creator = data['creator'];
      result$data['creator'] = l$creator == null
          ? null
          : Input_UserFilterInput.fromJson((l$creator as Map<String, dynamic>));
    }
    if (data.containsKey('user')) {
      final l$user = data['user'];
      result$data['user'] = l$user == null
          ? null
          : Input_UserFilterInput.fromJson((l$user as Map<String, dynamic>));
    }
    return Input_InvitationFilterInput._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_InvitationFilterInput>? get and =>
      (_$data['and'] as List<Input_InvitationFilterInput>?);

  List<Input_InvitationFilterInput>? get or =>
      (_$data['or'] as List<Input_InvitationFilterInput>?);

  List<Input_InvitationFilterInput>? get not =>
      (_$data['not'] as List<Input_InvitationFilterInput>?);

  Input_InvitationFilterId? get id =>
      (_$data['id'] as Input_InvitationFilterId?);

  Input_InvitationFilterUserUid? get userUid =>
      (_$data['userUid'] as Input_InvitationFilterUserUid?);

  Input_InvitationFilterCreatedBy? get createdBy =>
      (_$data['createdBy'] as Input_InvitationFilterCreatedBy?);

  Input_InvitationFilterCreatedAt? get createdAt =>
      (_$data['createdAt'] as Input_InvitationFilterCreatedAt?);

  Input_InvitationFilterExpiresAt? get expiresAt =>
      (_$data['expiresAt'] as Input_InvitationFilterExpiresAt?);

  Input_InvitationFilterClaimedAt? get claimedAt =>
      (_$data['claimedAt'] as Input_InvitationFilterClaimedAt?);

  Input_InvitationFilterCode? get code =>
      (_$data['code'] as Input_InvitationFilterCode?);

  Input_UserFilterInput? get creator =>
      (_$data['creator'] as Input_UserFilterInput?);

  Input_UserFilterInput? get user => (_$data['user'] as Input_UserFilterInput?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('and')) {
      final l$and = and;
      result$data['and'] = l$and?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('or')) {
      final l$or = or;
      result$data['or'] = l$or?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('not')) {
      final l$not = not;
      result$data['not'] = l$not?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('id')) {
      final l$id = id;
      result$data['id'] = l$id?.toJson();
    }
    if (_$data.containsKey('userUid')) {
      final l$userUid = userUid;
      result$data['userUid'] = l$userUid?.toJson();
    }
    if (_$data.containsKey('createdBy')) {
      final l$createdBy = createdBy;
      result$data['createdBy'] = l$createdBy?.toJson();
    }
    if (_$data.containsKey('createdAt')) {
      final l$createdAt = createdAt;
      result$data['createdAt'] = l$createdAt?.toJson();
    }
    if (_$data.containsKey('expiresAt')) {
      final l$expiresAt = expiresAt;
      result$data['expiresAt'] = l$expiresAt?.toJson();
    }
    if (_$data.containsKey('claimedAt')) {
      final l$claimedAt = claimedAt;
      result$data['claimedAt'] = l$claimedAt?.toJson();
    }
    if (_$data.containsKey('code')) {
      final l$code = code;
      result$data['code'] = l$code?.toJson();
    }
    if (_$data.containsKey('creator')) {
      final l$creator = creator;
      result$data['creator'] = l$creator?.toJson();
    }
    if (_$data.containsKey('user')) {
      final l$user = user;
      result$data['user'] = l$user?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_InvitationFilterInput<Input_InvitationFilterInput>
  get copyWith => CopyWith_Input_InvitationFilterInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_InvitationFilterInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$and = and;
    final lOther$and = other.and;
    if (_$data.containsKey('and') != other._$data.containsKey('and')) {
      return false;
    }
    if (l$and != null && lOther$and != null) {
      if (l$and.length != lOther$and.length) {
        return false;
      }
      for (int i = 0; i < l$and.length; i++) {
        final l$and$entry = l$and[i];
        final lOther$and$entry = lOther$and[i];
        if (l$and$entry != lOther$and$entry) {
          return false;
        }
      }
    } else if (l$and != lOther$and) {
      return false;
    }
    final l$or = or;
    final lOther$or = other.or;
    if (_$data.containsKey('or') != other._$data.containsKey('or')) {
      return false;
    }
    if (l$or != null && lOther$or != null) {
      if (l$or.length != lOther$or.length) {
        return false;
      }
      for (int i = 0; i < l$or.length; i++) {
        final l$or$entry = l$or[i];
        final lOther$or$entry = lOther$or[i];
        if (l$or$entry != lOther$or$entry) {
          return false;
        }
      }
    } else if (l$or != lOther$or) {
      return false;
    }
    final l$not = not;
    final lOther$not = other.not;
    if (_$data.containsKey('not') != other._$data.containsKey('not')) {
      return false;
    }
    if (l$not != null && lOther$not != null) {
      if (l$not.length != lOther$not.length) {
        return false;
      }
      for (int i = 0; i < l$not.length; i++) {
        final l$not$entry = l$not[i];
        final lOther$not$entry = lOther$not[i];
        if (l$not$entry != lOther$not$entry) {
          return false;
        }
      }
    } else if (l$not != lOther$not) {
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
    final l$userUid = userUid;
    final lOther$userUid = other.userUid;
    if (_$data.containsKey('userUid') != other._$data.containsKey('userUid')) {
      return false;
    }
    if (l$userUid != lOther$userUid) {
      return false;
    }
    final l$createdBy = createdBy;
    final lOther$createdBy = other.createdBy;
    if (_$data.containsKey('createdBy') !=
        other._$data.containsKey('createdBy')) {
      return false;
    }
    if (l$createdBy != lOther$createdBy) {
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
    final l$expiresAt = expiresAt;
    final lOther$expiresAt = other.expiresAt;
    if (_$data.containsKey('expiresAt') !=
        other._$data.containsKey('expiresAt')) {
      return false;
    }
    if (l$expiresAt != lOther$expiresAt) {
      return false;
    }
    final l$claimedAt = claimedAt;
    final lOther$claimedAt = other.claimedAt;
    if (_$data.containsKey('claimedAt') !=
        other._$data.containsKey('claimedAt')) {
      return false;
    }
    if (l$claimedAt != lOther$claimedAt) {
      return false;
    }
    final l$code = code;
    final lOther$code = other.code;
    if (_$data.containsKey('code') != other._$data.containsKey('code')) {
      return false;
    }
    if (l$code != lOther$code) {
      return false;
    }
    final l$creator = creator;
    final lOther$creator = other.creator;
    if (_$data.containsKey('creator') != other._$data.containsKey('creator')) {
      return false;
    }
    if (l$creator != lOther$creator) {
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
    final l$and = and;
    final l$or = or;
    final l$not = not;
    final l$id = id;
    final l$userUid = userUid;
    final l$createdBy = createdBy;
    final l$createdAt = createdAt;
    final l$expiresAt = expiresAt;
    final l$claimedAt = claimedAt;
    final l$code = code;
    final l$creator = creator;
    final l$user = user;
    return Object.hashAll([
      _$data.containsKey('and')
          ? l$and == null
                ? null
                : Object.hashAll(l$and.map((v) => v))
          : const {},
      _$data.containsKey('or')
          ? l$or == null
                ? null
                : Object.hashAll(l$or.map((v) => v))
          : const {},
      _$data.containsKey('not')
          ? l$not == null
                ? null
                : Object.hashAll(l$not.map((v) => v))
          : const {},
      _$data.containsKey('id') ? l$id : const {},
      _$data.containsKey('userUid') ? l$userUid : const {},
      _$data.containsKey('createdBy') ? l$createdBy : const {},
      _$data.containsKey('createdAt') ? l$createdAt : const {},
      _$data.containsKey('expiresAt') ? l$expiresAt : const {},
      _$data.containsKey('claimedAt') ? l$claimedAt : const {},
      _$data.containsKey('code') ? l$code : const {},
      _$data.containsKey('creator') ? l$creator : const {},
      _$data.containsKey('user') ? l$user : const {},
    ]);
  }
}

abstract class CopyWith_Input_InvitationFilterInput<TRes> {
  factory CopyWith_Input_InvitationFilterInput(
    Input_InvitationFilterInput instance,
    TRes Function(Input_InvitationFilterInput) then,
  ) = _CopyWithImpl_Input_InvitationFilterInput;

  factory CopyWith_Input_InvitationFilterInput.stub(TRes res) =
      _CopyWithStubImpl_Input_InvitationFilterInput;

  TRes call({
    List<Input_InvitationFilterInput>? and,
    List<Input_InvitationFilterInput>? or,
    List<Input_InvitationFilterInput>? not,
    Input_InvitationFilterId? id,
    Input_InvitationFilterUserUid? userUid,
    Input_InvitationFilterCreatedBy? createdBy,
    Input_InvitationFilterCreatedAt? createdAt,
    Input_InvitationFilterExpiresAt? expiresAt,
    Input_InvitationFilterClaimedAt? claimedAt,
    Input_InvitationFilterCode? code,
    Input_UserFilterInput? creator,
    Input_UserFilterInput? user,
  });
  TRes and(
    Iterable<Input_InvitationFilterInput>? Function(
      Iterable<
        CopyWith_Input_InvitationFilterInput<Input_InvitationFilterInput>
      >?,
    )
    _fn,
  );
  TRes or(
    Iterable<Input_InvitationFilterInput>? Function(
      Iterable<
        CopyWith_Input_InvitationFilterInput<Input_InvitationFilterInput>
      >?,
    )
    _fn,
  );
  TRes not(
    Iterable<Input_InvitationFilterInput>? Function(
      Iterable<
        CopyWith_Input_InvitationFilterInput<Input_InvitationFilterInput>
      >?,
    )
    _fn,
  );
  CopyWith_Input_InvitationFilterId<TRes> get id;
  CopyWith_Input_InvitationFilterUserUid<TRes> get userUid;
  CopyWith_Input_InvitationFilterCreatedBy<TRes> get createdBy;
  CopyWith_Input_InvitationFilterCreatedAt<TRes> get createdAt;
  CopyWith_Input_InvitationFilterExpiresAt<TRes> get expiresAt;
  CopyWith_Input_InvitationFilterClaimedAt<TRes> get claimedAt;
  CopyWith_Input_InvitationFilterCode<TRes> get code;
  CopyWith_Input_UserFilterInput<TRes> get creator;
  CopyWith_Input_UserFilterInput<TRes> get user;
}

class _CopyWithImpl_Input_InvitationFilterInput<TRes>
    implements CopyWith_Input_InvitationFilterInput<TRes> {
  _CopyWithImpl_Input_InvitationFilterInput(this._instance, this._then);

  final Input_InvitationFilterInput _instance;

  final TRes Function(Input_InvitationFilterInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? and = _undefined,
    Object? or = _undefined,
    Object? not = _undefined,
    Object? id = _undefined,
    Object? userUid = _undefined,
    Object? createdBy = _undefined,
    Object? createdAt = _undefined,
    Object? expiresAt = _undefined,
    Object? claimedAt = _undefined,
    Object? code = _undefined,
    Object? creator = _undefined,
    Object? user = _undefined,
  }) => _then(
    Input_InvitationFilterInput._({
      ..._instance._$data,
      if (and != _undefined) 'and': (and as List<Input_InvitationFilterInput>?),
      if (or != _undefined) 'or': (or as List<Input_InvitationFilterInput>?),
      if (not != _undefined) 'not': (not as List<Input_InvitationFilterInput>?),
      if (id != _undefined) 'id': (id as Input_InvitationFilterId?),
      if (userUid != _undefined)
        'userUid': (userUid as Input_InvitationFilterUserUid?),
      if (createdBy != _undefined)
        'createdBy': (createdBy as Input_InvitationFilterCreatedBy?),
      if (createdAt != _undefined)
        'createdAt': (createdAt as Input_InvitationFilterCreatedAt?),
      if (expiresAt != _undefined)
        'expiresAt': (expiresAt as Input_InvitationFilterExpiresAt?),
      if (claimedAt != _undefined)
        'claimedAt': (claimedAt as Input_InvitationFilterClaimedAt?),
      if (code != _undefined) 'code': (code as Input_InvitationFilterCode?),
      if (creator != _undefined) 'creator': (creator as Input_UserFilterInput?),
      if (user != _undefined) 'user': (user as Input_UserFilterInput?),
    }),
  );

  TRes and(
    Iterable<Input_InvitationFilterInput>? Function(
      Iterable<
        CopyWith_Input_InvitationFilterInput<Input_InvitationFilterInput>
      >?,
    )
    _fn,
  ) => call(
    and: _fn(
      _instance.and?.map(
        (e) => CopyWith_Input_InvitationFilterInput(e, (i) => i),
      ),
    )?.toList(),
  );

  TRes or(
    Iterable<Input_InvitationFilterInput>? Function(
      Iterable<
        CopyWith_Input_InvitationFilterInput<Input_InvitationFilterInput>
      >?,
    )
    _fn,
  ) => call(
    or: _fn(
      _instance.or?.map(
        (e) => CopyWith_Input_InvitationFilterInput(e, (i) => i),
      ),
    )?.toList(),
  );

  TRes not(
    Iterable<Input_InvitationFilterInput>? Function(
      Iterable<
        CopyWith_Input_InvitationFilterInput<Input_InvitationFilterInput>
      >?,
    )
    _fn,
  ) => call(
    not: _fn(
      _instance.not?.map(
        (e) => CopyWith_Input_InvitationFilterInput(e, (i) => i),
      ),
    )?.toList(),
  );

  CopyWith_Input_InvitationFilterId<TRes> get id {
    final local$id = _instance.id;
    return local$id == null
        ? CopyWith_Input_InvitationFilterId.stub(_then(_instance))
        : CopyWith_Input_InvitationFilterId(local$id, (e) => call(id: e));
  }

  CopyWith_Input_InvitationFilterUserUid<TRes> get userUid {
    final local$userUid = _instance.userUid;
    return local$userUid == null
        ? CopyWith_Input_InvitationFilterUserUid.stub(_then(_instance))
        : CopyWith_Input_InvitationFilterUserUid(
            local$userUid,
            (e) => call(userUid: e),
          );
  }

  CopyWith_Input_InvitationFilterCreatedBy<TRes> get createdBy {
    final local$createdBy = _instance.createdBy;
    return local$createdBy == null
        ? CopyWith_Input_InvitationFilterCreatedBy.stub(_then(_instance))
        : CopyWith_Input_InvitationFilterCreatedBy(
            local$createdBy,
            (e) => call(createdBy: e),
          );
  }

  CopyWith_Input_InvitationFilterCreatedAt<TRes> get createdAt {
    final local$createdAt = _instance.createdAt;
    return local$createdAt == null
        ? CopyWith_Input_InvitationFilterCreatedAt.stub(_then(_instance))
        : CopyWith_Input_InvitationFilterCreatedAt(
            local$createdAt,
            (e) => call(createdAt: e),
          );
  }

  CopyWith_Input_InvitationFilterExpiresAt<TRes> get expiresAt {
    final local$expiresAt = _instance.expiresAt;
    return local$expiresAt == null
        ? CopyWith_Input_InvitationFilterExpiresAt.stub(_then(_instance))
        : CopyWith_Input_InvitationFilterExpiresAt(
            local$expiresAt,
            (e) => call(expiresAt: e),
          );
  }

  CopyWith_Input_InvitationFilterClaimedAt<TRes> get claimedAt {
    final local$claimedAt = _instance.claimedAt;
    return local$claimedAt == null
        ? CopyWith_Input_InvitationFilterClaimedAt.stub(_then(_instance))
        : CopyWith_Input_InvitationFilterClaimedAt(
            local$claimedAt,
            (e) => call(claimedAt: e),
          );
  }

  CopyWith_Input_InvitationFilterCode<TRes> get code {
    final local$code = _instance.code;
    return local$code == null
        ? CopyWith_Input_InvitationFilterCode.stub(_then(_instance))
        : CopyWith_Input_InvitationFilterCode(local$code, (e) => call(code: e));
  }

  CopyWith_Input_UserFilterInput<TRes> get creator {
    final local$creator = _instance.creator;
    return local$creator == null
        ? CopyWith_Input_UserFilterInput.stub(_then(_instance))
        : CopyWith_Input_UserFilterInput(
            local$creator,
            (e) => call(creator: e),
          );
  }

  CopyWith_Input_UserFilterInput<TRes> get user {
    final local$user = _instance.user;
    return local$user == null
        ? CopyWith_Input_UserFilterInput.stub(_then(_instance))
        : CopyWith_Input_UserFilterInput(local$user, (e) => call(user: e));
  }
}

class _CopyWithStubImpl_Input_InvitationFilterInput<TRes>
    implements CopyWith_Input_InvitationFilterInput<TRes> {
  _CopyWithStubImpl_Input_InvitationFilterInput(this._res);

  TRes _res;

  call({
    List<Input_InvitationFilterInput>? and,
    List<Input_InvitationFilterInput>? or,
    List<Input_InvitationFilterInput>? not,
    Input_InvitationFilterId? id,
    Input_InvitationFilterUserUid? userUid,
    Input_InvitationFilterCreatedBy? createdBy,
    Input_InvitationFilterCreatedAt? createdAt,
    Input_InvitationFilterExpiresAt? expiresAt,
    Input_InvitationFilterClaimedAt? claimedAt,
    Input_InvitationFilterCode? code,
    Input_UserFilterInput? creator,
    Input_UserFilterInput? user,
  }) => _res;

  and(_fn) => _res;

  or(_fn) => _res;

  not(_fn) => _res;

  CopyWith_Input_InvitationFilterId<TRes> get id =>
      CopyWith_Input_InvitationFilterId.stub(_res);

  CopyWith_Input_InvitationFilterUserUid<TRes> get userUid =>
      CopyWith_Input_InvitationFilterUserUid.stub(_res);

  CopyWith_Input_InvitationFilterCreatedBy<TRes> get createdBy =>
      CopyWith_Input_InvitationFilterCreatedBy.stub(_res);

  CopyWith_Input_InvitationFilterCreatedAt<TRes> get createdAt =>
      CopyWith_Input_InvitationFilterCreatedAt.stub(_res);

  CopyWith_Input_InvitationFilterExpiresAt<TRes> get expiresAt =>
      CopyWith_Input_InvitationFilterExpiresAt.stub(_res);

  CopyWith_Input_InvitationFilterClaimedAt<TRes> get claimedAt =>
      CopyWith_Input_InvitationFilterClaimedAt.stub(_res);

  CopyWith_Input_InvitationFilterCode<TRes> get code =>
      CopyWith_Input_InvitationFilterCode.stub(_res);

  CopyWith_Input_UserFilterInput<TRes> get creator =>
      CopyWith_Input_UserFilterInput.stub(_res);

  CopyWith_Input_UserFilterInput<TRes> get user =>
      CopyWith_Input_UserFilterInput.stub(_res);
}

class Input_RegisterFirebaseInstallationInput {
  factory Input_RegisterFirebaseInstallationInput({
    required String installationId,
  }) => Input_RegisterFirebaseInstallationInput._({
    r'installationId': installationId,
  });

  Input_RegisterFirebaseInstallationInput._(this._$data);

  factory Input_RegisterFirebaseInstallationInput.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$installationId = data['installationId'];
    result$data['installationId'] = (l$installationId as String);
    return Input_RegisterFirebaseInstallationInput._(result$data);
  }

  Map<String, dynamic> _$data;

  String get installationId => (_$data['installationId'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$installationId = installationId;
    result$data['installationId'] = l$installationId;
    return result$data;
  }

  CopyWith_Input_RegisterFirebaseInstallationInput<
    Input_RegisterFirebaseInstallationInput
  >
  get copyWith =>
      CopyWith_Input_RegisterFirebaseInstallationInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_RegisterFirebaseInstallationInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$installationId = installationId;
    final lOther$installationId = other.installationId;
    if (l$installationId != lOther$installationId) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$installationId = installationId;
    return Object.hashAll([l$installationId]);
  }
}

abstract class CopyWith_Input_RegisterFirebaseInstallationInput<TRes> {
  factory CopyWith_Input_RegisterFirebaseInstallationInput(
    Input_RegisterFirebaseInstallationInput instance,
    TRes Function(Input_RegisterFirebaseInstallationInput) then,
  ) = _CopyWithImpl_Input_RegisterFirebaseInstallationInput;

  factory CopyWith_Input_RegisterFirebaseInstallationInput.stub(TRes res) =
      _CopyWithStubImpl_Input_RegisterFirebaseInstallationInput;

  TRes call({String? installationId});
}

class _CopyWithImpl_Input_RegisterFirebaseInstallationInput<TRes>
    implements CopyWith_Input_RegisterFirebaseInstallationInput<TRes> {
  _CopyWithImpl_Input_RegisterFirebaseInstallationInput(
    this._instance,
    this._then,
  );

  final Input_RegisterFirebaseInstallationInput _instance;

  final TRes Function(Input_RegisterFirebaseInstallationInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? installationId = _undefined}) => _then(
    Input_RegisterFirebaseInstallationInput._({
      ..._instance._$data,
      if (installationId != _undefined && installationId != null)
        'installationId': (installationId as String),
    }),
  );
}

class _CopyWithStubImpl_Input_RegisterFirebaseInstallationInput<TRes>
    implements CopyWith_Input_RegisterFirebaseInstallationInput<TRes> {
  _CopyWithStubImpl_Input_RegisterFirebaseInstallationInput(this._res);

  TRes _res;

  call({String? installationId}) => _res;
}

class Input_DeviceTokenFilterCreatedAt {
  factory Input_DeviceTokenFilterCreatedAt({
    bool? isNil,
    DateTime? eq,
    DateTime? notEq,
    List<DateTime>? $in,
    DateTime? lessThan,
    DateTime? greaterThan,
    DateTime? lessThanOrEqual,
    DateTime? greaterThanOrEqual,
    DateTime? isDistinctFrom,
    DateTime? isNotDistinctFrom,
  }) => Input_DeviceTokenFilterCreatedAt._({
    if (isNil != null) r'isNil': isNil,
    if (eq != null) r'eq': eq,
    if (notEq != null) r'notEq': notEq,
    if ($in != null) r'in': $in,
    if (lessThan != null) r'lessThan': lessThan,
    if (greaterThan != null) r'greaterThan': greaterThan,
    if (lessThanOrEqual != null) r'lessThanOrEqual': lessThanOrEqual,
    if (greaterThanOrEqual != null) r'greaterThanOrEqual': greaterThanOrEqual,
    if (isDistinctFrom != null) r'isDistinctFrom': isDistinctFrom,
    if (isNotDistinctFrom != null) r'isNotDistinctFrom': isNotDistinctFrom,
  });

  Input_DeviceTokenFilterCreatedAt._(this._$data);

  factory Input_DeviceTokenFilterCreatedAt.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('isNil')) {
      final l$isNil = data['isNil'];
      result$data['isNil'] = (l$isNil as bool?);
    }
    if (data.containsKey('eq')) {
      final l$eq = data['eq'];
      result$data['eq'] = l$eq == null ? null : tstzFromString(l$eq);
    }
    if (data.containsKey('notEq')) {
      final l$notEq = data['notEq'];
      result$data['notEq'] = l$notEq == null ? null : tstzFromString(l$notEq);
    }
    if (data.containsKey('in')) {
      final l$$in = data['in'];
      result$data['in'] = (l$$in as List<dynamic>?)
          ?.map((e) => tstzFromString(e))
          .toList();
    }
    if (data.containsKey('lessThan')) {
      final l$lessThan = data['lessThan'];
      result$data['lessThan'] = l$lessThan == null
          ? null
          : tstzFromString(l$lessThan);
    }
    if (data.containsKey('greaterThan')) {
      final l$greaterThan = data['greaterThan'];
      result$data['greaterThan'] = l$greaterThan == null
          ? null
          : tstzFromString(l$greaterThan);
    }
    if (data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = data['lessThanOrEqual'];
      result$data['lessThanOrEqual'] = l$lessThanOrEqual == null
          ? null
          : tstzFromString(l$lessThanOrEqual);
    }
    if (data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = data['greaterThanOrEqual'];
      result$data['greaterThanOrEqual'] = l$greaterThanOrEqual == null
          ? null
          : tstzFromString(l$greaterThanOrEqual);
    }
    if (data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = data['isDistinctFrom'];
      result$data['isDistinctFrom'] = l$isDistinctFrom == null
          ? null
          : tstzFromString(l$isDistinctFrom);
    }
    if (data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = data['isNotDistinctFrom'];
      result$data['isNotDistinctFrom'] = l$isNotDistinctFrom == null
          ? null
          : tstzFromString(l$isNotDistinctFrom);
    }
    return Input_DeviceTokenFilterCreatedAt._(result$data);
  }

  Map<String, dynamic> _$data;

  bool? get isNil => (_$data['isNil'] as bool?);

  DateTime? get eq => (_$data['eq'] as DateTime?);

  DateTime? get notEq => (_$data['notEq'] as DateTime?);

  List<DateTime>? get $in => (_$data['in'] as List<DateTime>?);

  DateTime? get lessThan => (_$data['lessThan'] as DateTime?);

  DateTime? get greaterThan => (_$data['greaterThan'] as DateTime?);

  DateTime? get lessThanOrEqual => (_$data['lessThanOrEqual'] as DateTime?);

  DateTime? get greaterThanOrEqual =>
      (_$data['greaterThanOrEqual'] as DateTime?);

  DateTime? get isDistinctFrom => (_$data['isDistinctFrom'] as DateTime?);

  DateTime? get isNotDistinctFrom => (_$data['isNotDistinctFrom'] as DateTime?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('isNil')) {
      final l$isNil = isNil;
      result$data['isNil'] = l$isNil;
    }
    if (_$data.containsKey('eq')) {
      final l$eq = eq;
      result$data['eq'] = l$eq == null ? null : tstzToString(l$eq);
    }
    if (_$data.containsKey('notEq')) {
      final l$notEq = notEq;
      result$data['notEq'] = l$notEq == null ? null : tstzToString(l$notEq);
    }
    if (_$data.containsKey('in')) {
      final l$$in = $in;
      result$data['in'] = l$$in?.map((e) => tstzToString(e)).toList();
    }
    if (_$data.containsKey('lessThan')) {
      final l$lessThan = lessThan;
      result$data['lessThan'] = l$lessThan == null
          ? null
          : tstzToString(l$lessThan);
    }
    if (_$data.containsKey('greaterThan')) {
      final l$greaterThan = greaterThan;
      result$data['greaterThan'] = l$greaterThan == null
          ? null
          : tstzToString(l$greaterThan);
    }
    if (_$data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = lessThanOrEqual;
      result$data['lessThanOrEqual'] = l$lessThanOrEqual == null
          ? null
          : tstzToString(l$lessThanOrEqual);
    }
    if (_$data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = greaterThanOrEqual;
      result$data['greaterThanOrEqual'] = l$greaterThanOrEqual == null
          ? null
          : tstzToString(l$greaterThanOrEqual);
    }
    if (_$data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = isDistinctFrom;
      result$data['isDistinctFrom'] = l$isDistinctFrom == null
          ? null
          : tstzToString(l$isDistinctFrom);
    }
    if (_$data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = isNotDistinctFrom;
      result$data['isNotDistinctFrom'] = l$isNotDistinctFrom == null
          ? null
          : tstzToString(l$isNotDistinctFrom);
    }
    return result$data;
  }

  CopyWith_Input_DeviceTokenFilterCreatedAt<Input_DeviceTokenFilterCreatedAt>
  get copyWith => CopyWith_Input_DeviceTokenFilterCreatedAt(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DeviceTokenFilterCreatedAt ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$isNil = isNil;
    final lOther$isNil = other.isNil;
    if (_$data.containsKey('isNil') != other._$data.containsKey('isNil')) {
      return false;
    }
    if (l$isNil != lOther$isNil) {
      return false;
    }
    final l$eq = eq;
    final lOther$eq = other.eq;
    if (_$data.containsKey('eq') != other._$data.containsKey('eq')) {
      return false;
    }
    if (l$eq != lOther$eq) {
      return false;
    }
    final l$notEq = notEq;
    final lOther$notEq = other.notEq;
    if (_$data.containsKey('notEq') != other._$data.containsKey('notEq')) {
      return false;
    }
    if (l$notEq != lOther$notEq) {
      return false;
    }
    final l$$in = $in;
    final lOther$$in = other.$in;
    if (_$data.containsKey('in') != other._$data.containsKey('in')) {
      return false;
    }
    if (l$$in != null && lOther$$in != null) {
      if (l$$in.length != lOther$$in.length) {
        return false;
      }
      for (int i = 0; i < l$$in.length; i++) {
        final l$$in$entry = l$$in[i];
        final lOther$$in$entry = lOther$$in[i];
        if (l$$in$entry != lOther$$in$entry) {
          return false;
        }
      }
    } else if (l$$in != lOther$$in) {
      return false;
    }
    final l$lessThan = lessThan;
    final lOther$lessThan = other.lessThan;
    if (_$data.containsKey('lessThan') !=
        other._$data.containsKey('lessThan')) {
      return false;
    }
    if (l$lessThan != lOther$lessThan) {
      return false;
    }
    final l$greaterThan = greaterThan;
    final lOther$greaterThan = other.greaterThan;
    if (_$data.containsKey('greaterThan') !=
        other._$data.containsKey('greaterThan')) {
      return false;
    }
    if (l$greaterThan != lOther$greaterThan) {
      return false;
    }
    final l$lessThanOrEqual = lessThanOrEqual;
    final lOther$lessThanOrEqual = other.lessThanOrEqual;
    if (_$data.containsKey('lessThanOrEqual') !=
        other._$data.containsKey('lessThanOrEqual')) {
      return false;
    }
    if (l$lessThanOrEqual != lOther$lessThanOrEqual) {
      return false;
    }
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final lOther$greaterThanOrEqual = other.greaterThanOrEqual;
    if (_$data.containsKey('greaterThanOrEqual') !=
        other._$data.containsKey('greaterThanOrEqual')) {
      return false;
    }
    if (l$greaterThanOrEqual != lOther$greaterThanOrEqual) {
      return false;
    }
    final l$isDistinctFrom = isDistinctFrom;
    final lOther$isDistinctFrom = other.isDistinctFrom;
    if (_$data.containsKey('isDistinctFrom') !=
        other._$data.containsKey('isDistinctFrom')) {
      return false;
    }
    if (l$isDistinctFrom != lOther$isDistinctFrom) {
      return false;
    }
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final lOther$isNotDistinctFrom = other.isNotDistinctFrom;
    if (_$data.containsKey('isNotDistinctFrom') !=
        other._$data.containsKey('isNotDistinctFrom')) {
      return false;
    }
    if (l$isNotDistinctFrom != lOther$isNotDistinctFrom) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$isNil = isNil;
    final l$eq = eq;
    final l$notEq = notEq;
    final l$$in = $in;
    final l$lessThan = lessThan;
    final l$greaterThan = greaterThan;
    final l$lessThanOrEqual = lessThanOrEqual;
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final l$isDistinctFrom = isDistinctFrom;
    final l$isNotDistinctFrom = isNotDistinctFrom;
    return Object.hashAll([
      _$data.containsKey('isNil') ? l$isNil : const {},
      _$data.containsKey('eq') ? l$eq : const {},
      _$data.containsKey('notEq') ? l$notEq : const {},
      _$data.containsKey('in')
          ? l$$in == null
                ? null
                : Object.hashAll(l$$in.map((v) => v))
          : const {},
      _$data.containsKey('lessThan') ? l$lessThan : const {},
      _$data.containsKey('greaterThan') ? l$greaterThan : const {},
      _$data.containsKey('lessThanOrEqual') ? l$lessThanOrEqual : const {},
      _$data.containsKey('greaterThanOrEqual')
          ? l$greaterThanOrEqual
          : const {},
      _$data.containsKey('isDistinctFrom') ? l$isDistinctFrom : const {},
      _$data.containsKey('isNotDistinctFrom') ? l$isNotDistinctFrom : const {},
    ]);
  }
}

abstract class CopyWith_Input_DeviceTokenFilterCreatedAt<TRes> {
  factory CopyWith_Input_DeviceTokenFilterCreatedAt(
    Input_DeviceTokenFilterCreatedAt instance,
    TRes Function(Input_DeviceTokenFilterCreatedAt) then,
  ) = _CopyWithImpl_Input_DeviceTokenFilterCreatedAt;

  factory CopyWith_Input_DeviceTokenFilterCreatedAt.stub(TRes res) =
      _CopyWithStubImpl_Input_DeviceTokenFilterCreatedAt;

  TRes call({
    bool? isNil,
    DateTime? eq,
    DateTime? notEq,
    List<DateTime>? $in,
    DateTime? lessThan,
    DateTime? greaterThan,
    DateTime? lessThanOrEqual,
    DateTime? greaterThanOrEqual,
    DateTime? isDistinctFrom,
    DateTime? isNotDistinctFrom,
  });
}

class _CopyWithImpl_Input_DeviceTokenFilterCreatedAt<TRes>
    implements CopyWith_Input_DeviceTokenFilterCreatedAt<TRes> {
  _CopyWithImpl_Input_DeviceTokenFilterCreatedAt(this._instance, this._then);

  final Input_DeviceTokenFilterCreatedAt _instance;

  final TRes Function(Input_DeviceTokenFilterCreatedAt) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? isNil = _undefined,
    Object? eq = _undefined,
    Object? notEq = _undefined,
    Object? $in = _undefined,
    Object? lessThan = _undefined,
    Object? greaterThan = _undefined,
    Object? lessThanOrEqual = _undefined,
    Object? greaterThanOrEqual = _undefined,
    Object? isDistinctFrom = _undefined,
    Object? isNotDistinctFrom = _undefined,
  }) => _then(
    Input_DeviceTokenFilterCreatedAt._({
      ..._instance._$data,
      if (isNil != _undefined) 'isNil': (isNil as bool?),
      if (eq != _undefined) 'eq': (eq as DateTime?),
      if (notEq != _undefined) 'notEq': (notEq as DateTime?),
      if ($in != _undefined) 'in': ($in as List<DateTime>?),
      if (lessThan != _undefined) 'lessThan': (lessThan as DateTime?),
      if (greaterThan != _undefined) 'greaterThan': (greaterThan as DateTime?),
      if (lessThanOrEqual != _undefined)
        'lessThanOrEqual': (lessThanOrEqual as DateTime?),
      if (greaterThanOrEqual != _undefined)
        'greaterThanOrEqual': (greaterThanOrEqual as DateTime?),
      if (isDistinctFrom != _undefined)
        'isDistinctFrom': (isDistinctFrom as DateTime?),
      if (isNotDistinctFrom != _undefined)
        'isNotDistinctFrom': (isNotDistinctFrom as DateTime?),
    }),
  );
}

class _CopyWithStubImpl_Input_DeviceTokenFilterCreatedAt<TRes>
    implements CopyWith_Input_DeviceTokenFilterCreatedAt<TRes> {
  _CopyWithStubImpl_Input_DeviceTokenFilterCreatedAt(this._res);

  TRes _res;

  call({
    bool? isNil,
    DateTime? eq,
    DateTime? notEq,
    List<DateTime>? $in,
    DateTime? lessThan,
    DateTime? greaterThan,
    DateTime? lessThanOrEqual,
    DateTime? greaterThanOrEqual,
    DateTime? isDistinctFrom,
    DateTime? isNotDistinctFrom,
  }) => _res;
}

class Input_DeviceTokenFilterToken {
  factory Input_DeviceTokenFilterToken({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  }) => Input_DeviceTokenFilterToken._({
    if (isNil != null) r'isNil': isNil,
    if (eq != null) r'eq': eq,
    if (notEq != null) r'notEq': notEq,
    if ($in != null) r'in': $in,
    if (lessThan != null) r'lessThan': lessThan,
    if (greaterThan != null) r'greaterThan': greaterThan,
    if (lessThanOrEqual != null) r'lessThanOrEqual': lessThanOrEqual,
    if (greaterThanOrEqual != null) r'greaterThanOrEqual': greaterThanOrEqual,
    if (contains != null) r'contains': contains,
    if (isDistinctFrom != null) r'isDistinctFrom': isDistinctFrom,
    if (isNotDistinctFrom != null) r'isNotDistinctFrom': isNotDistinctFrom,
    if (stringEndsWith != null) r'stringEndsWith': stringEndsWith,
    if (stringStartsWith != null) r'stringStartsWith': stringStartsWith,
    if (like != null) r'like': like,
    if (ilike != null) r'ilike': ilike,
  });

  Input_DeviceTokenFilterToken._(this._$data);

  factory Input_DeviceTokenFilterToken.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('isNil')) {
      final l$isNil = data['isNil'];
      result$data['isNil'] = (l$isNil as bool?);
    }
    if (data.containsKey('eq')) {
      final l$eq = data['eq'];
      result$data['eq'] = (l$eq as String?);
    }
    if (data.containsKey('notEq')) {
      final l$notEq = data['notEq'];
      result$data['notEq'] = (l$notEq as String?);
    }
    if (data.containsKey('in')) {
      final l$$in = data['in'];
      result$data['in'] = (l$$in as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    if (data.containsKey('lessThan')) {
      final l$lessThan = data['lessThan'];
      result$data['lessThan'] = (l$lessThan as String?);
    }
    if (data.containsKey('greaterThan')) {
      final l$greaterThan = data['greaterThan'];
      result$data['greaterThan'] = (l$greaterThan as String?);
    }
    if (data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = data['lessThanOrEqual'];
      result$data['lessThanOrEqual'] = (l$lessThanOrEqual as String?);
    }
    if (data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = data['greaterThanOrEqual'];
      result$data['greaterThanOrEqual'] = (l$greaterThanOrEqual as String?);
    }
    if (data.containsKey('contains')) {
      final l$contains = data['contains'];
      result$data['contains'] = (l$contains as String?);
    }
    if (data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = data['isDistinctFrom'];
      result$data['isDistinctFrom'] = (l$isDistinctFrom as String?);
    }
    if (data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = data['isNotDistinctFrom'];
      result$data['isNotDistinctFrom'] = (l$isNotDistinctFrom as String?);
    }
    if (data.containsKey('stringEndsWith')) {
      final l$stringEndsWith = data['stringEndsWith'];
      result$data['stringEndsWith'] = (l$stringEndsWith as String?);
    }
    if (data.containsKey('stringStartsWith')) {
      final l$stringStartsWith = data['stringStartsWith'];
      result$data['stringStartsWith'] = (l$stringStartsWith as String?);
    }
    if (data.containsKey('like')) {
      final l$like = data['like'];
      result$data['like'] = (l$like as String?);
    }
    if (data.containsKey('ilike')) {
      final l$ilike = data['ilike'];
      result$data['ilike'] = (l$ilike as String?);
    }
    return Input_DeviceTokenFilterToken._(result$data);
  }

  Map<String, dynamic> _$data;

  bool? get isNil => (_$data['isNil'] as bool?);

  String? get eq => (_$data['eq'] as String?);

  String? get notEq => (_$data['notEq'] as String?);

  List<String>? get $in => (_$data['in'] as List<String>?);

  String? get lessThan => (_$data['lessThan'] as String?);

  String? get greaterThan => (_$data['greaterThan'] as String?);

  String? get lessThanOrEqual => (_$data['lessThanOrEqual'] as String?);

  String? get greaterThanOrEqual => (_$data['greaterThanOrEqual'] as String?);

  String? get contains => (_$data['contains'] as String?);

  String? get isDistinctFrom => (_$data['isDistinctFrom'] as String?);

  String? get isNotDistinctFrom => (_$data['isNotDistinctFrom'] as String?);

  String? get stringEndsWith => (_$data['stringEndsWith'] as String?);

  String? get stringStartsWith => (_$data['stringStartsWith'] as String?);

  String? get like => (_$data['like'] as String?);

  String? get ilike => (_$data['ilike'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('isNil')) {
      final l$isNil = isNil;
      result$data['isNil'] = l$isNil;
    }
    if (_$data.containsKey('eq')) {
      final l$eq = eq;
      result$data['eq'] = l$eq;
    }
    if (_$data.containsKey('notEq')) {
      final l$notEq = notEq;
      result$data['notEq'] = l$notEq;
    }
    if (_$data.containsKey('in')) {
      final l$$in = $in;
      result$data['in'] = l$$in?.map((e) => e).toList();
    }
    if (_$data.containsKey('lessThan')) {
      final l$lessThan = lessThan;
      result$data['lessThan'] = l$lessThan;
    }
    if (_$data.containsKey('greaterThan')) {
      final l$greaterThan = greaterThan;
      result$data['greaterThan'] = l$greaterThan;
    }
    if (_$data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = lessThanOrEqual;
      result$data['lessThanOrEqual'] = l$lessThanOrEqual;
    }
    if (_$data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = greaterThanOrEqual;
      result$data['greaterThanOrEqual'] = l$greaterThanOrEqual;
    }
    if (_$data.containsKey('contains')) {
      final l$contains = contains;
      result$data['contains'] = l$contains;
    }
    if (_$data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = isDistinctFrom;
      result$data['isDistinctFrom'] = l$isDistinctFrom;
    }
    if (_$data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = isNotDistinctFrom;
      result$data['isNotDistinctFrom'] = l$isNotDistinctFrom;
    }
    if (_$data.containsKey('stringEndsWith')) {
      final l$stringEndsWith = stringEndsWith;
      result$data['stringEndsWith'] = l$stringEndsWith;
    }
    if (_$data.containsKey('stringStartsWith')) {
      final l$stringStartsWith = stringStartsWith;
      result$data['stringStartsWith'] = l$stringStartsWith;
    }
    if (_$data.containsKey('like')) {
      final l$like = like;
      result$data['like'] = l$like;
    }
    if (_$data.containsKey('ilike')) {
      final l$ilike = ilike;
      result$data['ilike'] = l$ilike;
    }
    return result$data;
  }

  CopyWith_Input_DeviceTokenFilterToken<Input_DeviceTokenFilterToken>
  get copyWith => CopyWith_Input_DeviceTokenFilterToken(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DeviceTokenFilterToken ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$isNil = isNil;
    final lOther$isNil = other.isNil;
    if (_$data.containsKey('isNil') != other._$data.containsKey('isNil')) {
      return false;
    }
    if (l$isNil != lOther$isNil) {
      return false;
    }
    final l$eq = eq;
    final lOther$eq = other.eq;
    if (_$data.containsKey('eq') != other._$data.containsKey('eq')) {
      return false;
    }
    if (l$eq != lOther$eq) {
      return false;
    }
    final l$notEq = notEq;
    final lOther$notEq = other.notEq;
    if (_$data.containsKey('notEq') != other._$data.containsKey('notEq')) {
      return false;
    }
    if (l$notEq != lOther$notEq) {
      return false;
    }
    final l$$in = $in;
    final lOther$$in = other.$in;
    if (_$data.containsKey('in') != other._$data.containsKey('in')) {
      return false;
    }
    if (l$$in != null && lOther$$in != null) {
      if (l$$in.length != lOther$$in.length) {
        return false;
      }
      for (int i = 0; i < l$$in.length; i++) {
        final l$$in$entry = l$$in[i];
        final lOther$$in$entry = lOther$$in[i];
        if (l$$in$entry != lOther$$in$entry) {
          return false;
        }
      }
    } else if (l$$in != lOther$$in) {
      return false;
    }
    final l$lessThan = lessThan;
    final lOther$lessThan = other.lessThan;
    if (_$data.containsKey('lessThan') !=
        other._$data.containsKey('lessThan')) {
      return false;
    }
    if (l$lessThan != lOther$lessThan) {
      return false;
    }
    final l$greaterThan = greaterThan;
    final lOther$greaterThan = other.greaterThan;
    if (_$data.containsKey('greaterThan') !=
        other._$data.containsKey('greaterThan')) {
      return false;
    }
    if (l$greaterThan != lOther$greaterThan) {
      return false;
    }
    final l$lessThanOrEqual = lessThanOrEqual;
    final lOther$lessThanOrEqual = other.lessThanOrEqual;
    if (_$data.containsKey('lessThanOrEqual') !=
        other._$data.containsKey('lessThanOrEqual')) {
      return false;
    }
    if (l$lessThanOrEqual != lOther$lessThanOrEqual) {
      return false;
    }
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final lOther$greaterThanOrEqual = other.greaterThanOrEqual;
    if (_$data.containsKey('greaterThanOrEqual') !=
        other._$data.containsKey('greaterThanOrEqual')) {
      return false;
    }
    if (l$greaterThanOrEqual != lOther$greaterThanOrEqual) {
      return false;
    }
    final l$contains = contains;
    final lOther$contains = other.contains;
    if (_$data.containsKey('contains') !=
        other._$data.containsKey('contains')) {
      return false;
    }
    if (l$contains != lOther$contains) {
      return false;
    }
    final l$isDistinctFrom = isDistinctFrom;
    final lOther$isDistinctFrom = other.isDistinctFrom;
    if (_$data.containsKey('isDistinctFrom') !=
        other._$data.containsKey('isDistinctFrom')) {
      return false;
    }
    if (l$isDistinctFrom != lOther$isDistinctFrom) {
      return false;
    }
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final lOther$isNotDistinctFrom = other.isNotDistinctFrom;
    if (_$data.containsKey('isNotDistinctFrom') !=
        other._$data.containsKey('isNotDistinctFrom')) {
      return false;
    }
    if (l$isNotDistinctFrom != lOther$isNotDistinctFrom) {
      return false;
    }
    final l$stringEndsWith = stringEndsWith;
    final lOther$stringEndsWith = other.stringEndsWith;
    if (_$data.containsKey('stringEndsWith') !=
        other._$data.containsKey('stringEndsWith')) {
      return false;
    }
    if (l$stringEndsWith != lOther$stringEndsWith) {
      return false;
    }
    final l$stringStartsWith = stringStartsWith;
    final lOther$stringStartsWith = other.stringStartsWith;
    if (_$data.containsKey('stringStartsWith') !=
        other._$data.containsKey('stringStartsWith')) {
      return false;
    }
    if (l$stringStartsWith != lOther$stringStartsWith) {
      return false;
    }
    final l$like = like;
    final lOther$like = other.like;
    if (_$data.containsKey('like') != other._$data.containsKey('like')) {
      return false;
    }
    if (l$like != lOther$like) {
      return false;
    }
    final l$ilike = ilike;
    final lOther$ilike = other.ilike;
    if (_$data.containsKey('ilike') != other._$data.containsKey('ilike')) {
      return false;
    }
    if (l$ilike != lOther$ilike) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$isNil = isNil;
    final l$eq = eq;
    final l$notEq = notEq;
    final l$$in = $in;
    final l$lessThan = lessThan;
    final l$greaterThan = greaterThan;
    final l$lessThanOrEqual = lessThanOrEqual;
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final l$contains = contains;
    final l$isDistinctFrom = isDistinctFrom;
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final l$stringEndsWith = stringEndsWith;
    final l$stringStartsWith = stringStartsWith;
    final l$like = like;
    final l$ilike = ilike;
    return Object.hashAll([
      _$data.containsKey('isNil') ? l$isNil : const {},
      _$data.containsKey('eq') ? l$eq : const {},
      _$data.containsKey('notEq') ? l$notEq : const {},
      _$data.containsKey('in')
          ? l$$in == null
                ? null
                : Object.hashAll(l$$in.map((v) => v))
          : const {},
      _$data.containsKey('lessThan') ? l$lessThan : const {},
      _$data.containsKey('greaterThan') ? l$greaterThan : const {},
      _$data.containsKey('lessThanOrEqual') ? l$lessThanOrEqual : const {},
      _$data.containsKey('greaterThanOrEqual')
          ? l$greaterThanOrEqual
          : const {},
      _$data.containsKey('contains') ? l$contains : const {},
      _$data.containsKey('isDistinctFrom') ? l$isDistinctFrom : const {},
      _$data.containsKey('isNotDistinctFrom') ? l$isNotDistinctFrom : const {},
      _$data.containsKey('stringEndsWith') ? l$stringEndsWith : const {},
      _$data.containsKey('stringStartsWith') ? l$stringStartsWith : const {},
      _$data.containsKey('like') ? l$like : const {},
      _$data.containsKey('ilike') ? l$ilike : const {},
    ]);
  }
}

abstract class CopyWith_Input_DeviceTokenFilterToken<TRes> {
  factory CopyWith_Input_DeviceTokenFilterToken(
    Input_DeviceTokenFilterToken instance,
    TRes Function(Input_DeviceTokenFilterToken) then,
  ) = _CopyWithImpl_Input_DeviceTokenFilterToken;

  factory CopyWith_Input_DeviceTokenFilterToken.stub(TRes res) =
      _CopyWithStubImpl_Input_DeviceTokenFilterToken;

  TRes call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  });
}

class _CopyWithImpl_Input_DeviceTokenFilterToken<TRes>
    implements CopyWith_Input_DeviceTokenFilterToken<TRes> {
  _CopyWithImpl_Input_DeviceTokenFilterToken(this._instance, this._then);

  final Input_DeviceTokenFilterToken _instance;

  final TRes Function(Input_DeviceTokenFilterToken) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? isNil = _undefined,
    Object? eq = _undefined,
    Object? notEq = _undefined,
    Object? $in = _undefined,
    Object? lessThan = _undefined,
    Object? greaterThan = _undefined,
    Object? lessThanOrEqual = _undefined,
    Object? greaterThanOrEqual = _undefined,
    Object? contains = _undefined,
    Object? isDistinctFrom = _undefined,
    Object? isNotDistinctFrom = _undefined,
    Object? stringEndsWith = _undefined,
    Object? stringStartsWith = _undefined,
    Object? like = _undefined,
    Object? ilike = _undefined,
  }) => _then(
    Input_DeviceTokenFilterToken._({
      ..._instance._$data,
      if (isNil != _undefined) 'isNil': (isNil as bool?),
      if (eq != _undefined) 'eq': (eq as String?),
      if (notEq != _undefined) 'notEq': (notEq as String?),
      if ($in != _undefined) 'in': ($in as List<String>?),
      if (lessThan != _undefined) 'lessThan': (lessThan as String?),
      if (greaterThan != _undefined) 'greaterThan': (greaterThan as String?),
      if (lessThanOrEqual != _undefined)
        'lessThanOrEqual': (lessThanOrEqual as String?),
      if (greaterThanOrEqual != _undefined)
        'greaterThanOrEqual': (greaterThanOrEqual as String?),
      if (contains != _undefined) 'contains': (contains as String?),
      if (isDistinctFrom != _undefined)
        'isDistinctFrom': (isDistinctFrom as String?),
      if (isNotDistinctFrom != _undefined)
        'isNotDistinctFrom': (isNotDistinctFrom as String?),
      if (stringEndsWith != _undefined)
        'stringEndsWith': (stringEndsWith as String?),
      if (stringStartsWith != _undefined)
        'stringStartsWith': (stringStartsWith as String?),
      if (like != _undefined) 'like': (like as String?),
      if (ilike != _undefined) 'ilike': (ilike as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_DeviceTokenFilterToken<TRes>
    implements CopyWith_Input_DeviceTokenFilterToken<TRes> {
  _CopyWithStubImpl_Input_DeviceTokenFilterToken(this._res);

  TRes _res;

  call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? contains,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
    String? stringEndsWith,
    String? stringStartsWith,
    String? like,
    String? ilike,
  }) => _res;
}

class Input_DeviceTokenFilterUid {
  factory Input_DeviceTokenFilterUid({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
  }) => Input_DeviceTokenFilterUid._({
    if (isNil != null) r'isNil': isNil,
    if (eq != null) r'eq': eq,
    if (notEq != null) r'notEq': notEq,
    if ($in != null) r'in': $in,
    if (lessThan != null) r'lessThan': lessThan,
    if (greaterThan != null) r'greaterThan': greaterThan,
    if (lessThanOrEqual != null) r'lessThanOrEqual': lessThanOrEqual,
    if (greaterThanOrEqual != null) r'greaterThanOrEqual': greaterThanOrEqual,
    if (isDistinctFrom != null) r'isDistinctFrom': isDistinctFrom,
    if (isNotDistinctFrom != null) r'isNotDistinctFrom': isNotDistinctFrom,
  });

  Input_DeviceTokenFilterUid._(this._$data);

  factory Input_DeviceTokenFilterUid.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('isNil')) {
      final l$isNil = data['isNil'];
      result$data['isNil'] = (l$isNil as bool?);
    }
    if (data.containsKey('eq')) {
      final l$eq = data['eq'];
      result$data['eq'] = (l$eq as String?);
    }
    if (data.containsKey('notEq')) {
      final l$notEq = data['notEq'];
      result$data['notEq'] = (l$notEq as String?);
    }
    if (data.containsKey('in')) {
      final l$$in = data['in'];
      result$data['in'] = (l$$in as List<dynamic>?)
          ?.map((e) => (e as String))
          .toList();
    }
    if (data.containsKey('lessThan')) {
      final l$lessThan = data['lessThan'];
      result$data['lessThan'] = (l$lessThan as String?);
    }
    if (data.containsKey('greaterThan')) {
      final l$greaterThan = data['greaterThan'];
      result$data['greaterThan'] = (l$greaterThan as String?);
    }
    if (data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = data['lessThanOrEqual'];
      result$data['lessThanOrEqual'] = (l$lessThanOrEqual as String?);
    }
    if (data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = data['greaterThanOrEqual'];
      result$data['greaterThanOrEqual'] = (l$greaterThanOrEqual as String?);
    }
    if (data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = data['isDistinctFrom'];
      result$data['isDistinctFrom'] = (l$isDistinctFrom as String?);
    }
    if (data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = data['isNotDistinctFrom'];
      result$data['isNotDistinctFrom'] = (l$isNotDistinctFrom as String?);
    }
    return Input_DeviceTokenFilterUid._(result$data);
  }

  Map<String, dynamic> _$data;

  bool? get isNil => (_$data['isNil'] as bool?);

  String? get eq => (_$data['eq'] as String?);

  String? get notEq => (_$data['notEq'] as String?);

  List<String>? get $in => (_$data['in'] as List<String>?);

  String? get lessThan => (_$data['lessThan'] as String?);

  String? get greaterThan => (_$data['greaterThan'] as String?);

  String? get lessThanOrEqual => (_$data['lessThanOrEqual'] as String?);

  String? get greaterThanOrEqual => (_$data['greaterThanOrEqual'] as String?);

  String? get isDistinctFrom => (_$data['isDistinctFrom'] as String?);

  String? get isNotDistinctFrom => (_$data['isNotDistinctFrom'] as String?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('isNil')) {
      final l$isNil = isNil;
      result$data['isNil'] = l$isNil;
    }
    if (_$data.containsKey('eq')) {
      final l$eq = eq;
      result$data['eq'] = l$eq;
    }
    if (_$data.containsKey('notEq')) {
      final l$notEq = notEq;
      result$data['notEq'] = l$notEq;
    }
    if (_$data.containsKey('in')) {
      final l$$in = $in;
      result$data['in'] = l$$in?.map((e) => e).toList();
    }
    if (_$data.containsKey('lessThan')) {
      final l$lessThan = lessThan;
      result$data['lessThan'] = l$lessThan;
    }
    if (_$data.containsKey('greaterThan')) {
      final l$greaterThan = greaterThan;
      result$data['greaterThan'] = l$greaterThan;
    }
    if (_$data.containsKey('lessThanOrEqual')) {
      final l$lessThanOrEqual = lessThanOrEqual;
      result$data['lessThanOrEqual'] = l$lessThanOrEqual;
    }
    if (_$data.containsKey('greaterThanOrEqual')) {
      final l$greaterThanOrEqual = greaterThanOrEqual;
      result$data['greaterThanOrEqual'] = l$greaterThanOrEqual;
    }
    if (_$data.containsKey('isDistinctFrom')) {
      final l$isDistinctFrom = isDistinctFrom;
      result$data['isDistinctFrom'] = l$isDistinctFrom;
    }
    if (_$data.containsKey('isNotDistinctFrom')) {
      final l$isNotDistinctFrom = isNotDistinctFrom;
      result$data['isNotDistinctFrom'] = l$isNotDistinctFrom;
    }
    return result$data;
  }

  CopyWith_Input_DeviceTokenFilterUid<Input_DeviceTokenFilterUid>
  get copyWith => CopyWith_Input_DeviceTokenFilterUid(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DeviceTokenFilterUid ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$isNil = isNil;
    final lOther$isNil = other.isNil;
    if (_$data.containsKey('isNil') != other._$data.containsKey('isNil')) {
      return false;
    }
    if (l$isNil != lOther$isNil) {
      return false;
    }
    final l$eq = eq;
    final lOther$eq = other.eq;
    if (_$data.containsKey('eq') != other._$data.containsKey('eq')) {
      return false;
    }
    if (l$eq != lOther$eq) {
      return false;
    }
    final l$notEq = notEq;
    final lOther$notEq = other.notEq;
    if (_$data.containsKey('notEq') != other._$data.containsKey('notEq')) {
      return false;
    }
    if (l$notEq != lOther$notEq) {
      return false;
    }
    final l$$in = $in;
    final lOther$$in = other.$in;
    if (_$data.containsKey('in') != other._$data.containsKey('in')) {
      return false;
    }
    if (l$$in != null && lOther$$in != null) {
      if (l$$in.length != lOther$$in.length) {
        return false;
      }
      for (int i = 0; i < l$$in.length; i++) {
        final l$$in$entry = l$$in[i];
        final lOther$$in$entry = lOther$$in[i];
        if (l$$in$entry != lOther$$in$entry) {
          return false;
        }
      }
    } else if (l$$in != lOther$$in) {
      return false;
    }
    final l$lessThan = lessThan;
    final lOther$lessThan = other.lessThan;
    if (_$data.containsKey('lessThan') !=
        other._$data.containsKey('lessThan')) {
      return false;
    }
    if (l$lessThan != lOther$lessThan) {
      return false;
    }
    final l$greaterThan = greaterThan;
    final lOther$greaterThan = other.greaterThan;
    if (_$data.containsKey('greaterThan') !=
        other._$data.containsKey('greaterThan')) {
      return false;
    }
    if (l$greaterThan != lOther$greaterThan) {
      return false;
    }
    final l$lessThanOrEqual = lessThanOrEqual;
    final lOther$lessThanOrEqual = other.lessThanOrEqual;
    if (_$data.containsKey('lessThanOrEqual') !=
        other._$data.containsKey('lessThanOrEqual')) {
      return false;
    }
    if (l$lessThanOrEqual != lOther$lessThanOrEqual) {
      return false;
    }
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final lOther$greaterThanOrEqual = other.greaterThanOrEqual;
    if (_$data.containsKey('greaterThanOrEqual') !=
        other._$data.containsKey('greaterThanOrEqual')) {
      return false;
    }
    if (l$greaterThanOrEqual != lOther$greaterThanOrEqual) {
      return false;
    }
    final l$isDistinctFrom = isDistinctFrom;
    final lOther$isDistinctFrom = other.isDistinctFrom;
    if (_$data.containsKey('isDistinctFrom') !=
        other._$data.containsKey('isDistinctFrom')) {
      return false;
    }
    if (l$isDistinctFrom != lOther$isDistinctFrom) {
      return false;
    }
    final l$isNotDistinctFrom = isNotDistinctFrom;
    final lOther$isNotDistinctFrom = other.isNotDistinctFrom;
    if (_$data.containsKey('isNotDistinctFrom') !=
        other._$data.containsKey('isNotDistinctFrom')) {
      return false;
    }
    if (l$isNotDistinctFrom != lOther$isNotDistinctFrom) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$isNil = isNil;
    final l$eq = eq;
    final l$notEq = notEq;
    final l$$in = $in;
    final l$lessThan = lessThan;
    final l$greaterThan = greaterThan;
    final l$lessThanOrEqual = lessThanOrEqual;
    final l$greaterThanOrEqual = greaterThanOrEqual;
    final l$isDistinctFrom = isDistinctFrom;
    final l$isNotDistinctFrom = isNotDistinctFrom;
    return Object.hashAll([
      _$data.containsKey('isNil') ? l$isNil : const {},
      _$data.containsKey('eq') ? l$eq : const {},
      _$data.containsKey('notEq') ? l$notEq : const {},
      _$data.containsKey('in')
          ? l$$in == null
                ? null
                : Object.hashAll(l$$in.map((v) => v))
          : const {},
      _$data.containsKey('lessThan') ? l$lessThan : const {},
      _$data.containsKey('greaterThan') ? l$greaterThan : const {},
      _$data.containsKey('lessThanOrEqual') ? l$lessThanOrEqual : const {},
      _$data.containsKey('greaterThanOrEqual')
          ? l$greaterThanOrEqual
          : const {},
      _$data.containsKey('isDistinctFrom') ? l$isDistinctFrom : const {},
      _$data.containsKey('isNotDistinctFrom') ? l$isNotDistinctFrom : const {},
    ]);
  }
}

abstract class CopyWith_Input_DeviceTokenFilterUid<TRes> {
  factory CopyWith_Input_DeviceTokenFilterUid(
    Input_DeviceTokenFilterUid instance,
    TRes Function(Input_DeviceTokenFilterUid) then,
  ) = _CopyWithImpl_Input_DeviceTokenFilterUid;

  factory CopyWith_Input_DeviceTokenFilterUid.stub(TRes res) =
      _CopyWithStubImpl_Input_DeviceTokenFilterUid;

  TRes call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
  });
}

class _CopyWithImpl_Input_DeviceTokenFilterUid<TRes>
    implements CopyWith_Input_DeviceTokenFilterUid<TRes> {
  _CopyWithImpl_Input_DeviceTokenFilterUid(this._instance, this._then);

  final Input_DeviceTokenFilterUid _instance;

  final TRes Function(Input_DeviceTokenFilterUid) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? isNil = _undefined,
    Object? eq = _undefined,
    Object? notEq = _undefined,
    Object? $in = _undefined,
    Object? lessThan = _undefined,
    Object? greaterThan = _undefined,
    Object? lessThanOrEqual = _undefined,
    Object? greaterThanOrEqual = _undefined,
    Object? isDistinctFrom = _undefined,
    Object? isNotDistinctFrom = _undefined,
  }) => _then(
    Input_DeviceTokenFilterUid._({
      ..._instance._$data,
      if (isNil != _undefined) 'isNil': (isNil as bool?),
      if (eq != _undefined) 'eq': (eq as String?),
      if (notEq != _undefined) 'notEq': (notEq as String?),
      if ($in != _undefined) 'in': ($in as List<String>?),
      if (lessThan != _undefined) 'lessThan': (lessThan as String?),
      if (greaterThan != _undefined) 'greaterThan': (greaterThan as String?),
      if (lessThanOrEqual != _undefined)
        'lessThanOrEqual': (lessThanOrEqual as String?),
      if (greaterThanOrEqual != _undefined)
        'greaterThanOrEqual': (greaterThanOrEqual as String?),
      if (isDistinctFrom != _undefined)
        'isDistinctFrom': (isDistinctFrom as String?),
      if (isNotDistinctFrom != _undefined)
        'isNotDistinctFrom': (isNotDistinctFrom as String?),
    }),
  );
}

class _CopyWithStubImpl_Input_DeviceTokenFilterUid<TRes>
    implements CopyWith_Input_DeviceTokenFilterUid<TRes> {
  _CopyWithStubImpl_Input_DeviceTokenFilterUid(this._res);

  TRes _res;

  call({
    bool? isNil,
    String? eq,
    String? notEq,
    List<String>? $in,
    String? lessThan,
    String? greaterThan,
    String? lessThanOrEqual,
    String? greaterThanOrEqual,
    String? isDistinctFrom,
    String? isNotDistinctFrom,
  }) => _res;
}

class Input_DeviceTokenFilterInput {
  factory Input_DeviceTokenFilterInput({
    List<Input_DeviceTokenFilterInput>? and,
    List<Input_DeviceTokenFilterInput>? or,
    List<Input_DeviceTokenFilterInput>? not,
    Input_DeviceTokenFilterUid? uid,
    Input_DeviceTokenFilterToken? token,
    Input_DeviceTokenFilterCreatedAt? createdAt,
    Input_UserFilterInput? user,
  }) => Input_DeviceTokenFilterInput._({
    if (and != null) r'and': and,
    if (or != null) r'or': or,
    if (not != null) r'not': not,
    if (uid != null) r'uid': uid,
    if (token != null) r'token': token,
    if (createdAt != null) r'createdAt': createdAt,
    if (user != null) r'user': user,
  });

  Input_DeviceTokenFilterInput._(this._$data);

  factory Input_DeviceTokenFilterInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('and')) {
      final l$and = data['and'];
      result$data['and'] = (l$and as List<dynamic>?)
          ?.map(
            (e) => Input_DeviceTokenFilterInput.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('or')) {
      final l$or = data['or'];
      result$data['or'] = (l$or as List<dynamic>?)
          ?.map(
            (e) => Input_DeviceTokenFilterInput.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('not')) {
      final l$not = data['not'];
      result$data['not'] = (l$not as List<dynamic>?)
          ?.map(
            (e) => Input_DeviceTokenFilterInput.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList();
    }
    if (data.containsKey('uid')) {
      final l$uid = data['uid'];
      result$data['uid'] = l$uid == null
          ? null
          : Input_DeviceTokenFilterUid.fromJson(
              (l$uid as Map<String, dynamic>),
            );
    }
    if (data.containsKey('token')) {
      final l$token = data['token'];
      result$data['token'] = l$token == null
          ? null
          : Input_DeviceTokenFilterToken.fromJson(
              (l$token as Map<String, dynamic>),
            );
    }
    if (data.containsKey('createdAt')) {
      final l$createdAt = data['createdAt'];
      result$data['createdAt'] = l$createdAt == null
          ? null
          : Input_DeviceTokenFilterCreatedAt.fromJson(
              (l$createdAt as Map<String, dynamic>),
            );
    }
    if (data.containsKey('user')) {
      final l$user = data['user'];
      result$data['user'] = l$user == null
          ? null
          : Input_UserFilterInput.fromJson((l$user as Map<String, dynamic>));
    }
    return Input_DeviceTokenFilterInput._(result$data);
  }

  Map<String, dynamic> _$data;

  List<Input_DeviceTokenFilterInput>? get and =>
      (_$data['and'] as List<Input_DeviceTokenFilterInput>?);

  List<Input_DeviceTokenFilterInput>? get or =>
      (_$data['or'] as List<Input_DeviceTokenFilterInput>?);

  List<Input_DeviceTokenFilterInput>? get not =>
      (_$data['not'] as List<Input_DeviceTokenFilterInput>?);

  Input_DeviceTokenFilterUid? get uid =>
      (_$data['uid'] as Input_DeviceTokenFilterUid?);

  Input_DeviceTokenFilterToken? get token =>
      (_$data['token'] as Input_DeviceTokenFilterToken?);

  Input_DeviceTokenFilterCreatedAt? get createdAt =>
      (_$data['createdAt'] as Input_DeviceTokenFilterCreatedAt?);

  Input_UserFilterInput? get user => (_$data['user'] as Input_UserFilterInput?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('and')) {
      final l$and = and;
      result$data['and'] = l$and?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('or')) {
      final l$or = or;
      result$data['or'] = l$or?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('not')) {
      final l$not = not;
      result$data['not'] = l$not?.map((e) => e.toJson()).toList();
    }
    if (_$data.containsKey('uid')) {
      final l$uid = uid;
      result$data['uid'] = l$uid?.toJson();
    }
    if (_$data.containsKey('token')) {
      final l$token = token;
      result$data['token'] = l$token?.toJson();
    }
    if (_$data.containsKey('createdAt')) {
      final l$createdAt = createdAt;
      result$data['createdAt'] = l$createdAt?.toJson();
    }
    if (_$data.containsKey('user')) {
      final l$user = user;
      result$data['user'] = l$user?.toJson();
    }
    return result$data;
  }

  CopyWith_Input_DeviceTokenFilterInput<Input_DeviceTokenFilterInput>
  get copyWith => CopyWith_Input_DeviceTokenFilterInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DeviceTokenFilterInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$and = and;
    final lOther$and = other.and;
    if (_$data.containsKey('and') != other._$data.containsKey('and')) {
      return false;
    }
    if (l$and != null && lOther$and != null) {
      if (l$and.length != lOther$and.length) {
        return false;
      }
      for (int i = 0; i < l$and.length; i++) {
        final l$and$entry = l$and[i];
        final lOther$and$entry = lOther$and[i];
        if (l$and$entry != lOther$and$entry) {
          return false;
        }
      }
    } else if (l$and != lOther$and) {
      return false;
    }
    final l$or = or;
    final lOther$or = other.or;
    if (_$data.containsKey('or') != other._$data.containsKey('or')) {
      return false;
    }
    if (l$or != null && lOther$or != null) {
      if (l$or.length != lOther$or.length) {
        return false;
      }
      for (int i = 0; i < l$or.length; i++) {
        final l$or$entry = l$or[i];
        final lOther$or$entry = lOther$or[i];
        if (l$or$entry != lOther$or$entry) {
          return false;
        }
      }
    } else if (l$or != lOther$or) {
      return false;
    }
    final l$not = not;
    final lOther$not = other.not;
    if (_$data.containsKey('not') != other._$data.containsKey('not')) {
      return false;
    }
    if (l$not != null && lOther$not != null) {
      if (l$not.length != lOther$not.length) {
        return false;
      }
      for (int i = 0; i < l$not.length; i++) {
        final l$not$entry = l$not[i];
        final lOther$not$entry = lOther$not[i];
        if (l$not$entry != lOther$not$entry) {
          return false;
        }
      }
    } else if (l$not != lOther$not) {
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
    final l$token = token;
    final lOther$token = other.token;
    if (_$data.containsKey('token') != other._$data.containsKey('token')) {
      return false;
    }
    if (l$token != lOther$token) {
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
    final l$and = and;
    final l$or = or;
    final l$not = not;
    final l$uid = uid;
    final l$token = token;
    final l$createdAt = createdAt;
    final l$user = user;
    return Object.hashAll([
      _$data.containsKey('and')
          ? l$and == null
                ? null
                : Object.hashAll(l$and.map((v) => v))
          : const {},
      _$data.containsKey('or')
          ? l$or == null
                ? null
                : Object.hashAll(l$or.map((v) => v))
          : const {},
      _$data.containsKey('not')
          ? l$not == null
                ? null
                : Object.hashAll(l$not.map((v) => v))
          : const {},
      _$data.containsKey('uid') ? l$uid : const {},
      _$data.containsKey('token') ? l$token : const {},
      _$data.containsKey('createdAt') ? l$createdAt : const {},
      _$data.containsKey('user') ? l$user : const {},
    ]);
  }
}

abstract class CopyWith_Input_DeviceTokenFilterInput<TRes> {
  factory CopyWith_Input_DeviceTokenFilterInput(
    Input_DeviceTokenFilterInput instance,
    TRes Function(Input_DeviceTokenFilterInput) then,
  ) = _CopyWithImpl_Input_DeviceTokenFilterInput;

  factory CopyWith_Input_DeviceTokenFilterInput.stub(TRes res) =
      _CopyWithStubImpl_Input_DeviceTokenFilterInput;

  TRes call({
    List<Input_DeviceTokenFilterInput>? and,
    List<Input_DeviceTokenFilterInput>? or,
    List<Input_DeviceTokenFilterInput>? not,
    Input_DeviceTokenFilterUid? uid,
    Input_DeviceTokenFilterToken? token,
    Input_DeviceTokenFilterCreatedAt? createdAt,
    Input_UserFilterInput? user,
  });
  TRes and(
    Iterable<Input_DeviceTokenFilterInput>? Function(
      Iterable<
        CopyWith_Input_DeviceTokenFilterInput<Input_DeviceTokenFilterInput>
      >?,
    )
    _fn,
  );
  TRes or(
    Iterable<Input_DeviceTokenFilterInput>? Function(
      Iterable<
        CopyWith_Input_DeviceTokenFilterInput<Input_DeviceTokenFilterInput>
      >?,
    )
    _fn,
  );
  TRes not(
    Iterable<Input_DeviceTokenFilterInput>? Function(
      Iterable<
        CopyWith_Input_DeviceTokenFilterInput<Input_DeviceTokenFilterInput>
      >?,
    )
    _fn,
  );
  CopyWith_Input_DeviceTokenFilterUid<TRes> get uid;
  CopyWith_Input_DeviceTokenFilterToken<TRes> get token;
  CopyWith_Input_DeviceTokenFilterCreatedAt<TRes> get createdAt;
  CopyWith_Input_UserFilterInput<TRes> get user;
}

class _CopyWithImpl_Input_DeviceTokenFilterInput<TRes>
    implements CopyWith_Input_DeviceTokenFilterInput<TRes> {
  _CopyWithImpl_Input_DeviceTokenFilterInput(this._instance, this._then);

  final Input_DeviceTokenFilterInput _instance;

  final TRes Function(Input_DeviceTokenFilterInput) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? and = _undefined,
    Object? or = _undefined,
    Object? not = _undefined,
    Object? uid = _undefined,
    Object? token = _undefined,
    Object? createdAt = _undefined,
    Object? user = _undefined,
  }) => _then(
    Input_DeviceTokenFilterInput._({
      ..._instance._$data,
      if (and != _undefined)
        'and': (and as List<Input_DeviceTokenFilterInput>?),
      if (or != _undefined) 'or': (or as List<Input_DeviceTokenFilterInput>?),
      if (not != _undefined)
        'not': (not as List<Input_DeviceTokenFilterInput>?),
      if (uid != _undefined) 'uid': (uid as Input_DeviceTokenFilterUid?),
      if (token != _undefined)
        'token': (token as Input_DeviceTokenFilterToken?),
      if (createdAt != _undefined)
        'createdAt': (createdAt as Input_DeviceTokenFilterCreatedAt?),
      if (user != _undefined) 'user': (user as Input_UserFilterInput?),
    }),
  );

  TRes and(
    Iterable<Input_DeviceTokenFilterInput>? Function(
      Iterable<
        CopyWith_Input_DeviceTokenFilterInput<Input_DeviceTokenFilterInput>
      >?,
    )
    _fn,
  ) => call(
    and: _fn(
      _instance.and?.map(
        (e) => CopyWith_Input_DeviceTokenFilterInput(e, (i) => i),
      ),
    )?.toList(),
  );

  TRes or(
    Iterable<Input_DeviceTokenFilterInput>? Function(
      Iterable<
        CopyWith_Input_DeviceTokenFilterInput<Input_DeviceTokenFilterInput>
      >?,
    )
    _fn,
  ) => call(
    or: _fn(
      _instance.or?.map(
        (e) => CopyWith_Input_DeviceTokenFilterInput(e, (i) => i),
      ),
    )?.toList(),
  );

  TRes not(
    Iterable<Input_DeviceTokenFilterInput>? Function(
      Iterable<
        CopyWith_Input_DeviceTokenFilterInput<Input_DeviceTokenFilterInput>
      >?,
    )
    _fn,
  ) => call(
    not: _fn(
      _instance.not?.map(
        (e) => CopyWith_Input_DeviceTokenFilterInput(e, (i) => i),
      ),
    )?.toList(),
  );

  CopyWith_Input_DeviceTokenFilterUid<TRes> get uid {
    final local$uid = _instance.uid;
    return local$uid == null
        ? CopyWith_Input_DeviceTokenFilterUid.stub(_then(_instance))
        : CopyWith_Input_DeviceTokenFilterUid(local$uid, (e) => call(uid: e));
  }

  CopyWith_Input_DeviceTokenFilterToken<TRes> get token {
    final local$token = _instance.token;
    return local$token == null
        ? CopyWith_Input_DeviceTokenFilterToken.stub(_then(_instance))
        : CopyWith_Input_DeviceTokenFilterToken(
            local$token,
            (e) => call(token: e),
          );
  }

  CopyWith_Input_DeviceTokenFilterCreatedAt<TRes> get createdAt {
    final local$createdAt = _instance.createdAt;
    return local$createdAt == null
        ? CopyWith_Input_DeviceTokenFilterCreatedAt.stub(_then(_instance))
        : CopyWith_Input_DeviceTokenFilterCreatedAt(
            local$createdAt,
            (e) => call(createdAt: e),
          );
  }

  CopyWith_Input_UserFilterInput<TRes> get user {
    final local$user = _instance.user;
    return local$user == null
        ? CopyWith_Input_UserFilterInput.stub(_then(_instance))
        : CopyWith_Input_UserFilterInput(local$user, (e) => call(user: e));
  }
}

class _CopyWithStubImpl_Input_DeviceTokenFilterInput<TRes>
    implements CopyWith_Input_DeviceTokenFilterInput<TRes> {
  _CopyWithStubImpl_Input_DeviceTokenFilterInput(this._res);

  TRes _res;

  call({
    List<Input_DeviceTokenFilterInput>? and,
    List<Input_DeviceTokenFilterInput>? or,
    List<Input_DeviceTokenFilterInput>? not,
    Input_DeviceTokenFilterUid? uid,
    Input_DeviceTokenFilterToken? token,
    Input_DeviceTokenFilterCreatedAt? createdAt,
    Input_UserFilterInput? user,
  }) => _res;

  and(_fn) => _res;

  or(_fn) => _res;

  not(_fn) => _res;

  CopyWith_Input_DeviceTokenFilterUid<TRes> get uid =>
      CopyWith_Input_DeviceTokenFilterUid.stub(_res);

  CopyWith_Input_DeviceTokenFilterToken<TRes> get token =>
      CopyWith_Input_DeviceTokenFilterToken.stub(_res);

  CopyWith_Input_DeviceTokenFilterCreatedAt<TRes> get createdAt =>
      CopyWith_Input_DeviceTokenFilterCreatedAt.stub(_res);

  CopyWith_Input_UserFilterInput<TRes> get user =>
      CopyWith_Input_UserFilterInput.stub(_res);
}

class Input_DeviceTokenSortInput {
  factory Input_DeviceTokenSortInput({
    Enum_SortOrder? order,
    required Enum_DeviceTokenSortField field,
  }) => Input_DeviceTokenSortInput._({
    if (order != null) r'order': order,
    r'field': field,
  });

  Input_DeviceTokenSortInput._(this._$data);

  factory Input_DeviceTokenSortInput.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('order')) {
      final l$order = data['order'];
      result$data['order'] = l$order == null
          ? null
          : fromJson_Enum_SortOrder((l$order as String));
    }
    final l$field = data['field'];
    result$data['field'] = fromJson_Enum_DeviceTokenSortField(
      (l$field as String),
    );
    return Input_DeviceTokenSortInput._(result$data);
  }

  Map<String, dynamic> _$data;

  Enum_SortOrder? get order => (_$data['order'] as Enum_SortOrder?);

  Enum_DeviceTokenSortField get field =>
      (_$data['field'] as Enum_DeviceTokenSortField);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('order')) {
      final l$order = order;
      result$data['order'] = l$order == null
          ? null
          : toJson_Enum_SortOrder(l$order);
    }
    final l$field = field;
    result$data['field'] = toJson_Enum_DeviceTokenSortField(l$field);
    return result$data;
  }

  CopyWith_Input_DeviceTokenSortInput<Input_DeviceTokenSortInput>
  get copyWith => CopyWith_Input_DeviceTokenSortInput(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Input_DeviceTokenSortInput ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$order = order;
    final lOther$order = other.order;
    if (_$data.containsKey('order') != other._$data.containsKey('order')) {
      return false;
    }
    if (l$order != lOther$order) {
      return false;
    }
    final l$field = field;
    final lOther$field = other.field;
    if (l$field != lOther$field) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$order = order;
    final l$field = field;
    return Object.hashAll([
      _$data.containsKey('order') ? l$order : const {},
      l$field,
    ]);
  }
}
