import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

enum HomeMode {
  sundaySchool(
    label: 'مدارس الأحد',
    icon: Symbols.school,
    tabs: [
      HomeTab.summary,
      HomeTab.services,
      HomeTab.sundaySchoolPersons,
    ],
  ),
  churchData(
    label: 'الافتقاد',
    icon: Symbols.church,
    tabs: [
      HomeTab.summary,
      HomeTab.areas,
      HomeTab.streets,
      HomeTab.families,
      HomeTab.stores,
      HomeTab.churchDataPersons,
    ],
  ),
  spiritualNotebook(
    label: 'النوتة الروحية',
    icon: Symbols.auto_stories,
    tabs: [
      HomeTab.summary,
      HomeTab.servantClass,
      HomeTab.servantRequests,
      HomeTab.servantLibrary,
      HomeTab.servantNotebook,
      HomeTab.servantAccount,
    ],
  );

  final String label;
  final IconData icon;
  final List<HomeTab> tabs;

  /// The mode the app bar chip switches to.
  HomeMode get chipSwitchTarget => switch (this) {
    sundaySchool => churchData,
    churchData => sundaySchool,
    spiritualNotebook => sundaySchool,
  };

  const HomeMode({
    required this.label,
    required this.icon,
    required this.tabs,
  });
}
