import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_list.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

enum HomeTab {
  summary(label: 'الرئيسية', icon: Symbols.home),
  services(
    label: 'الخدمات',
    icon: Symbols.volunteer_activism,
    createIcon: Symbols.add,
    createLabel: 'إضافة خدمة',
    entity: Service,
    defaultListType: ViewableObjectListType.grid,
  ),
  sundaySchoolPersons(
    label: 'المخدومين',
    icon: Symbols.person,
    createIcon: Symbols.person_add,
    createLabel: 'إضافة مخدوم',
    entity: Person,
  ),
  areas(
    label: 'المناطق',
    icon: Symbols.pin_drop,
    createIcon: Symbols.add_location,
    createLabel: 'إضافة منطقة',
    entity: Area,
  ),
  streets(
    label: 'الشوارع',
    icon: Symbols.road,
    createIcon: Symbols.add_road,
    createLabel: 'إضافة شارع',
    entity: Street,
  ),
  families(
    label: 'العائلات',
    icon: Symbols.diversity_1,
    createIcon: Symbols.group_add,
    createLabel: 'إضافة عائلة',
    entity: Family,
  ),
  stores(
    label: 'المتاجر',
    icon: Symbols.store,
    createIcon: Symbols.add_business,
    createLabel: 'إضافة متجر',
    entity: Store,
  ),
  churchDataPersons(
    label: 'الأفراد',
    icon: Symbols.person,
    createIcon: Symbols.person_add,
    createLabel: 'إضافة فرد',
    entity: Person,
  );

  final String label;
  final IconData icon;
  final IconData? createIcon;
  final String? createLabel;
  final Type? entity;
  final ViewableObjectListType? defaultListType;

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
    required this.label,
    required this.icon,
    this.createIcon,
    this.createLabel,
    this.entity,
    this.defaultListType,
  });
}
