import 'dart:math';

import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:collection/collection.dart';

class GQLParser {
  const GQLParser();

  List<T> parseList<T>(Json data, T Function(Json) mapper, {String? dataKey}) =>
      _rowsOf(
        data,
        dataKey,
      )?.map((o) => mapper(castMapToJson(o as Map))).toList() ??
      [];

  PaginatableStreamResponse<T> parsePage<T>(
    Json data,
    T Function(Json) mapper, {
    required int pageSize,
    String? dataKey,
  }) {
    final items = parseList(data, mapper, dataKey: dataKey);

    return PaginatableStreamResponse<T>(
      data: items.sublist(0, min(items.length, pageSize)),
      cursor: items.elementAtOrNull(pageSize),
    );
  }

  Json castMapToJson(Map<Object?, Object?> data) {
    return data.cast<String, Object?>();
  }

  int? countParser(Json d) {
    final result = d.values.singleOrNull as Map?;

    return (result?['aggregate'] as Map?)?['count'] as int?;
  }

  T? parseSingleOrNull<T>(Json data, ParserFn<T?> fromJson, [String? key]) {
    final value = key != null
        ? data[key] as Map?
        : data.values.whereType<Map<Object?, Object?>?>().singleOrNull;
    if (value == null) return null;

    return fromJson(value.cast<String, Object?>());
  }

  T parseSingle<T>(Json data, ParserFn<T> fromJson, [String? key]) {
    final value = key != null
        ? data[key] as Map
        : data.values.whereType<Map<Object?, Object?>>().single;

    return fromJson(value.cast<String, Object?>());
  }

  List<dynamic>? _rowsOf(Json data, String? key) => key != null
      ? data[key] as List?
      : data.values.whereType<List<dynamic>?>().singleOrNull;
}

typedef ParserFn<T> = T Function(Map<String, dynamic> data);
