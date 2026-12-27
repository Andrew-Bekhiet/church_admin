import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:riverpod/riverpod.dart';

class WebNavigationInit implements Initializer {
  const WebNavigationInit();

  @override
  Null initialize(Ref ref) {
    if (!kIsWeb) return;

    usePathUrlStrategy();
  }
}
