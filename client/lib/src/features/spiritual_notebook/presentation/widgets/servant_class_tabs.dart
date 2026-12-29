import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_class_tab.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/requests_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_class_tab_label.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The tabs of the class page. The open tab stays open when the tabs change and it is
/// still among them. A closed tab does not open, and while one is closed no tab
/// is swiped to. A single tab shows without a bar.
class ServantClassTabs extends StatefulWidget {
  /// What each tab shows, in the order the tabs show.
  final Map<ServantClassTab, Widget> views;

  /// Opened first, and whenever the open tab goes away.
  final ServantClassTab initial;

  /// Shown as coming soon; they do not open.
  final Set<ServantClassTab> closedTabs;
  final int requestsCount;

  /// A tab the servant opened, by tap or by swipe, and the one he left.
  final void Function(ServantClassTab tab, {required ServantClassTab from})
  onOpened;

  const ServantClassTabs({
    required this.views,
    required this.initial,
    required this.closedTabs,
    required this.requestsCount,
    required this.onOpened,
    super.key,
  });

  @override
  State<ServantClassTabs> createState() => _ServantClassTabsState();
}

class _ServantClassTabsState extends State<ServantClassTabs>
    with TickerProviderStateMixin {
  static const double _sampleFontSize = 10;
  static const double _largeSampleFontSize = 13;

  late List<ServantClassTab> _tabs = widget.views.keys.toList();
  late ServantClassTab _open = widget.initial;
  late TabController _controller = _controllerOn(widget.initial);

  String get _requestsLabel {
    final texts = Translations.of(context).notebookClass;

    return switch (widget.requestsCount) {
      0 => texts.tab(tab: ServantClassTab.requests),
      final count => texts.requestsTab.count(count: count),
    };
  }

  String? get _spokenRequestsLabel {
    final count = widget.requestsCount;
    if (count == 0) return null;

    return Translations.of(
      context,
    ).notebookClass.requestsTab.semantics(requests: count.requestsInWords);
  }

  @override
  void didUpdateWidget(ServantClassTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    final tabs = widget.views.keys.toList();
    if (listEquals(tabs, _tabs)) return;
    final open = _tabs[_controller.index];
    final canStay = tabs.contains(open) && !widget.closedTabs.contains(open);
    _controller.dispose();
    _tabs = tabs;
    _open = canStay ? open : widget.initial;
    _controller = _controllerOn(_open);
  }

  TabController _controllerOn(ServantClassTab tab) {
    final controller = TabController(
      length: _tabs.length,
      initialIndex: _tabs.indexOf(tab),
      vsync: this,
    );

    return controller..addListener(_tellOpened);
  }

  void _tellOpened() {
    if (_controller.indexIsChanging) return;
    final tab = _tabs[_controller.index];
    if (tab == _open || widget.closedTabs.contains(tab)) return;
    final from = _open;
    _open = tab;
    widget.onOpened(tab, from: from);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookClass;

    if (widget.views.length == 1) return widget.views.values.single;
    final hasLargeText =
        MediaQuery.textScalerOf(context).scale(_sampleFontSize) >
        _largeSampleFontSize;

    return Column(
      children: [
        LayoutBuilder(
          builder: (_, constraints) {
            final isScrollable =
                hasLargeText || !_doLabelsFit(constraints.maxWidth);

            return TabBar(
              key: ServantClassTabsKeys.bar,
              controller: _controller,
              onTap: _goBackFromClosedTab,
              isScrollable: isScrollable,
              tabAlignment: isScrollable ? TabAlignment.start : null,
              tabs: [
                for (final tab in _tabs)
                  Tab(
                    key: ServantClassTabsKeys.tabFor(tab),
                    child: ServantClassTabLabel(
                      isShrunkToFit: !isScrollable,
                      child: switch (tab) {
                        _ when widget.closedTabs.contains(tab) => Row(
                          key: ServantClassTabsKeys.labelFor(tab),
                          mainAxisSize: MainAxisSize.min,
                          spacing: 6,
                          children: [
                            Text(texts.tab(tab: tab)),
                            const SpiritualNotebookTag.comingSoon(),
                          ],
                        ),
                        ServantClassTab.requests => Text(
                          _requestsLabel,
                          semanticsLabel: _spokenRequestsLabel,
                          key: ServantClassTabsKeys.labelFor(tab),
                        ),
                        _ => Text(
                          texts.tab(tab: tab),
                          key: ServantClassTabsKeys.labelFor(tab),
                        ),
                      },
                    ),
                  ),
              ],
            );
          },
        ),
        Expanded(
          child: TabBarView(
            controller: _controller,
            physics: widget.closedTabs.isEmpty
                ? null
                : const NeverScrollableScrollPhysics(),
            children: widget.views.values.toList(),
          ),
        ),
      ],
    );
  }

  // Whether tabs of equal width, [width] together, hold every label's words.
  bool _doLabelsFit(double width) {
    final texts = Translations.of(context).notebookClass;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    final style =
        TabBarTheme.of(context).labelStyle ?? TextTheme.of(context).titleSmall;
    final room = width / _tabs.length - kTabLabelPadding.horizontal;
    final doFit = _tabs.every((tab) {
      painter
        ..text = TextSpan(
          text: tab == ServantClassTab.requests
              ? _requestsLabel
              : texts.tab(tab: tab),
          style: style,
        )
        ..layout();

      return painter.width <= room;
    });
    painter.dispose();

    return doFit;
  }

  void _goBackFromClosedTab(int index) {
    if (widget.closedTabs.contains(_tabs[index])) {
      _controller.index = _controller.previousIndex;
    }
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }
}

abstract final class ServantClassTabsKeys extends WidgetKeys {
  static const Key bar = ValueKey((ServantClassTabsKeys, #bar));
  static Key labelFor(ServantClassTab tab) =>
      ValueKey((ServantClassTabsKeys, #labelFor, tab));

  static Key tabFor(ServantClassTab tab) =>
      ValueKey((ServantClassTabsKeys, #tabFor, tab));
}
