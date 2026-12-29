import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/core/widgets/splash_branding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ChurchAdminSplashScreen extends ConsumerStatefulWidget {
  const ChurchAdminSplashScreen({super.key});

  @override
  ConsumerState<ChurchAdminSplashScreen> createState() =>
      _ChurchAdminSplashScreenState();
}

class _ChurchAdminSplashScreenState
    extends ConsumerState<ChurchAdminSplashScreen> {
  Timer? _timeoutTimer;
  bool _showTimeoutMessage = false;

  @override
  void initState() {
    super.initState();
    // Add a timeout to show a message if the app gets stuck
    _timeoutTimer = Timer(const Duration(seconds: 15), () {
      if (!mounted) return;

      setState(() {
        _showTimeoutMessage = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ref.read(themingServiceProvider).theme,
      scaffoldMessengerKey: scaffoldMessengerKey,
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: const [
        Locale('ar', 'EG'),
      ],
      locale: const Locale('ar', 'EG'),
      title: 'St Mary Church',
      home: Scaffold(
        body: SplashBranding(
          footer: Center(
            child: Column(
              children: [
                RepaintBoundary(
                  child: CircularProgressIndicator(
                    constraints: BoxConstraints.tight(const Size(20, 20)),
                    strokeWidth: 2,
                  ),
                ),
                if (_showTimeoutMessage) ...[
                  const SizedBox(height: 16),
                  Text(
                    Translations.of(context).core.splash.loading,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    super.dispose();
  }
}
