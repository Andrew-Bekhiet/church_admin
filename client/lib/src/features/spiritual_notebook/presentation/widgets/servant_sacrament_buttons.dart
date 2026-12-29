import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «التناول» and «الاعتراف»: each records its sacrament on the day shown.
class ServantSacramentButtons extends StatelessWidget {
  static const double _minButtonHeight = 56;
  static const double _buttonBorderRadius = 14;
  static const double _iconSize = 20;

  final VoidCallback onCommunionTap;

  /// Records confession; without it «الاعتراف» is not offered.
  final VoidCallback? onConfessionTap;

  /// The one being recorded: both wait for it.
  final SacramentKind? recording;

  const ServantSacramentButtons({
    required this.onCommunionTap,
    this.onConfessionTap,
    this.recording,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookDay;
    final textTheme = TextTheme.of(context);
    final entries = [
      (
        buttonKey: ServantSacramentButtonsKeys.communionButton,
        icon: Symbols.church,
        label: texts.sacraments.communion,
        onTap: onCommunionTap,
        kind: SacramentKind.communion,
        progressKey: ServantSacramentButtonsKeys.communionProgress,
      ),
      if (onConfessionTap case final onTap?)
        (
          buttonKey: ServantSacramentButtonsKeys.confessionButton,
          icon: Symbols.favorite,
          label: texts.sacraments.confession,
          onTap: onTap,
          kind: SacramentKind.confession,
          progressKey: ServantSacramentButtonsKeys.confessionProgress,
        ),
    ];

    return Row(
      spacing: 10,
      children: [
        for (final entry in entries)
          Expanded(
            child: OutlinedButton(
              key: entry.buttonKey,
              onPressed: recording == null ? entry.onTap : null,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, _minButtonHeight),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_buttonBorderRadius),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  if (entry.kind == recording)
                    ServantInlineProgress(
                      progressKey: entry.progressKey,
                      dimension: _iconSize,
                    )
                  else
                    Icon(entry.icon, size: _iconSize),
                  Flexible(
                    child: Text(
                      entry.label,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

abstract final class ServantSacramentButtonsKeys extends WidgetKeys {
  static const Key communionButton = ValueKey(
    (ServantSacramentButtonsKeys, #communionButton),
  );
  static const Key communionProgress = ValueKey(
    (ServantSacramentButtonsKeys, #communionProgress),
  );
  static const Key confessionProgress = ValueKey(
    (ServantSacramentButtonsKeys, #confessionProgress),
  );
  static const Key confessionButton = ValueKey(
    (ServantSacramentButtonsKeys, #confessionButton),
  );
}
