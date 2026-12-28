part of 'package:church_admin/src/core/services/router/app_route.dart';

/// «حسابي» of the notebook: the servant's inbox, reminders, notification
/// preferences, followers and claim code, behind the Core session.
class ServantAccountRoute extends HomeChildRoute {
  static const String routePath = '/servant_account';

  @override
  String get path => routePath;

  const ServantAccountRoute();

  @override
  Widget build(BuildContext context) {
    return const CoreSessionGate(
      loadingShape: NotebookSkeletonShape.cards,
      title: 'حسابي',
      child: ServantAccountScreen(),
    );
  }
}
