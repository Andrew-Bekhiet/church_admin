import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

import 'test_provider_scope.dart';

class RouterTestApp extends StatelessWidget {
  final RouterConfig<Object> router;

  const RouterTestApp({required this.router, super.key});

  @override
  Widget build(BuildContext context) => TestProviderScope(
    child: TranslationProvider(child: MaterialApp.router(routerConfig: router)),
  );
}
