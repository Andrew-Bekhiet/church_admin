import 'dart:math';

import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';

class GQLParser {
  const GQLParser();

  List<T> parseList<T>(Json data, T Function(Json) mapper, {String? dataKey}) =>
      _rowsOf(data, dataKey)?.map((o) => mapper(castMapToJson(o))).toList() ??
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

  Json castMapToJson(Map data) {
    return data.cast<String, Object?>();
  }

  int? countParser(Json d) =>
      d.values.singleOrNull?['aggregate']?['count'] as int?;

  T? parseSingleOrNull<T>(Json data, ParserFn<T?> fromJson, [String? key]) {
    final value = key != null
        ? data[key] as Map?
        : data.values.whereType<Map?>().singleOrNull;
    if (value == null) return null;

    return fromJson(value.cast<String, Object?>());
  }

  T parseSingle<T>(Json data, ParserFn<T> fromJson, [String? key]) {
    final value = key != null
        ? data[key] as Map
        : data.values.whereType<Map>().single;

    return fromJson(value.cast<String, Object?>());
  }

  List? _rowsOf(Json data, String? key) => key != null
      ? data[key] as List?
      : data.values.whereType<List?>().singleOrNull;
}

typedef ParserFn<T> = T Function(Map<String, dynamic> data);
