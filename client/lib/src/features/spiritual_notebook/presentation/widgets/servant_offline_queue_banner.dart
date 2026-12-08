import 'package:church_admin/church_admin.dart';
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
              key: ServantNotebookScreenKeys.offlineQueueBanner,
              padding: const EdgeInsetsDirectional.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Card.filled(
                  color: notebookColors.warningContainer,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(10),
                    child: Text(
                      'فيه ${queuedMarksCount.inArabicDigits} علامة محفوظة وهتتبعت أول ما النت يرجع',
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
