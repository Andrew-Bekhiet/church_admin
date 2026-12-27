import 'package:church_admin/src/features/data_entry/domain/models/object_image_info.dart';

abstract interface class IImage {
  ObjectImageInfo get imageInfo;

  bool get hasImage;

  String? get blurhash;
}
