import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_cohort_kind_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/people_counted_words.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The cohort «فصلي» shows: its name, what kind it is and how many members
/// it has, the button to its rules («قانون الفصل») and the button to switch
/// to another.
class ServantCohortHeader extends StatelessWidget {
  static const double _besideNameFrom = 600;

  final CoreCohort cohort;

  /// How many members the Core follows in [cohort]; null until known.
  final int? memberCount;

  /// Null when the servant follows one cohort only.
  final VoidCallback? onPickCohort;

  /// Opens the cohort's rules; null while group rules are off. A group has
  /// no rule of its own and no button.
  final VoidCallback? onOpenRules;

  const ServantCohortHeader({
    required this.cohort,
    this.memberCount,
    this.onPickCohort,
    this.onOpenRules,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);

    final rules = switch ((
      onOpenRules,
      cohort.kind.rulesLabelIn(texts),
    )) {
      (final openRules?, final rulesLabel?) => (openRules, rulesLabel),
      _ => null,
    };

    final title = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          cohort.name,
          key: ServantCohortHeaderKeys.name,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          [
            texts.notebookClass.cohortKind(kind: cohort.kind),
            if (memberCount case final count?)
              count.peopleInWords([cohort.ownAudience]),
          ].join(texts.notebook.listSeparator),
          key: ServantCohortHeaderKeys.kindLine,
          style: textTheme.bodyMedium?.copyWith(
            color: ColorScheme.of(context).onSurfaceVariant,
          ),
        ),
      ],
    );
    final buttons = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (rules case (final openRules, final rulesLabel))
          OutlinedButton.icon(
            key: ServantCohortHeaderKeys.rulesButton,
            onPressed: openRules,
            icon: const Icon(Symbols.rule, size: 18),
            label: Text(rulesLabel),
          ),
        if (onPickCohort case final pickCohort?)
          FilledButton.tonalIcon(
            key: ServantCohortHeaderKeys.cohortSwitcher,
            onPressed: pickCohort,
            icon: const Icon(Symbols.swap_horiz, size: 18),
            label: Text(texts.notebook.actions.change),
          ),
      ],
    );

    // By the screen's width, not the text's: the count arriving widens the
    // text, and must not move the buttons.
    if (MediaQuery.sizeOf(context).width < _besideNameFrom) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [title, buttons],
      );
    }

    return Row(
      spacing: 12,
      children: [
        Expanded(child: title),
        buttons,
      ],
    );
  }
}

abstract final class ServantCohortHeaderKeys extends WidgetKeys {
  static const Key name = ValueKey((ServantCohortHeaderKeys, #name));
  static const Key kindLine = ValueKey((ServantCohortHeaderKeys, #kindLine));
  static const Key cohortSwitcher = ValueKey(
    (ServantCohortHeaderKeys, #cohortSwitcher),
  );
  static const Key rulesButton = ValueKey(
    (ServantCohortHeaderKeys, #rulesButton),
  );
}
