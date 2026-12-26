import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class FakeObjectIcons extends Fake implements ViewableObjectService {
  @override
  void onTap(Viewable object) {}

  @override
  String? getFormattedValue(Viewable object, FieldMetadata? field) => null;

  @override
  IconData getDefaultIconFor<T extends Object>([T? imageObject]) =>
      Symbols.category;
}
