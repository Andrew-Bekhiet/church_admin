import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

/// «الطلبات»: a class's invite link on top, then the join and edit requests,
/// one section at a time.
class ServantRequestsContent extends StatelessWidget {
  /// Whether the requests are of all his classes rather than of one.
  final bool listsAllClasses;

  /// Null when he has no class to invite to.
  final Widget? invite;
  final ServantRequestsSection section;
  final int joinCount;
  final int editCount;
  final ValueChanged<ServantRequestsSection> onSectionChanged;
  final Future<void> Function() onRefresh;

  /// The requests of [section].
  final Widget requests;

  const ServantRequestsContent({
    required this.invite,
    required this.section,
    required this.joinCount,
    required this.editCount,
    required this.onSectionChanged,
    required this.onRefresh,
    required this.requests,
    required this.listsAllClasses,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookRequests;
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 12,
          end: 16,
          bottom: 24,
        ),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (listsAllClasses)
                Text(
                  texts.allClasses,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ?invite,
              SegmentedButton<ServantRequestsSection>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: ServantRequestsSection.join,
                    label: Text(
                      texts.sections.join(count: joinCount),
                      key: ServantRequestsContentKeys.sectionFor(
                        ServantRequestsSection.join,
                      ),
                    ),
                  ),
                  ButtonSegment(
                    value: ServantRequestsSection.edit,
                    label: Text(
                      texts.sections.edit(count: editCount),
                      key: ServantRequestsContentKeys.sectionFor(
                        ServantRequestsSection.edit,
                      ),
                    ),
                  ),
                ],
                selected: {section},
                onSelectionChanged: (selected) =>
                    onSectionChanged(selected.first),
              ),
              AnimatedSwitcher(
                duration: switchDuration,
                switchInCurve: Easing.standard,
                switchOutCurve: Easing.standard,
                child: KeyedSubtree(
                  key: ValueKey(section),
                  child: requests,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The two sections of «الطلبات».
enum ServantRequestsSection { join, edit }

abstract final class ServantRequestsContentKeys extends WidgetKeys {
  static Key sectionFor(ServantRequestsSection section) =>
      ValueKey((ServantRequestsContentKeys, #sectionFor, section));
}
