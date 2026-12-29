import 'dart:async';

import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families_dao.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_object_writes.dart';

class InMemoryFamiliesDAO extends Fake
    with FakeObjectWrites<Family>
    implements FamiliesDAO {
  final savedFamilies = <Family>[];
  List<Family> families = const [];
  Family? relatedFamilies;
  Completer<void>? relatedFamiliesGate;
  Object? relatedFamiliesError;

  @override
  PaginatableStreamBase<Family> streamAll({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<FieldMetadata?>? secondLineField,
  }) => PaginatableStream.simple(
    factory: (_) => Stream.value(PaginatableStreamResponse(data: families)),
  );

  @override
  PaginatableStreamBase<Family> streamAllWithAddresses({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
  }) => PaginatableStream.simple(
    factory: (_) => Stream.value(PaginatableStreamResponse(data: families)),
  );

  @override
  Future<Family?> getFamilyRelatedFamilies({required String familyId}) async {
    await relatedFamiliesGate?.future;
    if (relatedFamiliesError case final error?) throw error;

    return relatedFamilies;
  }

  @override
  Future<Family?> updateFamily({
    required Family newFamily,
    required Family oldFamily,
  }) async {
    savedFamilies.add(newFamily);

    return newFamily;
  }
}
