import 'package:church_admin_lints_fixture/box.dart';

List<int> itemsOfLocked(Box box) => (box..lock()).items;
