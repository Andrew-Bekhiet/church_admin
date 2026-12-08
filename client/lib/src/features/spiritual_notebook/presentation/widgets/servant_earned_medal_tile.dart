import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// An earned medal, named from [CoreMedal] by its key.
class ServantEarnedMedalTile extends StatelessWidget {
  final EarnedMedal medal;

  const ServantEarnedMedalTile({required this.medal, super.key});

  @override
  Widget build(BuildContext context) {
    final notebookColors = SpiritualNotebookColors.of(context);
    final definition = medal.definition;
    final grade = NotebookItemCatalog.medalGradeLabel(medal.grade);

    return Semantics(
      container: true,
      label:
          'وسام مكتسب: ${definition.name}، $grade، بتاريخ ${medal.awardedOn.withArabicDigits}',
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: notebookColors.warning,
          foregroundColor: notebookColors.onWarning,
          child: const Icon(Symbols.workspace_premium),
        ),
        title: Text(
          definition.name,
          key: ServantEarnedMedalTileKeys.nameFor(medal.key),
        ),
        subtitle: Text(
          '${definition.description}\n$grade، ${medal.awardedOn.withArabicDigits}',
        ),
      ),
    );
  }
}

abstract final class ServantEarnedMedalTileKeys extends WidgetKeys {
  static Key nameFor(String medalKey) =>
      ValueKey((ServantEarnedMedalTileKeys, #nameFor, medalKey));
}
