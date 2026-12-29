import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';

abstract interface class HasDataCheck {
  DataCheck? get dataCheck;

  bool get userCanEdit;
}
