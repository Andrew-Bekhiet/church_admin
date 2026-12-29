import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/claim_code_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_button_label.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantClaimCodeCard extends StatelessWidget {
  final VoidCallback onGenerate;
  final ClaimCodeResult? claimCode;

  /// A code is on its way: the buttons wait for it.
  final bool isGenerating;

  const ServantClaimCodeCard({
    required this.onGenerate,
    this.isGenerating = false,
    this.claimCode,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookAccount;
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return Card.outlined(
      color: colorScheme.surfaceContainerLowest,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              texts.claimCode.title,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              texts.claimCode.explanation,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            AnimatedSwitcher(
              duration: switchDuration,
              switchInCurve: Easing.standard,
              switchOutCurve: Easing.standard,
              child: switch (claimCode) {
                final code? => Semantics(
                  key: ServantClaimCodeCardKeys.code,
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsetsDirectional.zero,
                        title: SelectableText(
                          code.code,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: switch (code.expiresAt) {
                          final expiresAt? => Text(
                            texts.claimCode.validUntil(
                              time: DateFormat.jm('ar_EG')
                                  .format(expiresAt.toLocal()),
                            ),
                            key: ServantClaimCodeCardKeys.expiry,
                          ),
                          null => null,
                        },
                        trailing: IconButton(
                          key: ServantClaimCodeCardKeys.copyButton,
                          tooltip: texts.claimCode.copy,
                          icon: const Icon(Symbols.content_copy),
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: code.code),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(texts.claimCode.copied)),
                            );
                          },
                        ),
                      ),
                      TextButton(
                        key: ServantClaimCodeCardKeys.newCodeButton,
                        onPressed: isGenerating ? null : onGenerate,
                        child: ServantProgressButtonLabel.keepingSize(
                          label: texts.claimCode.showNew,
                          isInProgress: isGenerating,
                          progressKey: ServantClaimCodeCardKeys.progress,
                        ),
                      ),
                    ],
                  ),
                ),
                null => FilledButton.tonal(
                  key: ServantClaimCodeCardKeys.generateButton,
                  onPressed: isGenerating ? null : onGenerate,
                  child: ServantProgressButtonLabel.keepingSize(
                    label: texts.claimCode.show,
                    isInProgress: isGenerating,
                    progressKey: ServantClaimCodeCardKeys.progress,
                  ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class ServantClaimCodeCardKeys extends WidgetKeys {
  static const Key code = ValueKey((ServantClaimCodeCardKeys, #code));
  static const Key expiry = ValueKey((ServantClaimCodeCardKeys, #expiry));
  static const Key copyButton = ValueKey(
    (ServantClaimCodeCardKeys, #copyButton),
  );
  static const Key newCodeButton = ValueKey(
    (ServantClaimCodeCardKeys, #newCodeButton),
  );
  static const Key progress = ValueKey((ServantClaimCodeCardKeys, #progress));
  static const Key generateButton = ValueKey(
    (ServantClaimCodeCardKeys, #generateButton),
  );
}
