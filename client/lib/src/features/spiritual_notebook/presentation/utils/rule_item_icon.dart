import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

extension RuleItemIcon on RuleItem {
  IconData get icon => reading == null && verses == null
      ? NotebookItemCatalog.iconFor(key)
      : Symbols.menu_book;
}
