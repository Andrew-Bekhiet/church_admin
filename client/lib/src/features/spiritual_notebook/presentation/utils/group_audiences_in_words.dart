import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';

extension GroupAudiencesInWords on Iterable<GroupAudience> {
  /// «المخدومين والخدام»; none for no audience.
  String? get inWords =>
      isEmpty ? null : map((audience) => audience.label).join(' و');
}
