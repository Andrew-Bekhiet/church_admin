import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantLevelCard extends StatelessWidget {
  /// None, with [part], while his level is not known.
  final int? level;
  final int? part;
  final String? levelName;
  final bool isSaving;

  final bool isEditEnabled;

  /// Null hides the button.
  final VoidCallback? onEdit;

  const ServantLevelCard({
    required this.level,
    required this.part,
    this.isSaving = false,
    this.isEditEnabled = true,
    this.levelName,
    this.onEdit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return Card.outlined(
      key: ServantLevelCardKeys.self,
      color: ColorScheme.of(context).surfaceContainerLowest,
      child: ListTile(
        leading: const Icon(Symbols.stairs),
        title: Text(
          texts.notebookRules.levelDialog.level,
          key: ServantLevelCardKeys.title,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if ((level, part) case (final level?, final part?))
              Text(
                [
                  levelName ?? texts.notebook.level(level: level),
                  texts.notebookRules.levelDialog.partOption(part: part),
                ].join(texts.notebook.listSeparator),
                key: ServantLevelCardKeys.value,
              ),
            if (isSaving)
              Semantics(
                liveRegion: true,
                child: Row(
                  spacing: 8,
                  children: [
                    const ServantInlineProgress(
                      progressKey: ServantLevelCardKeys.savingProgress,
                      isStillWithoutMotion: true,
                    ),
                    Flexible(
                      child: Text(
                        texts.notebookRules.levelCard.saving,
                        key: ServantLevelCardKeys.saving,
                      ),
                    ),
                  ],
                ),
              ),
            if (onEdit case final edit?)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: ServantLevelCardKeys.edit,
                  style: TextButton.styleFrom(
                    foregroundColor: SpiritualNotebookColors.of(context)
                        .warning,
                    minimumSize: const Size.square(48),
                  ),
                  onPressed: isEditEnabled ? edit : null,
                  child: Text(
                    texts.notebook.actions.edit,
                    key: ServantLevelCardKeys.editLabel,
                    semanticsLabel: texts.notebookRules.memberRule.editLevel,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

abstract final class ServantLevelCardKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantLevelCardKeys, #self));
  static const Key title = ValueKey((ServantLevelCardKeys, #title));
  static const Key value = ValueKey((ServantLevelCardKeys, #value));
  static const Key saving = ValueKey((ServantLevelCardKeys, #saving));
  static const Key savingProgress = ValueKey(
    (ServantLevelCardKeys, #savingProgress),
  );
  static const Key edit = ValueKey((ServantLevelCardKeys, #edit));
  static const Key editLabel = ValueKey((ServantLevelCardKeys, #editLabel));
}
