import 'package:church_admin/src/core/l10n/strings.g.dart';

/// Why a message a servant wrote (an encouragement, a rejection reason)
/// cannot be sent.
enum ServantMessageError {
  tooLong;

  static String messageOf(ServantMessageError error) => error.message;

  String get message => t.notebook.messageError(error: this);
}
