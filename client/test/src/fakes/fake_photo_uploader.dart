import 'dart:async';

import 'package:church_admin/src/features/entity_kit/application/object_edit/photo_uploader.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/i_image.dart';
import 'package:image_picker/image_picker.dart' show XFile;

class FakePhotoUploader implements PhotoUploader {
  final List<IImage> objectsWhosePhotoWasDeleted = [];
  final List<XFile> uploadedPhotos = [];

  late final Completer<void> uploadFinished = Completer<void>();
  void Function(double progress)? reportProgress;
  Object? uploadError;

  @override
  Future<void> deletePhotoOf(IImage object) async {
    objectsWhosePhotoWasDeleted.add(object);
  }

  @override
  Future<void> uploadPhotoOf(
    IImage object,
    XFile photo, {
    required void Function(double progress) onProgress,
  }) async {
    reportProgress = onProgress;
    await uploadFinished.future;
    if (uploadError case final error?) throw error;
    uploadedPhotos.add(photo);
  }
}
