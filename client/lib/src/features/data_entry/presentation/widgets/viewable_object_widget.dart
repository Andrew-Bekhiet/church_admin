import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/data_checks/domain/models/has_data_check.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_indicator.dart';
import 'package:church_admin/src/features/data_entry/application/viewable_object_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/i_image.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/unmask_unless_parish_data.dart';
import 'package:derived_colors/derived_colors.dart';
import 'package:material_ui/material_ui.dart';

class ViewableObjectWidget<T extends Viewable> extends StatelessWidget {
  final T object;

  final bool? selected;
  final bool? forceShowSecondLine;
  final bool? wrapInCard;
  final bool? isThreeLine;
  final bool? isDense;
  final bool? enabled;
  final bool? circleCrop;

  final Widget? title;
  final Widget? subtitle;
  // ignore: no-object-declaration
  final Object? heroTag;
  final Widget? trailing;
  final Widget? photo;

  final ViewableObjectService viewableObjectService;
  final ViewableObjectWidgetConfig config;

  final void Function(T)? onTap;
  final void Function(T)? onLongPress;

  void Function(T)? get _onTap =>
      onTap ?? config.onTap ?? viewableObjectService.onTap;

  void Function(T)? get _onLongPress => onLongPress ?? config.onLongPress;

  ViewableObjectWidget(
    this.object, {
    this.title,
    this.subtitle,
    this.photo,
    this.selected,
    this.wrapInCard,
    this.isDense,
    this.enabled,
    this.forceShowSecondLine,
    this.isThreeLine,
    this.circleCrop,
    this.heroTag,
    this.trailing,
    this.onTap,
    this.onLongPress,
    ViewableObjectWidgetConfig? config,
    ViewableObjectService? viewableObjectService,
    super.key,
  }) : viewableObjectService = viewableObjectService ?? ViewableObjectService.I,
       config = config ?? const ViewableObjectWidgetConfig();

  @override
  Widget build(BuildContext context) {
    final foregroundColor =
        object.color?.findInvert() ??
        (wrapInCard ?? config.wrapInCard
            ? CardTheme.of(context).color?.findInvert()
            : ListTileTheme.of(context).textColor);

    final secondLine = viewableObjectService.getFormattedValue(
      object,
      config.secondLineField,
    );

    final tapObject = _onTap;
    final longPressObject = _onLongPress;
    final tile = ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      iconColor: foregroundColor,
      textColor: foregroundColor,
      tileColor: object.color,
      dense: isDense ?? config.isDense,
      enabled: enabled ?? config.enabled,
      leading:
          photo ??
          config.photo ??
          (object is IImage
              ? ImageObjectWidget(
                  object as IImage,
                  heroTag: heroTag,
                  isDense: isDense ?? config.isDense,
                  circleCrop:
                      circleCrop ?? config.shouldCircleCrop(object as IImage),
                )
              : null),
      title:
          title ??
          UnmaskUnlessParishData(
            object: object,
            child: Text(
              object.name,
              key: switch (object) {
                ViewableWithID(:final id) => ViewableObjectWidgetKeys.titleFor(
                  id,
                ),
                _ => null,
              },
              overflow: TextOverflow.ellipsis,
            ),
          ),
      subtitle:
          subtitle ??
          (secondLine != null
              ? Text(
                  secondLine,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )
              : forceShowSecondLine ?? config.forceShowSecondLine
              ? const SizedBox()
              : null),
      onTap: tapObject != null ? () => tapObject(object) : null,
      onLongPress: longPressObject != null
          ? () => longPressObject(object)
          : null,
      isThreeLine: isThreeLine ?? config.isThreeLine,
      trailing:
          trailing ??
          config.trailing ??
          switch (object) {
            HasDataCheck(:final dataCheck?) &&
                final HasDataCheck objectWithDataCheck =>
              DataCheckIndicator(
                dataCheck: dataCheck,
                canChangeDataCheck:
                    AuthBloc.I.currentUserData?.canChangeDataCheck(
                      objectWithDataCheck,
                    ) ??
                    false,
              ),
            _ => null,
          },
    );

    if (wrapInCard ?? config.wrapInCard) {
      return Card.outlined(
        elevation: selected ?? config.selected ? 4 : 1,
        color: object.color,
        child: tile,
      );
    }

    return tile;
  }
}

abstract final class ViewableObjectWidgetKeys extends WidgetKeys {
  static Key titleFor(String id) =>
      ValueKey((ViewableObjectWidgetKeys, #titleFor, id));
}
