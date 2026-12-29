import 'dart:math';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

/// Tiles of one width, at most [columns] in a row and fewer when large text
/// or a narrow screen leaves no room; a row's tiles are of one height.
class RuleTileGrid extends StatelessWidget {
  static const double _spacing = 8;
  static const double _narrowestTileInLabelSizes = 6;

  final int columns;
  final List<Widget> children;

  const RuleTileGrid({
    required this.columns,
    required this.children,
    super.key,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final labelSize =
          TextTheme.of(context).labelMedium?.fontSize ?? kDefaultFontSize;
      final narrowest =
          MediaQuery.textScalerOf(context).scale(labelSize) *
          _narrowestTileInLabelSizes;
      final fitting =
          ((constraints.maxWidth + _spacing) / (narrowest + _spacing)).floor();
      final perRow = max(1, min(columns, fitting));

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _spacing,
        children: [
          for (final row in children.slices(perRow))
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _spacing,
                children: [
                  for (final child in row) Expanded(child: child),
                  for (int gap = row.length; gap < perRow; gap++)
                    const Spacer(),
                ],
              ),
            ),
        ],
      );
    },
  );
}
