import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

abstract class SendMessageBulkAction extends BulkAction<Person> {
  String get openChatLabel;

  String get openFailedTitle;

  String get openFailedReason;

  String? get sendInsteadLabel => null;

  String? get reachedByLabel => null;

  SendMessageBulkAction? get fallback;

  const SendMessageBulkAction();

  MessageChannel createChannel();

  SendMessageBulkAction actionFor(Recipient recipient) =>
      switch ((recipient.usesFallbackChannel, fallback)) {
        (true, final fallback?) => fallback,
        _ => this,
      };

  @override
  Future<void> run(BuildContext context, Set<Person> selected) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) =>
              SendMessageScreen(persons: selected, action: this),
        ),
      );
}
