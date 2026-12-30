import 'package:material_ui/material_ui.dart';

class MeetingsBarButton extends StatelessWidget {
  static const double _minHeightWithIconAbove = 64;

  final MeetingsBarButtonLayout layout;
  final Widget icon;
  final String label;
  final VoidCallback? onTap;

  const MeetingsBarButton({
    required this.layout,
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = onTap == null
        ? theme.disabledColor
        : theme.colorScheme.onSurface;
    final (minHeight, padding, labelStyle) = switch (layout) {
      MeetingsBarButtonLayout.iconAboveLabel => (
        _minHeightWithIconAbove,
        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        theme.textTheme.labelMedium,
      ),
      MeetingsBarButtonLayout.iconBesideLabel => (
        kMinInteractiveDimension,
        const EdgeInsets.symmetric(horizontal: 12),
        theme.textTheme.titleMedium,
      ),
    };
    final labelText = Text(
      label,
      textAlign: TextAlign.center,
      style: labelStyle?.copyWith(color: foreground),
    );

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: padding,
            child: IconTheme.merge(
              data: IconThemeData(color: foreground),
              child: switch (layout) {
                MeetingsBarButtonLayout.iconAboveLabel => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 2,
                  children: [icon, labelText],
                ),

                MeetingsBarButtonLayout.iconBesideLabel => Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    icon,
                    Flexible(child: labelText),
                  ],
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

enum MeetingsBarButtonLayout { iconAboveLabel, iconBesideLabel }
