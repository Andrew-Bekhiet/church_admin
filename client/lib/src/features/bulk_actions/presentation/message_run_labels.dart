import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_channel_labels.dart';

class MessageRunLabels {
  final MessageChannelLabels main;
  final MessageChannelLabels? fallback;

  const MessageRunLabels({required this.main, required this.fallback});

  MessageChannelLabels of(Recipient recipient) =>
      switch ((recipient.usesFallbackChannel, fallback)) {
        (true, final fallback?) => fallback,
        _ => main,
      };
}
