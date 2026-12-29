import 'package:church_admin/src/core/l10n/strings.g.dart';

extension RequestsInWords on int {
  /// This many requests, at least one.
  String get requestsInWords => t.notebookRequests.count(count: this);
}
