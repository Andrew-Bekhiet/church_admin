import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class MeetingColorStripe extends StatelessWidget {
  static const double _width = 8;

  final Color? color;
  final Widget child;

  const MeetingColorStripe({
    required this.color,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: switch (color) {
            final color? => BorderSide(color: color, width: _width),
            null => BorderSide.none,
          },
        ),
      ),
      child: child,
    );
  }
}

abstract final class MeetingColorStripeKeys extends WidgetKeys {
  static Key selfFor(String meetingId) =>
      ValueKey((MeetingColorStripeKeys, #selfFor, meetingId));
}
