import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/auth/data/repos/access_change_cache_wiper.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';

class AccessChangeCacheWiperInit implements Initializer {
  const AccessChangeCacheWiperInit();

  @override
  Future<void>? initialize() {
    globalProviderContainer.read(AccessChangeCacheWiper.provider);

    return null;
  }
}
