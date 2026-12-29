import 'package:church_admin/src/core/services/database/gql_definintions/groups_dao.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart' show Uuid;

import 'fake_object_writes.dart';

class FakeGroupsDAO extends Fake
    with FakeObjectWrites<Group>
    implements GroupsDAO {
  @override
  Group withIdAssignedByServer(Group newObject) =>
      newObject.copyWith(id: const Uuid().v4());
}
