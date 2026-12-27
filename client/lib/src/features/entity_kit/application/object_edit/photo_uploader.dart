import 'package:church_admin/src/features/entity_kit/domain/models/i_image.dart';
import 'package:image_picker/image_picker.dart' show XFile;

abstract interface class PhotoUploader {
  Future<void> deletePhotoOf(IImage object);

  Future<void> uploadPhotoOf(
    IImage object,
    XFile photo, {
    required void Function(double progress) onProgress,
  });
}
