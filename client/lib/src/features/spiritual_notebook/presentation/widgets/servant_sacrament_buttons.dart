import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «التناول» and «الاعتراف»: each records the sacrament for today.
class ServantSacramentButtons extends StatelessWidget {
  static const double _minButtonHeight = 56;
  static const double _buttonBorderRadius = 14;
  static const double _iconSize = 20;

  final VoidCallback onCommunionTap;
  final VoidCallback onConfessionTap;
  final String? lastCommunionDate;
  final String? lastConfessionDate;

  const ServantSacramentButtons({
    required this.onCommunionTap,
    required this.onConfessionTap,
    this.lastCommunionDate,
    this.lastConfessionDate,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final entries = [
      (
        buttonKey: ServantSacramentButtonsKeys.communionButton,
        lastDateKey: ServantSacramentButtonsKeys.communionLastDate,
        icon: Symbols.church,
        label: 'التناول',
        lastDate: lastCommunionDate,
        onTap: onCommunionTap,
      ),
      (
        buttonKey: ServantSacramentButtonsKeys.confessionButton,
        lastDateKey: ServantSacramentButtonsKeys.confessionLastDate,
        icon: Symbols.favorite,
        label: 'الاعتراف',
        lastDate: lastConfessionDate,
        onTap: onConfessionTap,
      ),
    ];

    return Row(
      spacing: 10,
      children: [
        for (final entry in entries)
          Expanded(
            child: OutlinedButton(
              key: entry.buttonKey,
              onPressed: entry.onTap,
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 6,
                    children: [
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
                  if (entry.lastDate case final date? when date.isNotEmpty)
                    Text(
                      'آخر مرة: ${date.withArabicDigits}',
                      key: entry.lastDateKey,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
  static const Key communionLastDate = ValueKey(
    (ServantSacramentButtonsKeys, #communionLastDate),
  );
  static const Key confessionButton = ValueKey(
    (ServantSacramentButtonsKeys, #confessionButton),
  );
  static const Key confessionLastDate = ValueKey(
    (ServantSacramentButtonsKeys, #confessionLastDate),
  );
}
