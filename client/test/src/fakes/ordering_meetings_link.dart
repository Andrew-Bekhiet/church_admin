import 'package:church_admin/src/core/graphql/scalars/date.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/to_json.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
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
  final Map<String, List<DateTime>> heldDaysByMeetingId;

  OrderingMeetingsLink({
    this.meetings = const [],
    this.rosterRows = const [],
    this.heldDaysByMeetingId = const {},
  });

  @override
  Stream<Response> request(Request request, [NextLink? forward]) {
    return Stream.value(
      Response(
        data: GraphQLResponseProjector(request.operation.document).respond({
          'historyMeetings': _sortRowsByClauses(
            [
              for (final meeting in meetings)
                {
                  ..._buildMeetingResponseRow(meeting),
                  'days': [
                    for (final day
                        in heldDaysByMeetingId[meeting.id] ?? const [])
                      {
                        '__typename': 'HistoryMeetingDays',
                        'day': dateToString(day),
                      },
                  ],
                },
            ],
            _readOrderByClauses(['historyMeetings'], request),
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
                'meetings': _sortRowsByClauses([
                  for (final meeting in meetings)
                    _buildMeetingResponseRow(meeting),
                ], _readOrderByClauses([ownerByPk, 'meetings'], request)),
                'adminUsers': <Json>[],
              },
          'historyMeetingRoster': _sortRowsByClauses(
            [
              for (final (:personId, :meeting, :asServant) in rosterRows)
                {
                  '__typename': 'HistoryMeetingRoster',
                  'personId': personId,
                  'asServant': asServant,
                  'meetingId': meeting.id,
                  'meeting': _buildMeetingResponseRow(meeting),
                  'attendanceHistory': <Json>[],
                },
            ],
            _readOrderByClauses(['historyMeetingRoster'], request),
          ),
        }),
        response: const {},
      ),
    );
  }

  List<Object?> _readOrderByClauses(List<String> fieldPath, Request request) {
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
        _resolveValue(value, request.variables)! as List<Object?>,
      null => const [],
    };
  }

  Object? _resolveValue(ValueNode value, Json variables) => switch (value) {
    VariableNode(:final name) => variables[name.value],
    ListValueNode(:final values) => [
      for (final value in values) _resolveValue(value, variables),
    ],
    ObjectValueNode(:final fields) => {
      for (final ObjectFieldNode(:name, :value) in fields)
        name.value: _resolveValue(value, variables),
    },
    EnumValueNode(:final name) => name.value,
    _ => throw UnsupportedError('$value in an orderBy'),
  };

  Json _buildMeetingResponseRow(Meeting meeting) => {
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

  List<Json> _sortRowsByClauses(List<Json> rows, List<Object?> orderBy) =>
      rows.sorted(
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
        _toComparableSortKey(aValue).compareTo(_toComparableSortKey(bValue)) *
            (isAscending ? 1 : -1),
    };
  }

  Comparable<Object> _toComparableSortKey(Object? value) => switch (value) {
    true => 1 as Comparable<Object>,
    false => 0 as Comparable<Object>,
    _ => value! as Comparable<Object>,
  };
}
