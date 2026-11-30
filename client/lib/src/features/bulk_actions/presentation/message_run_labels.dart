import 'package:church_admin/church_admin.dart';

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
