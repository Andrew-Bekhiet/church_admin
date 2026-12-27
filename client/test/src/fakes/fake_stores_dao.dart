import 'package:church_admin/src/core/services/database/gql_definintions/stores_dao.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_object_writes.dart';

class FakeStoresDAO extends Fake
    with FakeObjectWrites<Store>
    implements StoresDAO {}
