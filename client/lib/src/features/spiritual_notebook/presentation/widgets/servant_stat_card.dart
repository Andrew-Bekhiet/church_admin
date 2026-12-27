import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

/// A figure and what it counts, on the light card: the theme paints cards
/// in `primaryContainer`, where the label's `onSurfaceVariant` does not read.
class ServantStatCard extends StatelessWidget {
  final String value;
  final String label;
  final String? semanticHint;
  final VoidCallback? onTap;

  const ServantStatCard({
    required this.value,
    required this.label,
    this.semanticHint,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return Semantics(
      container: true,
      button: onTap != null,
      label: '$label: $value',
      hint: semanticHint,
      child: Card.outlined(
        color: colorScheme.surfaceContainerLowest,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(12),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      value,
                      key: ServantStatCardKeys.value,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      label,
                      key: ServantStatCardKeys.label,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class ServantStatCardKeys extends WidgetKeys {
  static const Key value = ValueKey((ServantStatCardKeys, #value));
  static const Key label = ValueKey((ServantStatCardKeys, #label));
}
