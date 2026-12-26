part of 'package:church_admin/src/core/services/router/app_route.dart';

/// «نوتتي»: the servant's own notebook, behind the Core session.
class ServantNotebookRoute extends HomeChildRoute {
  static const String routePath = '/servant_notebook';

  @override
  String get path => routePath;

  const ServantNotebookRoute();

  @override
  Widget build(BuildContext context) {
    return const CoreSessionGate(
      loadingShape: NotebookSkeletonShape.notebook,
      title: 'نوتتي',
      child: ServantNotebookScreen(),
    );
  }
}
