import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// «فصلي»: the servant's class, until following his members' notebooks
/// opens.
class HomeMyClassCard extends StatelessWidget {
  static const double _dimmedOpacity = 0.6;

  final String className;
  final Widget? tag;

  const HomeMyClassCard.comingSoon({
    required this.className,
    this.tag,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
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
                'فصلي',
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
          Text(
            'متابعة المخدومين ونوتتهم من هنا، قريب.',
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
      child: content,
    );

    return Semantics(
      container: true,
      label: 'فصلي: $className، قريبا',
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
  static const Key tag = ValueKey((HomeMyClassCardKeys, #tag));
  static const Key className = ValueKey((HomeMyClassCardKeys, #className));
  static const Key comingSoonLine = ValueKey((
    HomeMyClassCardKeys,
    #comingSoonLine,
  ));
}
