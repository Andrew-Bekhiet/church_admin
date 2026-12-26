import 'package:church_admin/church_admin.dart';

class MixedServiceScopesException implements Exception {
  final List<Service> services;

  const MixedServiceScopesException(this.services);
}
