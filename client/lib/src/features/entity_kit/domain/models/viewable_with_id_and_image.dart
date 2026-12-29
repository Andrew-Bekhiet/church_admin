import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/i_image.dart';

abstract class ViewableWithIDAndImage extends ViewableWithID implements IImage {
  @override
  bool get hasImage => imageInfo.lastUpdatedTime != null;
  const ViewableWithIDAndImage();
}
