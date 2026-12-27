import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_tile.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

/// One light card per category, its medals in a grid of three.
class ServantMedalSections extends StatelessWidget {
  static const int _columns = 3;

  final Map<MedalCategory, List<Medal>> sections;
  final ValueChanged<Medal> onOpen;

  const ServantMedalSections({
    required this.sections,
    required this.onOpen,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final MapEntry(key: category, value: medals) in sections.entries)
          Card.outlined(
            key: ServantMedalSectionsKeys.sectionFor(category),
            color: colorScheme.surfaceContainerLowest,
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Text(
                          texts.notebookMedals.category(category: category),
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        texts.notebook.valueOfGoal(
                          value: medals
                              .whereType<EarnedMedal>()
                              .length
                              .inArabicDigits,
                          goal: medals.length.inArabicDigits,
                        ),
                        key: ServantMedalSectionsKeys.countFor(category),
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  for (final row in medals.slices(_columns))
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        for (final medal in row)
                          Expanded(
                            child: ServantMedalTile(
                              medal: medal,
                              onOpen: () => onOpen(medal),
                            ),
                          ),
                        ...List.filled(_columns - row.length, const Spacer()),
                      ],
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

abstract final class ServantMedalSectionsKeys extends WidgetKeys {
  static Key sectionFor(MedalCategory category) =>
      ValueKey((ServantMedalSectionsKeys, #sectionFor, category));

  /// «٢ من ٤»: the section's earned medals of all of them.
  static Key countFor(MedalCategory category) =>
      ValueKey((ServantMedalSectionsKeys, #countFor, category));
}
