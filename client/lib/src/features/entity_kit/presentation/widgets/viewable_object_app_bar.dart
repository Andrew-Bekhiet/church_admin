import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/unmask_unless_parish_data.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_app_bar_photo.dart';
import 'package:material_ui/material_ui.dart';

class ViewableObjectAppBar extends StatefulWidget {
  final Color? foregroundColor;
  final ViewableWithIDAndImage viewable;
  final double appBarMaxHeight;
  final bool circleCrop;
  final Widget? overrideImage;
  final void Function()? onTap;

  const ViewableObjectAppBar({
    required this.viewable,
    required this.appBarMaxHeight,
    this.circleCrop = true,
    this.foregroundColor,
    this.onTap,
    this.overrideImage,
    super.key,
  });

  @override
  State<ViewableObjectAppBar> createState() => ViewableObjectAppBarState();
}

class ViewableObjectAppBarState extends State<ViewableObjectAppBar> {
  static const double _collapsedTitleScale = 0.8;

  final _photoAlignTween = AlignmentTween(
    begin: Alignment.center,
    end: const Alignment(0.8, 0),
  );

  final _textAlignTween = TweenSequence(
    [
      TweenSequenceItem(
        tween: AlignmentTween(
          begin: Alignment.bottomCenter,
          end: const Alignment(-0.7, 0),
        ),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(
          begin: const Alignment(-0.7, 0),
          end: Alignment.center,
        ),
        weight: 1,
      ),
    ],
  );

  late final _borderRadiusTween =
      BorderRadiusTween(
        begin: const BorderRadius.all(Radius.circular(10)),
        end: const BorderRadius.all(Radius.circular(90)),
      ).chain(
        CurveTween(
          curve: const Interval(0.25, 1, curve: Curves.easeOutExpo),
        ),
      );

  late final _textStyleTween = TextStyleTween(
    begin: _titleLarge.copyWith(
      fontSize: TextTheme.of(context).headlineMedium?.fontSize,
    ),
    end: _titleLarge.copyWith(
      color: widget.foregroundColor,
      fontSize: switch (_titleLarge.fontSize) {
        final fontSize? => fontSize * _collapsedTitleScale,
        null => null,
      },
    ),
  );

  late final _foregroundColorTween = ColorTween(
    begin: _titleLarge.color,
    end: widget.foregroundColor ?? _titleLarge.color,
  );

  TextStyle get _titleLarge =>
      TextTheme.of(context).titleLarge ?? DefaultTextStyle.of(context).style;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (_, constraints) {
            final animationValue =
                (1 -
                        ((constraints.biggest.height - kToolbarHeight) /
                            (widget.appBarMaxHeight - kToolbarHeight)))
                    .clamp(0.0, 1.0);

            final BorderRadius? borderRadiusValue = _borderRadiusTween
                .transform(widget.circleCrop ? animationValue : 0);

            final Alignment textAlignValue = _textAlignTween.transform(
              animationValue,
            );

            return Stack(
              alignment: Alignment.center,
              children: [
                ViewableObjectAppBarPhoto(
                  foregroundColor: _foregroundColorTween.lerp(animationValue),
                  viewable: widget.viewable,
                  height: 4 * constraints.biggest.height / 5,
                  photoAlign: _photoAlignTween.lerp(animationValue),
                  borderRadius: borderRadiusValue,
                  circleCrop: widget.circleCrop,
                  blurhashSize: widget.appBarMaxHeight + kToolbarHeight,
                  onTap: widget.onTap,
                  overrideImage: widget.overrideImage,
                ),
                Align(
                  alignment: textAlignValue,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: animationValue > 0.9
                          ? constraints.biggest.width - kToolbarHeight * 3 - 16
                          : double.infinity,
                    ),
                    child: UnmaskUnlessParishData(
                      object: widget.viewable,
                      child: Text(
                        widget.viewable.name,
                        key: ViewableObjectAppBarKeys.name,
                        overflow: TextOverflow.clip,
                        textAlign: TextAlign.center,
                        style: _textStyleTween.transform(animationValue),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

abstract final class ViewableObjectAppBarKeys extends WidgetKeys {
  static const Key name = ValueKey((ViewableObjectAppBarKeys, #name));
}
