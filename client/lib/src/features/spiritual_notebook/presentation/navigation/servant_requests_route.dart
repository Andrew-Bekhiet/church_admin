part of 'package:church_admin/src/core/services/router/app_route.dart';

/// «الطلبات», opened from the bell on home or a request push
/// (`coreLinkRequest`, `coreEditRequest`).
class ServantRequestsRoute extends HomeChildRoute {
  static const String routePath = '/servant_requests';

  @override
  String get path => routePath;

  const ServantRequestsRoute();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Translations.of(context).notebookRequests.title),
      ),
      body: const CoreSessionGate(
        loadingShape: NotebookSkeletonShape.cards,
        child: ServantRequestsScreen(),
      ),
    );
  }
}
