import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../test_provider_scope.dart';

abstract final class HomeWidgetPump {
  static Future<void> pump(WidgetTester tester, Widget child) {
    return tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp(
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: const [Locale('ar', 'EG')],
            locale: const Locale('ar', 'EG'),
            theme: ThemingService.getDefault(
              isDark: false,
              greatFeastTheme: false,
            ),
            debugShowCheckedModeBanner: false,
            home: Scaffold(body: Center(child: child)),
          ),
        ),
      ),
    );
  }
}
