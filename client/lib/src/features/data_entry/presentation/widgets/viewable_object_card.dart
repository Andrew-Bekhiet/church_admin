import 'package:church_admin/src/features/data_entry/application/viewable_object_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/i_image.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/unmask_unless_parish_data.dart';
import 'package:material_ui/material_ui.dart';

class ViewableObjectCard<T extends Viewable> extends StatelessWidget {
  final T object;

  final bool? selected;
  final bool? circleCrop;

  final Widget? title;
  // ignore: no-object-declaration
  final Object? heroTag;
  final Widget? photo;
  final double? size;

  final ViewableObjectService viewableObjectService;
  final ViewableObjectWidgetConfig config;

  final void Function(T)? onTap;
  final void Function(T)? onLongPress;

  void Function(T)? get _onTap =>
      onTap ?? config.onTap ?? viewableObjectService.onTap;

  void Function(T)? get _onLongPress => onLongPress ?? config.onLongPress;

  ViewableObjectCard(
    this.object, {
    this.size = 150,
    this.title,
    this.photo,
    this.selected,
    this.circleCrop,
    this.heroTag,
    this.onTap,
    this.onLongPress,
    ViewableObjectWidgetConfig? config,
    ViewableObjectService? viewableObjectService,
    super.key,
  }) : viewableObjectService = viewableObjectService ?? ViewableObjectService.I,
       config = config ?? const ViewableObjectWidgetConfig();

  @override
  Widget build(BuildContext context) {
    final tapObject = _onTap;
    final longPressObject = _onLongPress;

    return SizedBox.square(
      dimension: size,
      child: Card.filled(
        elevation: selected ?? config.selected ? 4 : 1,
        color: object.color,
        child: InkWell(
          onTap: tapObject != null ? () => tapObject(object) : null,
          onLongPress: longPressObject != null
              ? () => longPressObject(object)
              : null,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: AbsorbPointer(
                    child:
                        photo ??
                        config.photo ??
                        (object is IImage
                            ? ImageObjectWidget(
                                object as IImage,
                                heroTag: heroTag,
                                circleCrop:
                                    circleCrop ??
                                    config.shouldCircleCrop(object as IImage),
                              )
                            : null),
                  ),
                ),
                title ??
                    UnmaskUnlessParishData(
                      object: object,
                      child: Text(
                        object.name,
                        style: Theme.of(context).textTheme.bodyLarge,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
