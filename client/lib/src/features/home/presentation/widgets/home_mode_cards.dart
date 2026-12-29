import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_mode_card.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:material_ui/material_ui.dart';

class HomeModeCards extends StatelessWidget {
  final HomeMode selectedMode;
  final ValueChanged<HomeMode> onModeSelected;

  const HomeModeCards({
    required this.selectedMode,
    required this.onModeSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final mode in HomeMode.values)
          Expanded(
            child: HomeModeCard(
              key: HomeModeCardsKeys.modeKeyFor(mode),
              mode: mode,
              isSelected: mode == selectedMode,
              onTap: () => onModeSelected(mode),
            ),
          ),
      ],
    );
  }
}

abstract final class HomeModeCardsKeys extends WidgetKeys {
  static Key modeKeyFor(HomeMode mode) =>
      ValueKey((HomeModeCardsKeys, #modeKeyFor, mode));
}
