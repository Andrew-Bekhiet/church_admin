import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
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
