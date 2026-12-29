import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class HomeModeCard extends StatelessWidget {
  final HomeMode mode;
  final bool isSelected;
  final VoidCallback onTap;

  const HomeModeCard({
    required this.mode,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final contentColor = isSelected
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurface;

    final content = InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Row(
          spacing: 8,
          children: [
            Icon(
              mode.icon,
              key: HomeModeCardKeys.modeIcon,
              color: contentColor,
            ),
            Expanded(
              child: Text(
                Translations.of(context).userManagement.homeMode(mode: mode),
                key: HomeModeCardKeys.label,
                style: textTheme.titleMedium?.copyWith(
                  color: contentColor,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Symbols.check_circle,
                key: HomeModeCardKeys.selectedCheck,
                color: contentColor,
              ),
          ],
        ),
      ),
    );

    return MergeSemantics(
      child: Semantics(
        selected: isSelected,
        button: true,
        child: isSelected
            ? Card.filled(
                color: colorScheme.primaryContainer,
                clipBehavior: Clip.antiAlias,
                child: content,
              )
            : Card.outlined(
                color: colorScheme.surface,
                clipBehavior: Clip.antiAlias,
                child: content,
              ),
      ),
    );
  }
}

abstract final class HomeModeCardKeys extends WidgetKeys {
  static const Key label = ValueKey((HomeModeCardKeys, #label));
  static const Key modeIcon = ValueKey((HomeModeCardKeys, #modeIcon));
  static const Key selectedCheck = ValueKey((HomeModeCardKeys, #selectedCheck));
}
