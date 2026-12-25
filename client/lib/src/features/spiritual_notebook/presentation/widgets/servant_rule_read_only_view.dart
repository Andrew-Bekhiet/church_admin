import 'package:church_admin/church_admin.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class ServantRuleReadOnlyView extends StatefulWidget {
  final List<RuleWeekday> weekdays;

  /// The cohorts the app holds: they say whether the cohort an item comes
  /// from is a class or a service.
  final List<CoreCohort> knownCohorts;

  const ServantRuleReadOnlyView({
    required this.weekdays,
    this.knownCohorts = const [],
    super.key,
  });

  @override
  State<ServantRuleReadOnlyView> createState() =>
      _ServantRuleReadOnlyViewState();
}

class _ServantRuleReadOnlyViewState extends State<ServantRuleReadOnlyView> {
  /// Null is the whole week.
  int? _weekday;

  @override
  void didUpdateWidget(ServantRuleReadOnlyView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(widget.weekdays, oldWidget.weekdays)) _weekday = null;
  }

  @override
  Widget build(BuildContext context) {
    final entries = RuleWeek.of(widget.weekdays).entriesOn(_weekday);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        RuleDayStrip(
          selected: _weekday,
          onSelected: (day) => setState(() => _weekday = day),
        ),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 24),
            child: Text(
              'مفيش بنود هنا.',
              key: ServantRuleReadOnlyViewKeys.empty,
              style: TextTheme.of(context).bodyLarge,
              textAlign: TextAlign.center,
            ),
          )
        else
          RuleSectionsView.read(
            entries: entries,
            knownCohorts: widget.knownCohorts,
          ),
      ],
    );
  }
}

abstract final class ServantRuleReadOnlyViewKeys extends WidgetKeys {
  static const Key empty = ValueKey((ServantRuleReadOnlyViewKeys, #empty));
}
