import 'package:church_admin/src/core/services/database/gql_definintions/classes_dao.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_object_writes.dart';

class FakeClassesDAO extends Fake
    with FakeObjectWrites<Class>
    implements ClassesDAO {}
