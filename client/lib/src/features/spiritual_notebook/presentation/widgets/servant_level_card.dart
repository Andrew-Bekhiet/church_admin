import 'package:church_admin/src/core/utils/arabic_digits.dart';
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
  Widget build(BuildContext context) => Card.outlined(
    key: ServantLevelCardKeys.self,
    color: ColorScheme.of(context).surfaceContainerLowest,
    child: ListTile(
      leading: const Icon(Symbols.stairs),
      title: const Text('المستوى', key: ServantLevelCardKeys.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if ((level, part) case (final level?, final part?))
            Text(
              [
                levelName ?? 'المستوى ${level.inArabicDigits}',
                'الجزء ${part.inArabicDigits}',
              ].join('، '),
              key: ServantLevelCardKeys.value,
            ),
          if (isSaving)
            Semantics(
              liveRegion: true,
              child: const Row(
                spacing: 8,
                children: [
                  ServantInlineProgress(
                    progressKey: ServantLevelCardKeys.savingProgress,
                    isStillWithoutMotion: true,
                  ),
                  Flexible(
                    child: Text(
                      'جاري حفظ المستوى...',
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
                  foregroundColor: SpiritualNotebookColors.of(context).warning,
                  minimumSize: const Size.square(48),
                ),
                onPressed: isEditEnabled ? edit : null,
                child: const Text(
                  'تعديل',
                  key: ServantLevelCardKeys.editLabel,
                  semanticsLabel: 'تعديل المستوى',
                ),
              ),
            ),
        ],
      ),
    ),
  );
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
