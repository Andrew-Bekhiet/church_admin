import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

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
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final medals = widget.medals;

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
          ServantMedalsSummaryCard(
            earnedCount: medals.earned.length,
            totalCount: medals.totalCount,
          ),
          const SizedBox(height: 12),
          ServantMedalCategoryChips(
            categories: {
              ...medals.earned.map((medal) => medal.category),
              ...medals.locked.map((medal) => medal.category),
            }.toList(),
            selected: _selectedCategory,
            onSelected: (category) =>
                setState(() => _selectedCategory = category),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : Durations.medium2,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: ServantMedalsList(
              key: ValueKey(_selectedCategory),
              earned: medals.earned
                  .where((medal) => _isShown(medal.category))
                  .toList(),
              locked: medals.locked
                  .where((medal) => _isShown(medal.category))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// Whether a medal of [category] shows: every category does until one is
  /// selected.
  bool _isShown(String category) =>
      _selectedCategory == null || category == _selectedCategory;
}

abstract final class ServantMemberMedalsScreenKeys extends WidgetKeys {
  static const Key title = ValueKey((ServantMemberMedalsScreenKeys, #title));

  static Key earnedFor(String medalKey) =>
      ValueKey((ServantMemberMedalsScreenKeys, #earnedFor, medalKey));

  static Key lockedFor(String medalKey) =>
      ValueKey((ServantMemberMedalsScreenKeys, #lockedFor, medalKey));

  static Key nameFor(String medalKey) =>
      ValueKey((ServantMemberMedalsScreenKeys, #nameFor, medalKey));
}
