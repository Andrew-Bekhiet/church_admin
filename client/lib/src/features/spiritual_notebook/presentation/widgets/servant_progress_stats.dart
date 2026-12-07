import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// The streak, the level and the tree, side by side.
class ServantProgressStats extends StatelessWidget {
  static const String _openProgressHint = 'اضغط لعرض تفاصيل شجرتك ومستواك';

  final ProgressSnapshot progress;

  /// The program's name for the current level (`levels.names`).
  final String? levelName;
  final ValueChanged<ProgressSnapshot>? onOpenProgress;

  const ServantProgressStats({
    required this.progress,
    this.levelName,
    this.onOpenProgress,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final openProgress = switch (onOpenProgress) {
      final open? => () => open(progress),
      null => null,
    };

    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: ServantStatCard(
            key: ServantNotebookScreenKeys.streakStat,
            value: '${progress.streak}',
            label: 'سلسلة الأيام',
          ),
        ),
        Expanded(
          child: ServantStatCard(
            key: ServantNotebookScreenKeys.levelStat,
            value: levelName ?? 'المستوى ${progress.level}',
            label:
                'الجزء ${progress.part} · ${progress.completeDays}/${progress.daysNeeded} يوم',
            semanticHint: _openProgressHint,
            onTap: openProgress,
          ),
        ),
        Expanded(
          child: ServantStatCard(
            key: ServantNotebookScreenKeys.treeStat,
            value: NotebookItemCatalog.treeShapeLabel(progress.tree.shape),
            label: progress.tree.thirst.state.arabicLabel,
            semanticHint: _openProgressHint,
            onTap: openProgress,
          ),
        ),
      ],
    );
  }
}
