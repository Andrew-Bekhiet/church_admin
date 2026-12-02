import 'package:church_admin/church_admin.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantClaimCodeCard extends StatelessWidget {
  final VoidCallback onGenerate;
  final ClaimCodeResult? claimCode;

  const ServantClaimCodeCard({
    required this.onGenerate,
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
                  child: ListTile(
                    contentPadding: EdgeInsetsDirectional.zero,
                    title: SelectableText(
                      code.code,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    trailing: IconButton(
                      key: ServantAccountScreenKeys.copyClaimCodeButton,
                      tooltip: 'نسخ الكود',
                      icon: const Icon(Symbols.content_copy),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: code.code));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ الكود')),
                        );
                      },
                    ),
                  ),
                ),
                null => FilledButton.tonal(
                  key: ServantAccountScreenKeys.generateClaimCodeButton,
                  onPressed: onGenerate,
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
