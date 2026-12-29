import 'package:church_admin/src/features/data_entry/domain/models/id.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';

abstract class ViewableWithID extends Viewable implements ID {
  const ViewableWithID();
}
