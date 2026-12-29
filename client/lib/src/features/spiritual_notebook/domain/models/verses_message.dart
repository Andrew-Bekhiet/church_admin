import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_text.dart';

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
