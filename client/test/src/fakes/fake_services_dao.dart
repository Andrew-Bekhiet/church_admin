import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services_dao.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart' show Uuid;

import 'fake_object_writes.dart';

class FakeServicesDAO extends Fake
    with FakeObjectWrites<Service>
    implements ServicesDAO {
  final Map<String, String> defaultMeetingIdByServiceId = {};
  Object? defaultMeetingError;

  List<Service> pickableServices = const [];

  @override
  Service withIdAssignedByServer(Service newObject) =>
      newObject.copyWith(id: const Uuid().v4());

  @override
  PaginatableStreamBase<Service> streamAll({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<FieldMetadata?>? secondLineField,
  }) => PaginatableStream.simple(
    factory: (_) =>
        Stream.value(PaginatableStreamResponse(data: pickableServices)),
  );

  @override
  Future<void> changeDefaultMeeting({
    required String serviceId,
    required String defaultMeetingId,
  }) async {
    await saveGate?.future;
    if (defaultMeetingError case final error?) throw error;
    defaultMeetingIdByServiceId[serviceId] = defaultMeetingId;
  }
}
