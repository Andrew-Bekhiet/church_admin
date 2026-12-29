import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:material_ui/material_ui.dart';

class NotebookSkeleton extends StatefulWidget {
  final NotebookSkeletonShape shape;
  final bool isPage;

  const NotebookSkeleton({required this.shape, super.key}) : isPage = false;

  const NotebookSkeleton.page({required this.shape, super.key}) : isPage = true;

  @override
  State<NotebookSkeleton> createState() => _NotebookSkeletonState();
}

class _NotebookSkeletonState extends State<NotebookSkeleton>
    with SingleTickerProviderStateMixin {
  static const Duration _pulseDuration = Duration(milliseconds: 900);
  static const double _faintest = 0.55;
  static const double _gap = 12;
  static const double _cornerRadius = 12;

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: _pulseDuration,
    lowerBound: _faintest,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final blockDecoration = ShapeDecoration(
      color: ColorScheme.of(context).surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cornerRadius),
      ),
    );
    final blocks = Semantics(
      container: true,
      label: Translations.of(context).notebook.loading,
      child: FadeTransition(
        key: NotebookSkeletonKeys.pulse,
        opacity: _pulse,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: _gap,
          children: [
            for (final (row, (:columns, :height))
                in widget.shape.blockRows.indexed)
              Row(
                spacing: _gap,
                children: [
                  for (int column = 0; column < columns; column++)
                    Expanded(
                      child: SizedBox(
                        height: widget.shape.growsWithText
                            ? MediaQuery.textScalerOf(context).scale(height)
                            : height,
                        child: DecoratedBox(
                          key: NotebookSkeletonKeys.blockFor(row, column),
                          decoration: blockDecoration,
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );

    return widget.isPage
        ? ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.all(16),
            children: [blocks],
          )
        : blocks;
  }

  @override
  void dispose() {
    _pulse.dispose();

    super.dispose();
  }
}

abstract final class NotebookSkeletonKeys extends WidgetKeys {
  static const Key pulse = ValueKey((NotebookSkeletonKeys, #pulse));
  static Key blockFor(int row, int column) =>
      ValueKey((NotebookSkeletonKeys, #blockFor, row, column));
}
