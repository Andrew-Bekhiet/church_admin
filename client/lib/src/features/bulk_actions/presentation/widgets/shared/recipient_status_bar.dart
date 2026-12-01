import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class RecipientStatusBar extends StatelessWidget {
  final List<RecipientStatus> statuses;
  final int? currentIndex;

  const RecipientStatusBar({
    required this.statuses,
    this.currentIndex,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return ExcludeSemantics(
      child: SizedBox(
        height: 12,
        child: Row(
          spacing: 3,
          children: statuses.mapIndexed((index, status) {
            final isCurrent = index == currentIndex;

            return Expanded(
              child: Container(
                key: RecipientStatusBarKeys.segmentFor(index),
                height: isCurrent ? 10 : 6,
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  color: isCurrent
                      ? colorScheme.onSurface
                      : status.colorIn(colorScheme),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

abstract final class RecipientStatusBarKeys extends WidgetKeys {
  static Key segmentFor(int index) =>
      ValueKey((RecipientStatusBarKeys, #segmentFor, index));
}
