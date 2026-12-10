part of 'package:church_admin/src/core/services/router/app_route.dart';

/// «فصلي»: the selected cohort's people, follow-up and requests, behind the
/// Core session gate.
class ServantClassRoute extends HomeChildRoute {
  static const String routePath = '/servant_class';

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [];

  const ServantClassRoute();

  @override
  Widget build(BuildContext context) {
    return const ServantClassScreen();
  }
}
