import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Says how many marks wait for the network; nothing when none wait.
class ServantOfflineQueueBanner extends StatelessWidget {
  final int queuedMarksCount;

  const ServantOfflineQueueBanner({required this.queuedMarksCount, super.key});

  @override
  Widget build(BuildContext context) {
    final notebookColors = SpiritualNotebookColors.of(context);

    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Durations.medium2,
      switchInCurve: Easing.standard,
      switchOutCurve: Easing.standard,
      child: queuedMarksCount > 0
          ? Padding(
              key: ServantOfflineQueueBannerKeys.self,
              padding: const EdgeInsetsDirectional.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Card.filled(
                  color: notebookColors.warningContainer,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(10),
                    child: Text(
                      Translations.of(context).notebookDay.offlineBanner
                          .queuedMarks(count: queuedMarksCount.inArabicDigits),
                      style: TextTheme.of(context).bodySmall?.copyWith(
                        color: notebookColors.onWarningContainer,
                      ),
                    ),
                  ),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

abstract final class ServantOfflineQueueBannerKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantOfflineQueueBannerKeys, #self));
}
