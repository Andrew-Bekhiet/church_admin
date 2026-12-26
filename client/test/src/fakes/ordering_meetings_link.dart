import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:gql/ast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import '../core/services/database/graphql_response_projector.dart';

typedef OrderingMeetingsRosterRow = ({
  String personId,
  Meeting meeting,
  bool asServant,
});

class OrderingMeetingsLink extends Link {
  final List<Meeting> meetings;
  final List<OrderingMeetingsRosterRow> rosterRows;

  OrderingMeetingsLink({
    this.meetings = const [],
    this.rosterRows = const [],
  });

  @override
  Stream<Response> request(Request request, [NextLink? forward]) {
    return Stream.value(
      Response(
        data: GraphQLResponseProjector(request.operation.document).respond({
          'historyMeetings': _ordered(
            [
              for (final meeting in meetings)
                {..._rowOf(meeting), 'days': <Json>[]},
            ],
            _orderByOf(['historyMeetings'], request),
          ),
          for (final (operationName, ownerByPk, owner) in [
            ('watchService', 'servicesByPk', meetings.firstOrNull?.service),
            ('watchGroup', 'groupsByPk', meetings.firstOrNull?.group),
          ])
            if (owner case final ToJson owner?
                when request.operation.operationName == operationName)
              ownerByPk: {
                ...owner.toJson(),
                'userCanEdit': false,
                'meetings': _ordered([
                  for (final meeting in meetings) _rowOf(meeting),
                ], _orderByOf([ownerByPk, 'meetings'], request)),
                'adminUsers': <Json>[],
              },
          'historyMeetingRoster': _ordered(
            [
              for (final (:personId, :meeting, :asServant) in rosterRows)
                {
                  '__typename': 'HistoryMeetingRoster',
                  'personId': personId,
                  'asServant': asServant,
                  'meetingId': meeting.id,
                  'meeting': _rowOf(meeting),
                  'attendanceHistory': <Json>[],
                },
            ],
            _orderByOf(['historyMeetingRoster'], request),
          ),
        }),
        response: const {},
      ),
    );
  }

  List<Object?> _orderByOf(List<String> fieldPath, Request request) {
    SelectionSetNode? selectionSet = request.operation.document.definitions
        .whereType<OperationDefinitionNode>()
        .single
        .selectionSet;
    FieldNode? field;
    for (final fieldName in fieldPath) {
      field = selectionSet?.selections.whereType<FieldNode>().firstWhereOrNull(
        (field) => field.name.value == fieldName,
      );
      selectionSet = field?.selectionSet;
    }
    final orderBy = field?.arguments.firstWhereOrNull(
      (argument) => argument.name.value == 'orderBy',
    );

    return switch (orderBy) {
      ArgumentNode(:final value) =>
        _resolved(value, request.variables)! as List<Object?>,
      null => const [],
    };
  }

  Object? _resolved(ValueNode value, Json variables) => switch (value) {
    VariableNode(:final name) => variables[name.value],
    ListValueNode(:final values) => [
      for (final value in values) _resolved(value, variables),
    ],
    ObjectValueNode(:final fields) => {
      for (final ObjectFieldNode(:name, :value) in fields)
        name.value: _resolved(value, variables),
    },
    EnumValueNode(:final name) => name.value,
    _ => throw UnsupportedError('$value in an orderBy'),
  };

  Json _rowOf(Meeting meeting) => {
    ...meeting.toJson(),
    '__typename': 'HistoryMeetings',
    if (meeting.service case final service?)
      'service': {
        ...service.toJson(),
        '__typename': 'Services',
        'userCanEdit': false,
      },
    if (meeting.group case final group?)
      'group': {
        ...group.toJson(),
        '__typename': 'Groups',
        'userCanEdit': false,
      },
  };

  List<Json> _ordered(List<Json> rows, List<Object?> orderBy) => rows.sorted(
    (a, b) => [
      for (final clause in orderBy) _compareBy(clause! as Map, a, b),
    ].firstWhere((order) => order != 0, orElse: () => 0),
  );

  int _compareBy(Map clause, Map? a, Map? b) {
    final MapEntry(key: field, value: direction) = clause.entries.single;
    final aValue = a?[field];
    final bValue = b?[field];

    if (direction is Map) {
      return _compareBy(direction, aValue as Map?, bValue as Map?);
    }

    final isAscending = (direction as String).startsWith('ASC');
    final areNullsFirst = switch (direction) {
      'ASC' => false,
      'DESC' => true,
      _ => direction.endsWith('NULLS_FIRST'),
    };

    return switch ((aValue, bValue)) {
      (null, null) => 0,
      (null, _) => areNullsFirst ? -1 : 1,
      (_, null) => areNullsFirst ? 1 : -1,
      (final aValue, final bValue) =>
        _comparable(aValue).compareTo(_comparable(bValue)) *
            (isAscending ? 1 : -1),
    };
  }

  Comparable<Object> _comparable(Object? value) => switch (value) {
    true => 1 as Comparable<Object>,
    false => 0 as Comparable<Object>,
    _ => value! as Comparable<Object>,
  };
}
