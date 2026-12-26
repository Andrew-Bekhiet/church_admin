import 'package:church_admin/church_admin.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The tabs of the class page. The open tab stays open when the tabs change and it is
/// still among them. While follow-up is off its tab does not open, and no tab
/// is swiped to. A single tab shows without a bar.
class ServantClassTabs extends StatefulWidget {
  /// What each tab shows, in the order the tabs show.
  final Map<ServantClassTab, Widget> views;

  /// Opened first, and whenever the open tab goes away.
  final ServantClassTab initial;
  final bool isFollowUpOn;
  final int requestsCount;

  /// A tab the servant opened, by tap or by swipe, and the one he left.
  final void Function(ServantClassTab tab, {required ServantClassTab from})
  onOpened;

  const ServantClassTabs({
    required this.views,
    required this.initial,
    required this.isFollowUpOn,
    required this.requestsCount,
    required this.onOpened,
    super.key,
  });

  @override
  State<ServantClassTabs> createState() => _ServantClassTabsState();
}

class _ServantClassTabsState extends State<ServantClassTabs>
    with TickerProviderStateMixin {
  late List<ServantClassTab> _tabs = widget.views.keys.toList();
  late ServantClassTab _open = widget.initial;
  late TabController _controller = _controllerOn(widget.initial);

  String get _requestsLabel => switch (widget.requestsCount) {
    0 => ServantClassTab.requests.label,
    final count =>
      '${ServantClassTab.requests.label} (${count.inArabicDigits})',
  };

  String? get _spokenRequestsLabel {
    final count = widget.requestsCount;
    if (count == 0) return null;

    return '${ServantClassTab.requests.label}، ${count.requestsInWords}';
  }

  @override
  void didUpdateWidget(ServantClassTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    final tabs = widget.views.keys.toList();
    if (listEquals(tabs, _tabs)) return;
    final open = _tabs[_controller.index];
    final canStay =
        tabs.contains(open) &&
        (open != ServantClassTab.followUp || widget.isFollowUpOn);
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
    if (tab == _open ||
        (tab == ServantClassTab.followUp && !widget.isFollowUpOn)) {
      return;
    }
    final from = _open;
    _open = tab;
    widget.onOpened(tab, from: from);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.views.length == 1) return widget.views.values.single;
    final hasLargeText = MediaQuery.textScalerOf(context).scale(10) > 13;

    return Column(
      children: [
        TabBar(
          key: ServantClassTabsKeys.bar,
          controller: _controller,
          onTap: _keepFollowUpClosed,
          isScrollable: hasLargeText,
          tabAlignment: hasLargeText ? TabAlignment.start : null,
          tabs: [
            for (final tab in _tabs)
              Tab(
                key: ServantClassTabsKeys.tabFor(tab),
                child: ServantClassTabLabel(
                  isShrunkToFit: !hasLargeText,
                  child: switch (tab) {
                    ServantClassTab.followUp when !widget.isFollowUpOn => Row(
                      key: ServantClassTabsKeys.labelFor(tab),
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Text(tab.label),
                        const SpiritualNotebookTag.comingSoon(),
                      ],
                    ),
                    ServantClassTab.requests => Text(
                      _requestsLabel,
                      semanticsLabel: _spokenRequestsLabel,
                      key: ServantClassTabsKeys.labelFor(tab),
                    ),
                    _ => Text(
                      tab.label,
                      key: ServantClassTabsKeys.labelFor(tab),
                    ),
                  },
                ),
              ),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _controller,
            physics: widget.isFollowUpOn
                ? null
                : const NeverScrollableScrollPhysics(),
            children: widget.views.values.toList(),
          ),
        ),
      ],
    );
  }

  void _keepFollowUpClosed(int index) {
    if (_tabs[index] == ServantClassTab.followUp && !widget.isFollowUpOn) {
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
