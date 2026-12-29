import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../test_provider_scope.dart';

abstract final class HomeWidgetPump {
  static Future<void> pump(WidgetTester tester, Widget child) {
    return tester.pumpWidget(
      TestProviderScope(
        child: MaterialApp(
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('ar', 'EG')],
          locale: const Locale('ar', 'EG'),
          theme: ThemingService.getDefault(
            isDarkOverride: false,
            greatFeastThemeOverride: false,
          ),
          debugShowCheckedModeBanner: false,
          home: Scaffold(body: Center(child: child)),
        ),
      ),
    );
  }
}
