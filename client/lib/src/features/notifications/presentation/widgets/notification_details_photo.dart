import 'package:cached_network_image/cached_network_image.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide Notification;

class NotificationDetailsPhoto extends ConsumerWidget {
  final String imageUrl;
  const NotificationDetailsPhoto({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenSize = MediaQuery.sizeOf(context);
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);

    return CachedNetworkImage(
      imageUrl: imageUrl,
      useOldImageOnUrlChange: true,
      memCacheWidth: devicePixelRatio * screenSize.width * 85 ~/ 100,
      cacheManager: ref.read(baseCacheManagerProvider),
      progressIndicatorBuilder: (_, _, downloadProgress) => Center(
        child: CircularProgressIndicator(
          value: downloadProgress.progress,
        ),
      ),
    );
  }
}
