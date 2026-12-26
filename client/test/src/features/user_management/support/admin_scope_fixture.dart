import 'package:church_admin/church_admin.dart';

abstract final class AdminScopeFixture {
  static UserAdminScope<T> withEveryPermission<T extends ViewableWithID>(
    T object,
  ) => _withEachPermission(object, isGranted: true);

  static UserAdminScope<T> withoutPermissions<T extends ViewableWithID>(
    T object,
  ) => _withEachPermission(object, isGranted: false);

  static UserAdminScope<T> _withEachPermission<T extends ViewableWithID>(
    T object, {
    required bool isGranted,
  }) => UserAdminScope<T>(
    object: object,
    canManageUsers: isGranted,
    canWriteData: isGranted,
    canExportData: isGranted,
    canExportAttendance: isGranted,
    canRecordAttendance: isGranted,
    canRecordServantsAttendance: isGranted,
    canWriteRelatedFamilies: isGranted,
  );
}
