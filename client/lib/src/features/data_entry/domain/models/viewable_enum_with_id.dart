import 'dart:ui';

import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/features/data_entry/domain/models/labeled_enum.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:flutter/foundation.dart';

class ViewableEnumWithID<T extends LabeledEnum> implements ViewableWithID {
  static PaginatableStream<ViewableEnumWithID<T>, String?>
  createPaginatableStream<T extends LabeledEnum>(
    List<T> values,
    Stream<String?> search,
  ) {
    return PaginatableStream(
      parametersStream: search,
      factory: (r) {
        final data = values
            .map(ViewableEnumWithID.wrap)
            .where((p) => p.name.contains(r.param ?? ''))
            .toList(growable: false);

        return Stream.value(
          PaginatableStreamResponse(
            data: data,
            totalCount: data.length,
          ),
        );
      },
    );
  }

  final T enumValue;

  @override
  String get id => enumValue.name;

  @override
  String get name => enumValue.label;

  @override
  Color? get color => null;

  const ViewableEnumWithID.wrap(this.enumValue);

  @override
  Future<String?> getSecondLine() => SynchronousFuture(null);
}
