import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class HomeModeCards extends StatelessWidget {
  static const int _cardsPerRow = 2;

  final HomeMode selectedMode;
  final ValueChanged<HomeMode> onModeSelected;

  const HomeModeCards({
    required this.selectedMode,
    required this.onModeSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 4,
      children: [
        for (final modesOfRow in HomeMode.values.slices(_cardsPerRow))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final mode in modesOfRow)
                Expanded(
                  child: HomeModeCard(
                    key: HomeModeCardsKeys.modeKeyFor(mode),
                    mode: mode,
                    isSelected: mode == selectedMode,
                    onTap: () => onModeSelected(mode),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

abstract final class HomeModeCardsKeys extends WidgetKeys {
  static const Key churchDataButtonKey = Key('church_data_button');
  static const Key sundaySchoolButtonKey = Key('sunday_school_button');
  static const Key spiritualNotebookButtonKey = ValueKey(
    (HomeModeCardsKeys, #spiritualNotebookButton),
  );

  static Key modeKeyFor(HomeMode mode) => switch (mode) {
    HomeMode.churchData => churchDataButtonKey,
    HomeMode.sundaySchool => sundaySchoolButtonKey,
    HomeMode.spiritualNotebook => spiritualNotebookButtonKey,
  };
}
