import 'package:church_admin/church_admin.dart';

/// Each of [services] is covered both as a whole and by study year.
class MixedServiceScopesException implements Exception {
  final List<Service> services;

  const MixedServiceScopesException(this.services);
}
