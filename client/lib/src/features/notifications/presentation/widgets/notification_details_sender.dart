import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:material_ui/material_ui.dart' hide Notification;

class NotificationDetailsSender extends StatelessWidget {
  final Future<User?> senderDataFuture;
  const NotificationDetailsSender({
    required this.senderDataFuture,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: senderDataFuture,
      builder: (_, senderData) {
        if (senderData.error case final error?) {
          return ErrorWidget.builder(
            FlutterErrorDetails(exception: error),
          );
        }

        if (senderData.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator();
        }

        final sender = senderData.data;

        if (sender == null) {
          return const SizedBox();
        }

        return ViewableObjectWidget(
          sender,
          subtitle: const SizedBox(),
          isDense: true,
        );
      },
    );
  }
}
