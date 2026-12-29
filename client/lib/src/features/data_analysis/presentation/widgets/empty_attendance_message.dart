import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class EmptyAttendanceMessage extends StatelessWidget {
  const EmptyAttendanceMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Text(
          'لا يوجد سجل حضور خلال هذه الفترة',
          key: EmptyAttendanceMessageKeys.message,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}

abstract final class EmptyAttendanceMessageKeys extends WidgetKeys {
  static const Key message = ValueKey((EmptyAttendanceMessageKeys, #message));
}
