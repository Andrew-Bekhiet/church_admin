import '../../metadata/study_years/__generated__/fragments.gql.dart';

import 'package:church_admin/src/core/graphql/scalars/date.dart';
import 'package:church_admin/src/core/graphql/scalars/uuid.dart';
import 'package:gql/ast.dart';

class Variables_Query_attendeeDemographicDays {
  factory Variables_Query_attendeeDemographicDays({
    required UuidValue meetingId,
  }) => Variables_Query_attendeeDemographicDays._({r'meetingId': meetingId});

  Variables_Query_attendeeDemographicDays._(this._$data);

  factory Variables_Query_attendeeDemographicDays.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$meetingId = data['meetingId'];
    result$data['meetingId'] = stringToUuid(l$meetingId);
    return Variables_Query_attendeeDemographicDays._(result$data);
  }

  Map<String, dynamic> _$data;

  UuidValue get meetingId => (_$data['meetingId'] as UuidValue);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$meetingId = meetingId;
    result$data['meetingId'] = uuidToString(l$meetingId);
    return result$data;
  }

  CopyWith_Variables_Query_attendeeDemographicDays<
    Variables_Query_attendeeDemographicDays
  >
  get copyWith =>
      CopyWith_Variables_Query_attendeeDemographicDays(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables_Query_attendeeDemographicDays ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$meetingId = meetingId;
    final lOther$meetingId = other.meetingId;
    if (l$meetingId != lOther$meetingId) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$meetingId = meetingId;
    return Object.hashAll([l$meetingId]);
  }
}

abstract class CopyWith_Variables_Query_attendeeDemographicDays<TRes> {
  factory CopyWith_Variables_Query_attendeeDemographicDays(
    Variables_Query_attendeeDemographicDays instance,
    TRes Function(Variables_Query_attendeeDemographicDays) then,
  ) = _CopyWithImpl_Variables_Query_attendeeDemographicDays;

  factory CopyWith_Variables_Query_attendeeDemographicDays.stub(TRes res) =
      _CopyWithStubImpl_Variables_Query_attendeeDemographicDays;

  TRes call({UuidValue? meetingId});
}

class _CopyWithImpl_Variables_Query_attendeeDemographicDays<TRes>
    implements CopyWith_Variables_Query_attendeeDemographicDays<TRes> {
  _CopyWithImpl_Variables_Query_attendeeDemographicDays(
    this._instance,
    this._then,
  );

  final Variables_Query_attendeeDemographicDays _instance;

  final TRes Function(Variables_Query_attendeeDemographicDays) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? meetingId = _undefined}) => _then(
    Variables_Query_attendeeDemographicDays._({
      ..._instance._$data,
      if (meetingId != _undefined && meetingId != null)
        'meetingId': (meetingId as UuidValue),
    }),
  );
}

class _CopyWithStubImpl_Variables_Query_attendeeDemographicDays<TRes>
    implements CopyWith_Variables_Query_attendeeDemographicDays<TRes> {
  _CopyWithStubImpl_Variables_Query_attendeeDemographicDays(this._res);

  TRes _res;

  call({UuidValue? meetingId}) => _res;
}

class Query_attendeeDemographicDays {
  Query_attendeeDemographicDays({required this.historyMeetingDays});

  factory Query_attendeeDemographicDays.fromJson(Map<String, dynamic> json) {
    final l$historyMeetingDays = json['historyMeetingDays'];
    return Query_attendeeDemographicDays(
      historyMeetingDays: (l$historyMeetingDays as List<dynamic>)
          .map(
            (e) => Query_attendeeDemographicDays_historyMeetingDays.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
    );
  }

  final List<Query_attendeeDemographicDays_historyMeetingDays>
  historyMeetingDays;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$historyMeetingDays = historyMeetingDays;
    _resultData['historyMeetingDays'] = l$historyMeetingDays
        .map((e) => e.toJson())
        .toList();
    return _resultData;
  }

  @override
  int get hashCode {
    final l$historyMeetingDays = historyMeetingDays;
    return Object.hashAll([Object.hashAll(l$historyMeetingDays.map((v) => v))]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query_attendeeDemographicDays ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$historyMeetingDays = historyMeetingDays;
    final lOther$historyMeetingDays = other.historyMeetingDays;
    if (l$historyMeetingDays.length != lOther$historyMeetingDays.length) {
      return false;
    }
    for (int i = 0; i < l$historyMeetingDays.length; i++) {
      final l$historyMeetingDays$entry = l$historyMeetingDays[i];
      final lOther$historyMeetingDays$entry = lOther$historyMeetingDays[i];
      if (l$historyMeetingDays$entry != lOther$historyMeetingDays$entry) {
        return false;
      }
    }
    return true;
  }
}

extension UtilityExtension_Query_attendeeDemographicDays
    on Query_attendeeDemographicDays {
  CopyWith_Query_attendeeDemographicDays<Query_attendeeDemographicDays>
  get copyWith => CopyWith_Query_attendeeDemographicDays(this, (i) => i);
}

abstract class CopyWith_Query_attendeeDemographicDays<TRes> {
  factory CopyWith_Query_attendeeDemographicDays(
    Query_attendeeDemographicDays instance,
    TRes Function(Query_attendeeDemographicDays) then,
  ) = _CopyWithImpl_Query_attendeeDemographicDays;

  factory CopyWith_Query_attendeeDemographicDays.stub(TRes res) =
      _CopyWithStubImpl_Query_attendeeDemographicDays;

  TRes call({
    List<Query_attendeeDemographicDays_historyMeetingDays>? historyMeetingDays,
  });
  TRes historyMeetingDays(
    Iterable<Query_attendeeDemographicDays_historyMeetingDays> Function(
      Iterable<
        CopyWith_Query_attendeeDemographicDays_historyMeetingDays<
          Query_attendeeDemographicDays_historyMeetingDays
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl_Query_attendeeDemographicDays<TRes>
    implements CopyWith_Query_attendeeDemographicDays<TRes> {
  _CopyWithImpl_Query_attendeeDemographicDays(this._instance, this._then);

  final Query_attendeeDemographicDays _instance;

  final TRes Function(Query_attendeeDemographicDays) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? historyMeetingDays = _undefined}) => _then(
    Query_attendeeDemographicDays(
      historyMeetingDays:
          historyMeetingDays == _undefined || historyMeetingDays == null
          ? _instance.historyMeetingDays
          : (historyMeetingDays
                as List<Query_attendeeDemographicDays_historyMeetingDays>),
    ),
  );

  TRes historyMeetingDays(
    Iterable<Query_attendeeDemographicDays_historyMeetingDays> Function(
      Iterable<
        CopyWith_Query_attendeeDemographicDays_historyMeetingDays<
          Query_attendeeDemographicDays_historyMeetingDays
        >
      >,
    )
    _fn,
  ) => call(
    historyMeetingDays: _fn(
      _instance.historyMeetingDays.map(
        (e) => CopyWith_Query_attendeeDemographicDays_historyMeetingDays(
          e,
          (i) => i,
        ),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl_Query_attendeeDemographicDays<TRes>
    implements CopyWith_Query_attendeeDemographicDays<TRes> {
  _CopyWithStubImpl_Query_attendeeDemographicDays(this._res);

  TRes _res;

  call({
    List<Query_attendeeDemographicDays_historyMeetingDays>? historyMeetingDays,
  }) => _res;

  historyMeetingDays(_fn) => _res;
}

const documentNodeQueryattendeeDemographicDays = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'attendeeDemographicDays'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'meetingId')),
          type: NamedTypeNode(name: NameNode(value: 'uuid'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'historyMeetingDays'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'where'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'meetingId'),
                      value: ObjectValueNode(
                        fields: [
                          ObjectFieldNode(
                            name: NameNode(value: '_eq'),
                            value: VariableNode(
                              name: NameNode(value: 'meetingId'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'personsCount'),
                      value: ObjectValueNode(
                        fields: [
                          ObjectFieldNode(
                            name: NameNode(value: '_gt'),
                            value: IntValueNode(value: '0'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ArgumentNode(
                name: NameNode(value: 'orderBy'),
                value: ListValueNode(
                  values: [
                    ObjectValueNode(
                      fields: [
                        ObjectFieldNode(
                          name: NameNode(value: 'day'),
                          value: EnumValueNode(name: NameNode(value: 'ASC')),
                        ),
                      ],
                    ),
                    ObjectValueNode(
                      fields: [
                        ObjectFieldNode(
                          name: NameNode(value: 'studyYearId'),
                          value: EnumValueNode(name: NameNode(value: 'ASC')),
                        ),
                      ],
                    ),
                    ObjectValueNode(
                      fields: [
                        ObjectFieldNode(
                          name: NameNode(value: 'gender'),
                          value: EnumValueNode(name: NameNode(value: 'ASC')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'day'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'studyYear'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'StudyYear'),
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
                  name: NameNode(value: 'gender'),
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
    fragmentDefinitionStudyYear,
  ],
);

class Query_attendeeDemographicDays_historyMeetingDays {
  Query_attendeeDemographicDays_historyMeetingDays({
    this.day,
    this.studyYear,
    this.gender,
    this.$__typename = 'HistoryMeetingDays',
  });

  factory Query_attendeeDemographicDays_historyMeetingDays.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$day = json['day'];
    final l$studyYear = json['studyYear'];
    final l$gender = json['gender'];
    final l$$__typename = json['__typename'];
    return Query_attendeeDemographicDays_historyMeetingDays(
      day: l$day == null ? null : dateFromString(l$day),
      studyYear: l$studyYear == null
          ? null
          : Fragment_StudyYear.fromJson((l$studyYear as Map<String, dynamic>)),
      gender: (l$gender as bool?),
      $__typename: (l$$__typename as String),
    );
  }

  final DateTime? day;

  final Fragment_StudyYear? studyYear;

  final bool? gender;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$day = day;
    _resultData['day'] = l$day == null ? null : dateToString(l$day);
    final l$studyYear = studyYear;
    _resultData['studyYear'] = l$studyYear?.toJson();
    final l$gender = gender;
    _resultData['gender'] = l$gender;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$day = day;
    final l$studyYear = studyYear;
    final l$gender = gender;
    final l$$__typename = $__typename;
    return Object.hashAll([l$day, l$studyYear, l$gender, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query_attendeeDemographicDays_historyMeetingDays ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$day = day;
    final lOther$day = other.day;
    if (l$day != lOther$day) {
      return false;
    }
    final l$studyYear = studyYear;
    final lOther$studyYear = other.studyYear;
    if (l$studyYear != lOther$studyYear) {
      return false;
    }
    final l$gender = gender;
    final lOther$gender = other.gender;
    if (l$gender != lOther$gender) {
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

extension UtilityExtension_Query_attendeeDemographicDays_historyMeetingDays
    on Query_attendeeDemographicDays_historyMeetingDays {
  CopyWith_Query_attendeeDemographicDays_historyMeetingDays<
    Query_attendeeDemographicDays_historyMeetingDays
  >
  get copyWith =>
      CopyWith_Query_attendeeDemographicDays_historyMeetingDays(this, (i) => i);
}

abstract class CopyWith_Query_attendeeDemographicDays_historyMeetingDays<TRes> {
  factory CopyWith_Query_attendeeDemographicDays_historyMeetingDays(
    Query_attendeeDemographicDays_historyMeetingDays instance,
    TRes Function(Query_attendeeDemographicDays_historyMeetingDays) then,
  ) = _CopyWithImpl_Query_attendeeDemographicDays_historyMeetingDays;

  factory CopyWith_Query_attendeeDemographicDays_historyMeetingDays.stub(
    TRes res,
  ) = _CopyWithStubImpl_Query_attendeeDemographicDays_historyMeetingDays;

  TRes call({
    DateTime? day,
    Fragment_StudyYear? studyYear,
    bool? gender,
    String? $__typename,
  });
  CopyWith_Fragment_StudyYear<TRes> get studyYear;
}

class _CopyWithImpl_Query_attendeeDemographicDays_historyMeetingDays<TRes>
    implements CopyWith_Query_attendeeDemographicDays_historyMeetingDays<TRes> {
  _CopyWithImpl_Query_attendeeDemographicDays_historyMeetingDays(
    this._instance,
    this._then,
  );

  final Query_attendeeDemographicDays_historyMeetingDays _instance;

  final TRes Function(Query_attendeeDemographicDays_historyMeetingDays) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? day = _undefined,
    Object? studyYear = _undefined,
    Object? gender = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query_attendeeDemographicDays_historyMeetingDays(
      day: day == _undefined ? _instance.day : (day as DateTime?),
      studyYear: studyYear == _undefined
          ? _instance.studyYear
          : (studyYear as Fragment_StudyYear?),
      gender: gender == _undefined ? _instance.gender : (gender as bool?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith_Fragment_StudyYear<TRes> get studyYear {
    final local$studyYear = _instance.studyYear;
    return local$studyYear == null
        ? CopyWith_Fragment_StudyYear.stub(_then(_instance))
        : CopyWith_Fragment_StudyYear(
            local$studyYear,
            (e) => call(studyYear: e),
          );
  }
}

class _CopyWithStubImpl_Query_attendeeDemographicDays_historyMeetingDays<TRes>
    implements CopyWith_Query_attendeeDemographicDays_historyMeetingDays<TRes> {
  _CopyWithStubImpl_Query_attendeeDemographicDays_historyMeetingDays(this._res);

  TRes _res;

  call({
    DateTime? day,
    Fragment_StudyYear? studyYear,
    bool? gender,
    String? $__typename,
  }) => _res;

  CopyWith_Fragment_StudyYear<TRes> get studyYear =>
      CopyWith_Fragment_StudyYear.stub(_res);
}
