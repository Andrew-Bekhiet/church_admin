import 'package:church_admin/src/features/meetings/domain/models/service.dart';

class MixedServiceScopesException implements Exception {
  final List<Service> services;

  const MixedServiceScopesException(this.services);
}
