import 'package:church_admin/src/features/data_entry/domain/models/i_image.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';

abstract class ViewableWithIDAndImage extends ViewableWithID implements IImage {
  @override
  bool get hasImage => imageInfo.lastUpdatedTime != null;
  const ViewableWithIDAndImage();
}
