import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';

class PackageInfoInit implements Initializer {
  const PackageInfoInit();

  @override
  Future<void> initialize() async {
    await globalProviderContainer.read(packageInfoPluginProvider.future);
  }
}
