import 'dart:async';

import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

class GeomapOptionsDataSelectionTile extends StatelessWidget {
  final String title;
  final Set<ViewableWithID> selected;
  final Future<void> Function() onSelect;
  const GeomapOptionsDataSelectionTile({
    required this.title,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).maps;

    return ListTile(
      title: Text(title),
      subtitle: selected.isEmpty
          ? Text(texts.dataSelectionTile.all)
          : Text(selected.take(10).map((e) => e.name).join(',')),
      trailing: TextButton(
        onPressed: onSelect,
        child: Text(texts.dataSelectionTile.select),
      ),
    );
  }
}
