import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

enum HomeTab {
  summary(label: 'الرئيسية', icon: Symbols.home),
  services(
    label: 'الخدمات',
    icon: Symbols.volunteer_activism,
    createIcon: Symbols.add,
    createLabel: 'إضافة خدمة',
    createRoute: EditServiceRoute(),
    entity: Service,
    defaultListType: ViewableObjectListType.grid,
  ),
  sundaySchoolPersons(
    label: 'المخدومين',
    icon: Symbols.person,
    createIcon: Symbols.person_add,
    createLabel: 'إضافة مخدوم',
    createRoute: EditPersonRoute(),
    entity: Person,
  ),
  areas(
    label: 'المناطق',
    icon: Symbols.pin_drop,
    createIcon: Symbols.add_location,
    createLabel: 'إضافة منطقة',
    createRoute: EditAreaRoute(),
    entity: Area,
  ),
  streets(
    label: 'الشوارع',
    icon: Symbols.road,
    createIcon: Symbols.add_road,
    createLabel: 'إضافة شارع',
    createRoute: EditStreetRoute(),
    entity: Street,
  ),
  families(
    label: 'العائلات',
    icon: Symbols.diversity_1,
    createIcon: Symbols.group_add,
    createLabel: 'إضافة عائلة',
    createRoute: EditFamilyRoute(),
    entity: Family,
  ),
  stores(
    label: 'المتاجر',
    icon: Symbols.store,
    createIcon: Symbols.add_business,
    createLabel: 'إضافة متجر',
    createRoute: EditStoreRoute(),
    entity: Store,
  ),
  churchDataPersons(
    label: 'الأفراد',
    icon: Symbols.person,
    createIcon: Symbols.person_add,
    createLabel: 'إضافة فرد',
    createRoute: EditPersonRoute(),
    entity: Person,
  ),
  servantClass(
    label: 'فصلي',
    icon: Symbols.groups,
    requiresCoreSession: true,
  ),
  servantRequests(
    label: 'الطلبات',
    icon: Symbols.fact_check,
    requiresCoreSession: true,
  ),
  servantLibrary(
    label: 'المكتبة',
    icon: Symbols.menu_book,
    requiresCoreSession: true,
  ),
  servantNotebook(
    label: 'نوتتي',
    icon: Symbols.auto_stories,
    requiresCoreSession: true,
  ),
  servantAccount(
    label: 'حسابي',
    icon: Symbols.account_circle,
    requiresCoreSession: true,
  );

  final String label;
  final IconData icon;
  final IconData? createIcon;
  final String? createLabel;
  final AppRoute? createRoute;
  final Type? entity;
  final ViewableObjectListType? defaultListType;
  final bool requiresCoreSession;

  const HomeTab({
    required this.label,
    required this.icon,
    this.requiresCoreSession = false,
    this.createIcon,
    this.createLabel,
    this.createRoute,
    this.entity,
    this.defaultListType,
  });
}
