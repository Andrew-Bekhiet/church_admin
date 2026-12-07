import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

class CohortInviteSheet extends StatelessWidget {
  static Future<void> show(
    BuildContext context, {
    required String cohortName,
    required CohortInvite invite,
    required String link,
  }) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => CohortInviteSheet(
      cohortName: cohortName,
      invite: invite,
      link: link,
    ),
  );

  final String cohortName;
  final CohortInvite invite;

  /// What the QR code, the share and the copy carry: the link that opens
  /// the makhdoum app's join form, or the bare token when no link host is
  /// set.
  final String link;

  const CohortInviteSheet({
    required this.cohortName,
    required this.invite,
    required this.link,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.only(
        start: 20,
        top: 4,
        end: 20,
        bottom: 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('لينك دعوة $cohortName', style: textTheme.titleLarge),
          Text(
            [
              'اللي يدخل من اللينك ده بينضم لفصلك على طول، فشاركه مع فصلك بس.',
              if (invite.expiresAt case final expiresAt?)
                'صالح لحد ${CairoDay.of(expiresAt).wire}.',
            ].join(' '),
            key: CohortInviteSheetKeys.validity,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Center(
            child: Card.outlined(
              color: const Color(0xFFFFFFFF),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Semantics(
                  label: 'رمز QR لدعوة $cohortName',
                  image: true,
                  excludeSemantics: true,
                  child: QrImageView(
                    key: CohortInviteSheetKeys.qrCode,
                    data: link,
                    size: 200,
                    backgroundColor: const Color(0xFFFFFFFF),
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Color(0xFF111827),
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Card.outlined(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(14),
              child: SelectableText(
                link,
                key: CohortInviteSheetKeys.linkDisplay,
                textDirection: TextDirection.ltr,
                style: textTheme.bodySmall,
                maxLines: 3,
              ),
            ),
          ),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: CohortInviteSheetKeys.shareButton,
                  onPressed: () {
                    unawaited(
                      SharePlus.instance
                          .share(
                            ShareParams(
                              text:
                                  'انضم لفصل $cohortName في تطبيق النوتة:\n$link',
                            ),
                          )
                          .catchError((Object _) => ShareResult.unavailable),
                    );
                  },
                  icon: const Icon(Symbols.share),
                  label: const Text('مشاركة'),
                ),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  key: CohortInviteSheetKeys.copyButton,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: link));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ لينك الدعوة')),
                    );
                  },
                  icon: const Icon(Symbols.content_copy),
                  label: const Text('نسخ'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

abstract final class CohortInviteSheetKeys extends WidgetKeys {
  static const Key qrCode = ValueKey((CohortInviteSheetKeys, #qrCode));
  static const Key linkDisplay = ValueKey(
    (CohortInviteSheetKeys, #linkDisplay),
  );
  static const Key validity = ValueKey((CohortInviteSheetKeys, #validity));
  static const Key shareButton = ValueKey(
    (CohortInviteSheetKeys, #shareButton),
  );
  static const Key copyButton = ValueKey((CohortInviteSheetKeys, #copyButton));
}
