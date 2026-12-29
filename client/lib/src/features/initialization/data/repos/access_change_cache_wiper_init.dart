import 'package:church_admin/src/features/auth/data/repos/access_change_cache_wiper.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:riverpod/riverpod.dart';

class AccessChangeCacheWiperInit implements Initializer {
  const AccessChangeCacheWiperInit();

  @override
  Future<void>? initialize(Ref ref) {
    ref.read(AccessChangeCacheWiper.provider);

    return null;
  }
}
