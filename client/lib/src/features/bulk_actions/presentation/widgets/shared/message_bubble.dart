import 'package:material_ui/material_ui.dart';

class MessageBubble extends StatelessWidget {
  final Widget child;
  final bool isDimmed;

  const MessageBubble({required this.child, this.isDimmed = false, super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: isDimmed
            ? colorScheme.surfaceContainerHighest
            : colorScheme.surfaceContainerLowest,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.only(
            topStart: Radius.circular(14),
            topEnd: Radius.circular(14),
            bottomStart: Radius.circular(4),
            bottomEnd: Radius.circular(14),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: DefaultTextStyle.merge(
          style: TextTheme.of(context).bodyLarge?.copyWith(
            color: isDimmed
                ? colorScheme.onSurfaceVariant
                : colorScheme.onSurface,
          ),
          child: child,
        ),
      ),
    );
  }
}
