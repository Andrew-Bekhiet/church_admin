import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/image_picker_service.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/photo_change.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_app_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_io/io.dart';

class PhotoPickerAppBar extends ConsumerWidget {
  final ViewableWithIDAndImage object;
  final PhotoChange change;
  final ValueChanged<PhotoChange> onChanged;
  final bool canDelete;
  final bool circleCrop;
  final Color? foregroundColor;

  const PhotoPickerAppBar({
    required this.object,
    required this.change,
    required this.onChanged,
    required this.canDelete,
    required this.circleCrop,
    this.foregroundColor,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double appBarMaxHeight = MediaQuery.sizeOf(context).width;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final photoSize = 4 * constraints.biggest.height / 5;
          final colorScheme = ColorScheme.of(context);

          return ViewableObjectAppBar(
            viewable: object,
            appBarMaxHeight: appBarMaxHeight,
            foregroundColor: foregroundColor,
            circleCrop: circleCrop,
            onTap: () => _changePhoto(context, ref),
            overrideImage: switch ((change, object.hasImage)) {
              (ReplacePhoto(:final photo), _) => ClipPath(
                clipper: ShapeBorderClipper(
                  shape: circleCrop
                      ? const CircleBorder()
                      : const RoundedRectangleBorder(
                          borderRadius: ImageObjectWidget.clipBorderRadius,
                        ),
                  textDirection: Directionality.maybeOf(context),
                ),
                child: Image.file(File(photo.path), height: photoSize),
              ),
              (DeletePhoto(), _) || (KeepPhoto(), false) => DecoratedBox(
                key: PhotoPickerAppBarKeys.emptyPhoto,
                decoration: ShapeDecoration(
                  shape: const CircleBorder(),
                  color: colorScheme.primaryContainer,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints.expand(
                    height: photoSize,
                    width: photoSize,
                  ),
                  child: Icon(
                    Symbols.camera_alt,
                    size: 2 * photoSize / 3,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              (KeepPhoto(), true) => null,
            },
          );
        },
      ),
    );
  }

  Future<void> _changePhoto(BuildContext context, WidgetRef ref) async {
    final imagePickerService = ref.read(imagePickerServiceProvider);
    final source = await imagePickerService.showSourceSheet(
      context: context,
      canDelete: canDelete,
    );

    if (source == null) return;

    if (source == ImagePickerService.deleteImage) {
      onChanged(const DeletePhoto());

      return;
    }

    if (!context.mounted) return;

    final newPhoto = await imagePickerService.pickAndCropImage(
      context: context,
      source: source as ImageSource,
      lockAspectRatio: true,
    );
    if (newPhoto != null) onChanged(ReplacePhoto(newPhoto));
  }
}

abstract final class PhotoPickerAppBarKeys extends WidgetKeys {
  static const Key emptyPhoto = ValueKey((
    PhotoPickerAppBarKeys,
    #emptyPhoto,
  ));
}
