import 'package:church_admin/src/core/domain/entity/id.dart';
import 'package:church_admin/src/core/domain/entity/viewable.dart';

abstract class ViewableWithID extends Viewable implements ID {
  const ViewableWithID();
}
