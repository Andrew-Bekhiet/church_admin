import 'package:church_admin/src/features/home/domain/models/home_tab.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';

extension HomeModeTabs on HomeMode {
  List<HomeTab> get tabs => switch (this) {
    HomeMode.sundaySchool => const [
      HomeTab.summary,
      HomeTab.services,
      HomeTab.sundaySchoolPersons,
    ],
    HomeMode.churchData => const [
      HomeTab.summary,
      HomeTab.areas,
      HomeTab.streets,
      HomeTab.families,
      HomeTab.stores,
      HomeTab.churchDataPersons,
    ],
  };
}
