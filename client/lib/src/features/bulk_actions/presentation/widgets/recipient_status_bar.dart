import 'package:church_admin/church_admin.dart';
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
          children: [
            for (final (index, status) in statuses.indexed)
              Expanded(
                child: Container(
                  key: RecipientStatusBarKeys.segmentFor(index),
                  height: index == currentIndex ? 10 : 6,
                  decoration: ShapeDecoration(
                    shape: const StadiumBorder(),
                    color: index == currentIndex
                        ? colorScheme.onSurface
                        : switch (status) {
                            RecipientStatus.sent => colorScheme.primary,
                            RecipientStatus.notSent ||
                            RecipientStatus.openFailed => colorScheme.error,
                            RecipientStatus.skipped => colorScheme.outline,
                            RecipientStatus.pending =>
                              colorScheme.outlineVariant,
                          },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

abstract final class RecipientStatusBarKeys extends WidgetKeys {
  static Key segmentFor(int index) =>
      ValueKey((RecipientStatusBarKeys, #segmentFor, index));
}
