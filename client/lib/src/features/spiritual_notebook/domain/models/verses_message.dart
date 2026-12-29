import 'package:church_admin/church_admin.dart';

class VersesMessage {
  final String typed;
  final bool isOwn;

  String? get written => switch (typed.asCoreKeeps) {
    final written when written.isNotEmpty && !isOwn => written,
    _ => null,
  };

  bool get isTooLong =>
      !isOwn && typed.coreLength > SplitVersesError.maxMessageLength;

  bool get isUnreadable => !isOwn && !typed.isPlainText;

  const VersesMessage(this.typed, {required this.isOwn});
}
