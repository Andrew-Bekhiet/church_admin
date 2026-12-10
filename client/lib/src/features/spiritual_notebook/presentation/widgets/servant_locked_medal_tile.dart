import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A medal still to earn, named from [CoreMedal] by its key, with how far
/// along it is when the Core says.
class ServantLockedMedalTile extends StatelessWidget {
  final LockedMedal medal;

  const ServantLockedMedalTile({required this.medal, super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final definition = medal.definition;
    final grade = NotebookItemCatalog.medalGradeLabel(medal.grade);
    final progress = medal.progress;

    return Semantics(
      container: true,
      label: switch (progress) {
        final progress? =>
          'وسام قادم: ${definition.name}، ${progress.value.inArabicDigits} من ${progress.goal.inArabicDigits}',
        null => 'وسام قادم: ${definition.name}، $grade',
      },
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorScheme.surfaceContainerHigh,
          foregroundColor: colorScheme.onSurfaceVariant,
          child: const Icon(Symbols.lock),
        ),
        title: Text(
          definition.name,
          key: ServantLockedMedalTileKeys.nameFor(medal.key),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(definition.description),
            if (progress != null) ...[
              Text(
                'لحد دلوقتي ${progress.value.inArabicDigits} من ${progress.goal.inArabicDigits}',
              ),
              ServantCardProgressBar(value: progress.ratio),
            ] else
              Text(grade),
          ],
        ),
      ),
    );
  }
}

abstract final class ServantLockedMedalTileKeys extends WidgetKeys {
  static Key nameFor(String medalKey) =>
      ValueKey((ServantLockedMedalTileKeys, #nameFor, medalKey));
}
