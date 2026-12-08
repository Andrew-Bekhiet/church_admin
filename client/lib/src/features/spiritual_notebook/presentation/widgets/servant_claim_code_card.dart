import 'package:church_admin/church_admin.dart';
import 'package:flutter/services.dart';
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
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              'افتح نوتتي في تطبيق المخدوم',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'لو عندك تطبيق المخدوم (كولي أمر)، تقدر تفتح نوتتك كخادم هناك بكود صالح ١٠ دقائق.',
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
                  key: ServantAccountScreenKeys.claimCodeDisplay,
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
                            'صالح لحد الساعة ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(expiresAt.toLocal())).withArabicDigits}',
                            key: ServantAccountScreenKeys.claimCodeExpiry,
                          ),
                          null => null,
                        },
                        trailing: IconButton(
                          key: ServantAccountScreenKeys.copyClaimCodeButton,
                          tooltip: 'نسخ الكود',
                          icon: const Icon(Symbols.content_copy),
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: code.code),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم نسخ الكود')),
                            );
                          },
                        ),
                      ),
                      TextButton(
                        key: ServantAccountScreenKeys.newClaimCodeButton,
                        onPressed: isGenerating ? null : onGenerate,
                        child: const Text('اعرض كود جديد'),
                      ),
                    ],
                  ),
                ),
                null => FilledButton.tonal(
                  key: ServantAccountScreenKeys.generateClaimCodeButton,
                  onPressed: isGenerating ? null : onGenerate,
                  child: const Text('اعرض كود الربط'),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
