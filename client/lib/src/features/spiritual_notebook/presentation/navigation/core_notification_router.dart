import 'package:church_admin/church_admin.dart';

class CoreNotificationRouter {
  /// Opens the screen a Core push is about (its `code` starts with `core`)
  /// instead of Church Admin's notification dialog, and returns true. No
  /// Core push has a screen yet, so every push stays with the dialog; each
  /// screen claims the codes it opens when it is added.
  static bool maybeOpenFor(Notification notification) => false;
}
