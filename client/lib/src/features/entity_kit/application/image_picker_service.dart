import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/photo_pick_outcome.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

export 'package:image_cropper/image_cropper.dart'
    show CropAspectRatio, CropStyle, CroppedFile;
export 'package:image_picker/image_picker.dart' show ImageSource;

class ImagePickerService {
  static const deleteImage = _DeleteImage();

  final ImagePicker _imagePicker;
  final ImageCropper _imageCropper;
  final AnalyticsService _analyticsService;

  ImagePickerService({
    required this._imagePicker,
    required this._imageCropper,
    required this._analyticsService,
  });

  /// Shows a Modal Bottom Sheet to select [ImageSource]
  /// or delete the image if [canDelete] is true
  ///
  /// returns [ImageSource] or the constant [deleteImage]
  /// in case the user tapped on the delete button
  Future<Object?> showSourceSheet({
    required BuildContext context,
    bool canDelete = true,
  }) async {
    final texts = Translations.of(context).entityKit;

    return showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final theme = Theme.of(context);
        final Color primary = theme.colorScheme.primary;

        return IconTheme(
          data: IconThemeData(color: primary),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    InkWell(
                      key: ImagePickerSourceSheetKeys.camera,
                      onTap: () {
                        Navigator.of(context).pop(ImageSource.camera);
                      },
                      child: SizedBox(
                        width: MediaQuery.sizeOf(context).width / 3,
                        child: Column(
                          children: [
                            const Icon(
                              Symbols.camera,
                              size: 30,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              texts.imagePicker.camera,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: primary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      key: ImagePickerSourceSheetKeys.gallery,
                      onTap: () {
                        Navigator.of(context).pop(ImageSource.gallery);
                      },
                      child: SizedBox(
                        width: MediaQuery.sizeOf(context).width / 3,
                        child: Column(
                          children: [
                            const Icon(
                              Symbols.photo_library,
                              size: 30,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              texts.imagePicker.gallery,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: primary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (canDelete)
                  IconButton(
                    key: ImagePickerSourceSheetKeys.deletePhoto,
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      final rslt = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(texts.imagePicker.deletePhotoQuestion),
                          actions: [
                            FilledButton(
                              key:
                                  ImagePickerSourceSheetKeys.declineDeletePhoto,
                              onPressed: () => Navigator.of(context).pop(false),
                              child: Text(texts.imagePicker.no),
                            ),
                            FilledButton(
                              key:
                                  ImagePickerSourceSheetKeys.confirmDeletePhoto,
                              onPressed: () => Navigator.of(context).pop(true),
                              child: Text(texts.imagePicker.yes),
                            ),
                          ],
                        ),
                      );

                      if (rslt != true) return;

                      navigator.pop(deleteImage);
                    },
                    color: primary,
                    icon: const Icon(Symbols.delete),
                    tooltip: texts.imagePicker.deletePhotoTooltip,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<XFile?> pickAndCropImage({
    required BuildContext context,
    required ImageSource source,
    CropAspectRatio aspectRatio = const CropAspectRatio(ratioX: 1, ratioY: 1),
    CropStyle cropStyle = CropStyle.rectangle,
    bool lockAspectRatio = false,
  }) async {
    final texts = Translations.of(context).entityKit;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final webUiSettings = WebUiSettings(context: context);

    if (source == ImageSource.camera) {
      final cameraPermission = await Permission.camera.request();

      if (cameraPermission != PermissionStatus.granted &&
          cameraPermission != PermissionStatus.limited) {
        _analyticsService.track(
          PhotoPickAttempt(source, PhotoPickOutcome.cameraPermissionDenied),
        );

        return null;
      }
    }

    final image = await _imagePicker.pickImage(
      source: source,
      requestFullMetadata: false,
    );

    if (image == null) {
      _analyticsService.track(
        PhotoPickAttempt(source, PhotoPickOutcome.pickCancelled),
      );

      return null;
    }

    final croppedFile = await _imageCropper.cropImage(
      sourcePath: image.path,
      aspectRatio: aspectRatio,
      uiSettings: [
        AndroidUiSettings(
          cropStyle: cropStyle,
          toolbarTitle: texts.imagePicker.cropTitle,
          toolbarColor: primaryColor,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: lockAspectRatio,
        ),
        IOSUiSettings(
          cropStyle: cropStyle,
          aspectRatioLockEnabled: lockAspectRatio,
          resetAspectRatioEnabled: !lockAspectRatio,
          minimumAspectRatio: 1,
          title: texts.imagePicker.cropTitle,
        ),
        webUiSettings,
      ],
    );

    if (croppedFile == null) {
      _analyticsService.track(
        PhotoPickAttempt(source, PhotoPickOutcome.cropCancelled),
      );

      return null;
    }

    _analyticsService.track(PhotoPickAttempt(source, PhotoPickOutcome.picked));

    return XFile(croppedFile.path);
  }
}

class _DeleteImage {
  const _DeleteImage();
}

abstract final class ImagePickerSourceSheetKeys extends WidgetKeys {
  static const Key camera = ValueKey((ImagePickerSourceSheetKeys, #camera));
  static const Key gallery = ValueKey((ImagePickerSourceSheetKeys, #gallery));
  static const Key deletePhoto = ValueKey((
    ImagePickerSourceSheetKeys,
    #deletePhoto,
  ));
  static const Key declineDeletePhoto = ValueKey((
    ImagePickerSourceSheetKeys,
    #declineDeletePhoto,
  ));
  static const Key confirmDeletePhoto = ValueKey((
    ImagePickerSourceSheetKeys,
    #confirmDeletePhoto,
  ));
}
