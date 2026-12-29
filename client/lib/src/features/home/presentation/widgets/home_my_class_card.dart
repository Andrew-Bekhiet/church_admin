import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:material_ui/material_ui.dart';

typedef _Figures = ({int members, int completeToday, int thirsty});

typedef _Figure = ({
  Key key,
  Key valueKey,
  Key labelKey,
  String label,
  int value,
});

/// «فصلي»: the servant's class, with how his members' notebooks went today;
/// [HomeMyClassCard.comingSoon] until following them opens, and
/// [HomeMyClassCard.loading] while its figures are read, or
/// [HomeMyClassCard.openWithoutFigures] when they cannot be.
class HomeMyClassCard extends StatelessWidget {
  static const double _dimmedOpacity = 0.6;

  final String className;
  final Widget? tag;
  final _Figures? _figures;

  final bool _isLoading;
  final VoidCallback? onOpen;

  const HomeMyClassCard.comingSoon({
    required this.className,
    this.tag,
    super.key,
  }) : _figures = null,
       _isLoading = false,
       onOpen = null;

  const HomeMyClassCard.open({
    required this.className,
    required int members,
    required int completeToday,
    required int thirsty,
    required VoidCallback this.onOpen,
    super.key,
  }) : _figures = (
         members: members,
         completeToday: completeToday,
         thirsty: thirsty,
       ),
       tag = null,
       _isLoading = false;

  const HomeMyClassCard.openWithoutFigures({
    required this.className,
    required VoidCallback this.onOpen,
    super.key,
  }) : _figures = null,
       tag = null,
       _isLoading = false;

  /// Opens the class page while its figures are read.
  const HomeMyClassCard.loading({
    required this.className,
    required VoidCallback this.onOpen,
    super.key,
  }) : _figures = null,
       tag = null,
       _isLoading = true;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).home;
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    final content = Padding(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 8,
            children: [
              Text(
                texts.myClass.title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (tag case final tag?)
                KeyedSubtree(key: HomeMyClassCardKeys.tag, child: tag),
            ],
          ),
          Text(
            className,
            key: HomeMyClassCardKeys.className,
            style: textTheme.bodyLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (_figures case final figures?)
            Row(
              children: [
                for (final figure in <_Figure>[
                  (
                    key: HomeMyClassCardKeys.members,
                    valueKey: HomeMyClassCardKeys.membersValue,
                    labelKey: HomeMyClassCardKeys.membersLabel,
                    label: texts.myClass.members,
                    value: figures.members,
                  ),
                  (
                    key: HomeMyClassCardKeys.completeToday,
                    valueKey: HomeMyClassCardKeys.completeTodayValue,
                    labelKey: HomeMyClassCardKeys.completeTodayLabel,
                    label: texts.myClass.completeToday,
                    value: figures.completeToday,
                  ),
                  (
                    key: HomeMyClassCardKeys.thirsty,
                    valueKey: HomeMyClassCardKeys.thirstyValue,
                    labelKey: HomeMyClassCardKeys.thirstyLabel,
                    label: texts.myClass.thirsty,
                    value: figures.thirsty,
                  ),
                ])
                  Expanded(
                    key: figure.key,
                    child: Column(
                      spacing: 2,
                      children: [
                        Text(
                          figure.value.inArabicDigits,
                          key: figure.valueKey,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          figure.label,
                          key: figure.labelKey,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            )
          else if (_isLoading)
            const NotebookSkeleton(
              key: HomeMyClassCardKeys.loadingFigures,
              shape: NotebookSkeletonShape.classFigures,
            )
          else if (onOpen == null)
            Text(
              texts.myClass.comingSoon,
              key: HomeMyClassCardKeys.comingSoonLine,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );

    final card = Card.outlined(
      key: HomeMyClassCardKeys.self,
      color: colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: HomeMyClassCardKeys.tapTarget,
        onTap: onOpen,
        child: content,
      ),
    );

    if (onOpen != null) {
      return card;
    }

    return Semantics(
      container: true,
      label: texts.myClass.comingSoonSemantics(className: className),
      child: ExcludeSemantics(
        child: Opacity(
          key: HomeMyClassCardKeys.dimmed,
          opacity: _dimmedOpacity,
          child: card,
        ),
      ),
    );
  }
}

abstract final class HomeMyClassCardKeys extends WidgetKeys {
  static const Key self = ValueKey((HomeMyClassCardKeys, #self));
  static const Key dimmed = ValueKey((HomeMyClassCardKeys, #dimmed));
  static const Key tapTarget = ValueKey((HomeMyClassCardKeys, #tapTarget));
  static const Key loadingFigures = ValueKey(
    (HomeMyClassCardKeys, #loadingFigures),
  );
  static const Key tag = ValueKey((HomeMyClassCardKeys, #tag));
  static const Key className = ValueKey((HomeMyClassCardKeys, #className));
  static const Key comingSoonLine = ValueKey((
    HomeMyClassCardKeys,
    #comingSoonLine,
  ));
  static const Key members = ValueKey((HomeMyClassCardKeys, #members));
  static const Key membersValue = ValueKey((
    HomeMyClassCardKeys,
    #membersValue,
  ));
  static const Key membersLabel = ValueKey((
    HomeMyClassCardKeys,
    #membersLabel,
  ));
  static const Key completeToday = ValueKey((
    HomeMyClassCardKeys,
    #completeToday,
  ));
  static const Key completeTodayValue = ValueKey((
    HomeMyClassCardKeys,
    #completeTodayValue,
  ));
  static const Key completeTodayLabel = ValueKey((
    HomeMyClassCardKeys,
    #completeTodayLabel,
  ));
  static const Key thirsty = ValueKey((HomeMyClassCardKeys, #thirsty));
  static const Key thirstyValue = ValueKey((
    HomeMyClassCardKeys,
    #thirstyValue,
  ));
  static const Key thirstyLabel = ValueKey((
    HomeMyClassCardKeys,
    #thirstyLabel,
  ));
}
