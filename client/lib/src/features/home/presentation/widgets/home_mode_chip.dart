import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class HomeModeChip extends StatelessWidget {
  final HomeMode mode;
  final VoidCallback onPressed;

  const HomeModeChip({
    required this.mode,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).userManagement;
    final colorScheme = ColorScheme.of(context);

    return SizedBox(
      height: 40,
      child: ActionChip(
        avatar: Icon(
          mode.icon,
          key: HomeModeChipKeys.modeIcon,
          color: colorScheme.onSurfaceVariant,
        ),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Text(texts.homeMode(mode: mode)),
            Icon(
              Symbols.swap_horiz,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
        labelStyle: TextTheme.of(context).titleSmall,
        tooltip: Translations.of(context).home
            .switchMode(mode: texts.homeMode(mode: mode.other)),
        onPressed: onPressed,
        color: WidgetStatePropertyAll(colorScheme.surfaceContainerHigh),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

abstract final class HomeModeChipKeys extends WidgetKeys {
  static const Key modeIcon = ValueKey((HomeModeChipKeys, #modeIcon));
}
