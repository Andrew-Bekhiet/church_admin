import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart' as p;
import 'package:riverpod/riverpod.dart';

class LegacyTileCacheDeletionInit implements Initializer {
  const LegacyTileCacheDeletionInit();

  @override
  Future<void> initialize(Ref ref) async {
    if (kIsWeb) return;

    final fileSystem = ref.read(fileSystemProvider);
    final documentsDirectory = await p.getApplicationDocumentsDirectory();
    final legacyTileCacheDirectory = fileSystem.directory(
      fileSystem.path.join(documentsDirectory.path, 'fmtc'),
    );

    if (!await legacyTileCacheDirectory.exists()) return;

    await legacyTileCacheDirectory.delete(recursive: true);
  }
}
