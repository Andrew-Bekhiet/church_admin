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
  }) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) =>
        CohortInviteSheet(cohortName: cohortName, invite: invite),
  );

  final String cohortName;
  final CohortInvite invite;

  const CohortInviteSheet({
    required this.cohortName,
    required this.invite,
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
            'اللينك ده صالح لمدة ٣٠ يوم. اللي يدخل منه بينضم لفصلك على طول، فشاركه مع فصلك بس.',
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
                    data: invite.token,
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
                invite.token,
                key: CohortInviteSheetKeys.tokenDisplay,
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
                                  'انضم لفصل $cohortName في تطبيق النوتة:\n${invite.token}',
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
                    await Clipboard.setData(ClipboardData(text: invite.token));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ كود الدعوة')),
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
  static const Key tokenDisplay = ValueKey(
    (CohortInviteSheetKeys, #tokenDisplay),
  );
  static const Key shareButton = ValueKey(
    (CohortInviteSheetKeys, #shareButton),
  );
  static const Key copyButton = ValueKey((CohortInviteSheetKeys, #copyButton));
}
