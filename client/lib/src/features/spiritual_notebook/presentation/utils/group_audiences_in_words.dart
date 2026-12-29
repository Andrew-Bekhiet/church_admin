import 'package:church_admin/church_admin.dart';

extension GroupAudiencesInWords on Iterable<GroupAudience> {
  /// «المخدومين والخدام»; none for no audience.
  String? get inWords =>
      isEmpty ? null : map((audience) => audience.label).join(' و');
}
