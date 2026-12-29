import 'package:church_admin/src/features/entity_kit/domain/models/object_image_info.dart';

abstract interface class IImage {
  ObjectImageInfo get imageInfo;

  bool get hasImage;

  String? get blurhash;
}
