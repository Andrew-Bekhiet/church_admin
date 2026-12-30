import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/session_replay_mask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ServantInviteLinkCard extends StatelessWidget {
  static const double _minButtonHeight = 48;
  static const double _qrSize = 200;
  static const Color _qrBackground = Color(0xFFFFFFFF);
  static const Color _qrForeground = Color(0xFF111827);

  final String className;
  final String link;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final String? expiresText;

  const ServantInviteLinkCard({
    required this.className,
    required this.link,
    required this.onCopy,
    required this.onShare,
    this.expiresText,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return Card.outlined(
      key: ServantInviteLinkCardKeys.self,
      color: colorScheme.surfaceContainerLowest,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  texts.notebookRequests.invite.title,
                  key: ServantInviteLinkCardKeys.title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  className,
                  key: ServantInviteLinkCardKeys.className,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                if (expiresText case final expires? when expires.isNotEmpty)
                  Text(
                    expires,
                    key: ServantInviteLinkCardKeys.expiresText,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            Center(
              child: Card.outlined(
                color: _qrBackground,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(16),
                  child: Semantics(
                    label: texts.notebookRequests.invite.qrSemantics(
                      className: className,
                    ),
                    image: true,
                    excludeSemantics: true,
                    child: SessionReplayMask(
                      child: QrImageView(
                        key: ServantInviteLinkCardKeys.qrCode,
                        data: link,
                        size: _qrSize,
                        backgroundColor: _qrBackground,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: _qrForeground,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: _qrForeground,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: ServantInviteLinkCardKeys.copyButton,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, _minButtonHeight),
                      foregroundColor: colorScheme.onSurface,
                    ),
                    onPressed: onCopy,
                    icon: const Icon(Symbols.content_copy),
                    label: Text(texts.notebook.actions.copy),
                  ),
                ),
                Expanded(
                  child: FilledButton.icon(
                    key: ServantInviteLinkCardKeys.shareButton,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, _minButtonHeight),
                    ),
                    onPressed: onShare,
                    icon: const Icon(Symbols.share),
                    label: Text(texts.notebook.actions.share),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class ServantInviteLinkCardKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantInviteLinkCardKeys, #self));
  static const Key title = ValueKey((ServantInviteLinkCardKeys, #title));
  static const Key className = ValueKey(
    (ServantInviteLinkCardKeys, #className),
  );
  static const Key expiresText = ValueKey(
    (ServantInviteLinkCardKeys, #expiresText),
  );
  static const Key qrCode = ValueKey((ServantInviteLinkCardKeys, #qrCode));
  static const Key copyButton = ValueKey(
    (ServantInviteLinkCardKeys, #copyButton),
  );
  static const Key shareButton = ValueKey(
    (ServantInviteLinkCardKeys, #shareButton),
  );
}
