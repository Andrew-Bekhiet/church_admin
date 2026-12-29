import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meetings_bar_button.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingsBarHeader extends StatelessWidget {
  static const double _oneRowWidthAtDefaultTextSize = 300;
  static const VerticalDivider _divider = VerticalDivider(
    width: 1,
    indent: 12,
    endIndent: 12,
  );

  final Widget? attendanceButton;
  final int activeCount;
  final bool showsMeetings;
  final bool isExpanded;
  final Animation<double> expansion;
  final VoidCallback onOpenStatistics;
  final VoidCallback? onToggleMeetings;

  const MeetingsBarHeader({
    required this.attendanceButton,
    required this.activeCount,
    required this.showsMeetings,
    required this.isExpanded,
    required this.expansion,
    required this.onOpenStatistics,
    required this.onToggleMeetings,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings.meetingsBar;
    final attendanceButton = this.attendanceButton;
    final layout = attendanceButton == null
        ? MeetingsBarButtonLayout.iconBesideLabel
        : MeetingsBarButtonLayout.iconAboveLabel;
    final statistics = MeetingsBarButton(
      key: MeetingsBarHeaderKeys.statistics,
      layout: layout,
      icon: const Icon(Symbols.query_stats),
      label: texts.statistics,
      onTap: onOpenStatistics,
    );
    final meetings = showsMeetings
        ? Semantics(
            expanded: isExpanded,
            child: MeetingsBarButton(
              key: MeetingsBarHeaderKeys.meetings,
              layout: layout,
              icon: RotationTransition(
                turns: expansion.drive(Tween(begin: 0, end: 0.5)),
                child: const Icon(Symbols.expand_more),
              ),
              label: activeCount == 0
                  ? texts.meetings
                  : texts.meetingsCount(count: activeCount),
              onTap: onToggleMeetings,
            ),
          )
        : null;

    if (attendanceButton == null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: statistics),
          if (meetings != null) Flexible(child: meetings),
        ],
      );
    }

    final labelSize =
        TextTheme.of(context).labelMedium?.fontSize ?? kDefaultFontSize;
    final labelEnlargement =
        MediaQuery.textScalerOf(context).scale(labelSize) / labelSize;

    return LayoutBuilder(
      builder: (_, constraints) {
        final fitsOneRow =
            constraints.maxWidth >=
            _oneRowWidthAtDefaultTextSize * labelEnlargement;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!fitsOneRow) attendanceButton,
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (fitsOneRow) ...[
                    Expanded(child: attendanceButton),
                    statistics,
                    if (meetings != null) ...[_divider, meetings],
                  ] else ...[
                    Expanded(child: statistics),
                    if (meetings != null) ...[
                      _divider,
                      Expanded(child: meetings),
                    ],
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

abstract final class MeetingsBarHeaderKeys extends WidgetKeys {
  static const Key attendance = ValueKey((
    MeetingsBarHeaderKeys,
    #attendance,
  ));
  static const Key statistics = ValueKey((MeetingsBarHeaderKeys, #statistics));
  static const Key meetings = ValueKey((MeetingsBarHeaderKeys, #meetings));
}
