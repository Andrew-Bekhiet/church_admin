import 'dart:async';

import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_category_chips.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_sections.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medals_summary_card.dart';
import 'package:material_ui/material_ui.dart';

/// A profile's medals: the summary, the category chips and a grid per
/// category, each medal opening its details.
class ServantMemberMedalsScreen extends StatefulWidget {
  /// «أوسمتي» for the servant's own, «أوسمة <name>» for a member's.
  final String title;
  final MedalCollection medals;

  const ServantMemberMedalsScreen({
    required this.title,
    required this.medals,
    super.key,
  });

  @override
  State<ServantMemberMedalsScreen> createState() =>
      _ServantMemberMedalsScreenState();
}

class _ServantMemberMedalsScreenState extends State<ServantMemberMedalsScreen> {
  MedalCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final medals = widget.medals;
    final sections = medals.byCategory;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, key: ServantMemberMedalsScreenKeys.title),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 12,
          end: 16,
          bottom: 24,
        ),
        children: [
          ServantMedalsSummaryCard(medals: medals),
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 12),
            child: ServantMedalCategoryChips(
              categories: sections.keys.toList(),
              selected: _selectedCategory,
              onSelected: (category) =>
                  setState(() => _selectedCategory = category),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 12),
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : Durations.medium2,
              switchInCurve: Easing.standard,
              switchOutCurve: Easing.standard,
              child: ServantMedalSections(
                key: ValueKey(_selectedCategory),
                sections: {
                  for (final MapEntry(:key, :value) in sections.entries)
                    if (_selectedCategory == null || key == _selectedCategory)
                      key: value,
                },
                onOpen: (medal) =>
                    unawaited(ServantMedalSheet.show(context, medal: medal)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class ServantMemberMedalsScreenKeys extends WidgetKeys {
  static const Key title = ValueKey((ServantMemberMedalsScreenKeys, #title));
}
