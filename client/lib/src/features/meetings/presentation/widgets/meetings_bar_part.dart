import 'package:material_ui/material_ui.dart';

class MeetingsBarPart extends StatelessWidget {
  static const double _minHeightWithIconAbove = 64;

  final MeetingsBarPartLayout layout;
  final Widget icon;
  final String label;
  final VoidCallback? onTap;

  const MeetingsBarPart({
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
      MeetingsBarPartLayout.iconAboveLabel => (
        _minHeightWithIconAbove,
        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        theme.textTheme.labelMedium,
      ),
      MeetingsBarPartLayout.iconBesideLabel => (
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
                MeetingsBarPartLayout.iconAboveLabel => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 2,
                  children: [icon, labelText],
                ),

                MeetingsBarPartLayout.iconBesideLabel => Row(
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

enum MeetingsBarPartLayout { iconAboveLabel, iconBesideLabel }
