import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_list_type.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

enum HomeTab {
  summary(icon: Symbols.home),
  services(
    icon: Symbols.volunteer_activism,
    createIcon: Symbols.add,
    entity: Service,
    defaultListType: ViewableObjectListType.grid,
  ),
  sundaySchoolPersons(
    icon: Symbols.person,
    createIcon: Symbols.person_add,
    entity: Person,
  ),
  areas(
    icon: Symbols.pin_drop,
    createIcon: Symbols.add_location,
    entity: Area,
  ),
  streets(
    icon: Symbols.road,
    createIcon: Symbols.add_road,
    entity: Street,
  ),
  families(
    icon: Symbols.diversity_1,
    createIcon: Symbols.group_add,
    entity: Family,
  ),
  stores(
    icon: Symbols.store,
    createIcon: Symbols.add_business,
    entity: Store,
  ),
  churchDataPersons(
    icon: Symbols.person,
    createIcon: Symbols.person_add,
    entity: Person,
  );

  final IconData icon;
  final IconData? createIcon;
  final Type? entity;
  final ViewableObjectListType? defaultListType;

  String get label => t.home.tab(tab: this);

  String? get createLabel => switch (this) {
    summary => null,
    services => t.home.createTabs.services,
    sundaySchoolPersons => t.home.createTabs.sundaySchoolPersons,
    areas => t.home.createTabs.areas,
    streets => t.home.createTabs.streets,
    families => t.home.createTabs.families,
    stores => t.home.createTabs.stores,
    churchDataPersons => t.home.createTabs.churchDataPersons,
  };

  AppRoute? get createRoute => switch (this) {
    summary => null,
    services => const EditServiceRoute(),
    sundaySchoolPersons || churchDataPersons => const EditPersonRoute(),
    areas => const EditAreaRoute(),
    streets => const EditStreetRoute(),
    families => const EditFamilyRoute(),
    stores => const EditStoreRoute(),
  };

  const HomeTab({
    required this.icon,
    this.createIcon,
    this.entity,
    this.defaultListType,
  });
}
