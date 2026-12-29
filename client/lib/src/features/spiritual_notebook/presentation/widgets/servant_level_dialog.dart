import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_and_part.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_levels_def.dart';
import 'package:material_ui/material_ui.dart';

/// Picks a person's level and part among what the program has, starting from
/// his current ones; with those unknown nothing is chosen to begin with.
class ServantLevelDialog extends StatefulWidget {
  static Future<LevelAndPart?> show(
    BuildContext context, {
    required LevelAndPart? current,
    ProgramLevelsDef? levels,
  }) => showDialog<LevelAndPart>(
    context: context,
    builder: (_) => ServantLevelDialog(
      levels: levels ?? ProgramLevelsDef.fromJson(const {}),
      current: current,
    ),
  );

  final ProgramLevelsDef levels;
  final LevelAndPart? current;

  const ServantLevelDialog({
    required this.levels,
    required this.current,
    super.key,
  });

  @override
  State<ServantLevelDialog> createState() => _ServantLevelDialogState();
}

class _ServantLevelDialogState extends State<ServantLevelDialog> {
  late int? _level = widget.current?.level.clamp(1, widget.levels.count);
  late int? _part = widget.current?.part.clamp(1, widget.levels.partsPerLevel);

  @override
  Widget build(BuildContext context) {
    final levels = widget.levels;

    return AlertDialog(
      title: const Text('تعديل المستوى'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          DropdownButtonFormField<int>(
            key: ServantLevelDialogKeys.levelField,
            initialValue: _level,
            decoration: const InputDecoration(labelText: 'المستوى'),
            items: [
              for (int level = 1; level <= levels.count; level++)
                DropdownMenuItem(
                  value: level,
                  child: Text(
                    levels.nameForLevel(level),
                    key: ServantLevelDialogKeys.levelOptionFor(level),
                  ),
                ),
            ],
            onChanged: (level) {
              if (level != null) setState(() => _level = level);
            },
          ),
          DropdownButtonFormField<int>(
            key: ServantLevelDialogKeys.partField,
            initialValue: _part,
            decoration: const InputDecoration(labelText: 'الجزء'),
            items: [
              for (int part = 1; part <= levels.partsPerLevel; part++)
                DropdownMenuItem(
                  value: part,
                  child: Text(
                    'الجزء ${part.inArabicDigits}',
                    key: ServantLevelDialogKeys.partOptionFor(part),
                  ),
                ),
            ],
            onChanged: (part) {
              if (part != null) setState(() => _part = part);
            },
          ),
          Text(
            'الجزء الجديد بيبدأ من بكرة، والأيام الكاملة بتبدأ من الأول.',
            style: TextTheme.of(context).bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(
          key: ServantLevelDialogKeys.cancelButton,
          onPressed: _close,
          child: const Text('إلغاء'),
        ),
        FilledButton(
          key: ServantLevelDialogKeys.saveButton,
          onPressed: switch ((_level, _part)) {
            (final level?, final part?) => () => _close(
              LevelAndPart(level: level, part: part),
            ),
            _ => null,
          },
          child: const Text('حفظ'),
        ),
      ],
    );
  }

  void _close([LevelAndPart? choice]) => context.popIfCurrent(choice);
}

abstract final class ServantLevelDialogKeys extends WidgetKeys {
  static const Key levelField = ValueKey((ServantLevelDialogKeys, #levelField));
  static const Key partField = ValueKey((ServantLevelDialogKeys, #partField));
  static const Key cancelButton = ValueKey(
    (ServantLevelDialogKeys, #cancelButton),
  );
  static const Key saveButton = ValueKey((ServantLevelDialogKeys, #saveButton));

  static Key levelOptionFor(int level) =>
      ValueKey((ServantLevelDialogKeys, #levelOptionFor, level));
  static Key partOptionFor(int part) =>
      ValueKey((ServantLevelDialogKeys, #partOptionFor, part));
}
