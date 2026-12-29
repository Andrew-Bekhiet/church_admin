part of 'package:church_admin/src/core/services/router/app_route.dart';

/// «المكتبة», opened from the drawer; it closes itself when the library is off
/// for the servant.
class ServantLibraryRoute extends HomeChildRoute {
  static const String routePath = '/servant_library';

  @override
  String get path => routePath;

  const ServantLibraryRoute();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Translations.of(context).notebookLibrary.title),
      ),
      body: CoreSessionGate(
        loadingShape: NotebookSkeletonShape.library,
        child: ServantLibraryScreen(
          onFeatureDisabled: () => unawaited(context.router<AppRoute>().pop()),
        ),
      ),
    );
  }
}
