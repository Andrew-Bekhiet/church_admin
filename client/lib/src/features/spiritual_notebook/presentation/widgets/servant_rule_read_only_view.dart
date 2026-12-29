import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_day_strip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class ServantRuleReadOnlyView extends StatefulWidget {
  final List<RuleWeekday> weekdays;

  /// The cohorts the app holds: they say whether the cohort an item comes
  /// from is a class or a service.
  final List<CoreCohort> knownCohorts;

  /// Whether the items he added stand elsewhere, out of the whole week.
  final bool hidesOwnItems;

  /// Whether the reader is the one whose rule it is.
  final bool isReadersOwn;

  final CairoDay? today;

  const ServantRuleReadOnlyView({
    required this.weekdays,
    this.knownCohorts = const [],
    this.hidesOwnItems = false,
    this.isReadersOwn = false,
    this.today,
    super.key,
  });

  @override
  State<ServantRuleReadOnlyView> createState() =>
      _ServantRuleReadOnlyViewState();
}

class _ServantRuleReadOnlyViewState extends State<ServantRuleReadOnlyView> {
  CoreWeekday? _pickedDay;

  @override
  void didUpdateWidget(ServantRuleReadOnlyView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(widget.weekdays, oldWidget.weekdays)) _pickedDay = null;
  }

  @override
  Widget build(BuildContext context) {
    final week = RuleWeek.of(widget.weekdays);
    final entries =
        (widget.hidesOwnItems && _pickedDay == null
                ? week.withoutOwnItems()
                : week)
            .entriesOn(_pickedDay);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        RuleDayStrip(
          selected: _pickedDay,
          onSelected: (day) => setState(() => _pickedDay = day),
        ),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 24),
            child: Text(
              Translations.of(context).notebookRules.header.empty,
              key: ServantRuleReadOnlyViewKeys.empty,
              style: TextTheme.of(context).bodyLarge,
              textAlign: TextAlign.center,
            ),
          )
        else
          RuleSectionsView.readOnly(
            entries: entries,
            knownCohorts: widget.knownCohorts,
            isReadersOwn: widget.isReadersOwn,
            today: widget.today,
          ),
      ],
    );
  }
}

abstract final class ServantRuleReadOnlyViewKeys extends WidgetKeys {
  static const Key empty = ValueKey((ServantRuleReadOnlyViewKeys, #empty));
}
