import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/photo_uploader.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/i_image.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:mime/mime.dart';

class FunctionsPhotoUploader implements PhotoUploader {
  final FunctionsService _functions;

  const FunctionsPhotoUploader(this._functions);

  @override
  Future<void> deletePhotoOf(IImage object) =>
      _functions.deletePhoto(object.imageInfo.table, object.imageInfo.id);

  @override
  Future<void> uploadPhotoOf(
    IImage object,
    XFile photo, {
    required void Function(double progress) onProgress,
  }) async {
    final mimeType = MimeTypeResolver().lookup(photo.path);
    final uploadUrl = await _functions.getUploadUrl(
      object.imageInfo.table,
      object.imageInfo.id,
      contentType: mimeType,
    );

    await _functions.uploadPhoto(
      url: uploadUrl,
      contentType: mimeType,
      fileStream: photo.openRead(),
      fileLength: await photo.length(),
      onSendProgress: (sent, total) => onProgress(sent / total),
    );
  }
}
