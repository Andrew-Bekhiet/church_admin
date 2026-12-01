import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantChildMedalsScreen extends StatefulWidget {
  final String firstName;
  final MedalCollection medals;

  const ServantChildMedalsScreen({
    required this.firstName,
    required this.medals,
    super.key,
  });

  @override
  State<ServantChildMedalsScreen> createState() =>
      _ServantChildMedalsScreenState();
}

class _ServantChildMedalsScreenState extends State<ServantChildMedalsScreen> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final notebookColors = ServantNotebookColors.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;
    final earned = _selectedCategory == null
        ? widget.medals.earned
        : widget.medals.earned
              .where((m) => m.category == _selectedCategory)
              .toList();
    final locked = _selectedCategory == null
        ? widget.medals.locked
        : widget.medals.locked
              .where((m) => m.category == _selectedCategory)
              .toList();
    final total = widget.medals.totalCount;
    final ratio = total > 0 ? widget.medals.earned.length / total : 0.0;
    final categories = {
      ...widget.medals.earned.map((m) => m.category),
      ...widget.medals.locked.map((m) => m.category),
    }.toList();

    return Scaffold(
      appBar: AppBar(title: Text('أوسمة ${widget.firstName}')),
      body: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 12,
          end: 16,
          bottom: 24,
        ),
        children: [
          Semantics(
            container: true,
            label: '${widget.medals.earned.length} من $total وسام مكتسب',
            child: Card.outlined(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      '${widget.medals.earned.length} من $total وسام',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                      color: notebookColors.warning,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                FilterChip(
                  selected: _selectedCategory == null,
                  label: const Text('الكل'),
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                for (final category in categories)
                  FilterChip(
                    selected: _selectedCategory == category,
                    label: Text(
                      NotebookItemCatalog.medalCategoryLabel(category),
                    ),
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: Column(
              key: ValueKey(_selectedCategory ?? 'all'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'الأوسمة المكتسبة (${earned.length})',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (earned.isEmpty)
                  Text(
                    'مفيش أوسمة مكتسبة في الفئة دي لسه.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  Card.outlined(
                    child: Column(
                      children: [
                        for (int i = 0; i < earned.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          Semantics(
                            container: true,
                            label:
                                'وسام مكتسب: ${earned[i].key}، ${NotebookItemCatalog.medalGradeLabel(earned[i].grade)}، بتاريخ ${earned[i].awardedOn}',
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: notebookColors.warning,
                                foregroundColor: notebookColors.onWarning,
                                child: const Icon(Symbols.workspace_premium),
                              ),
                              title: Text(earned[i].key),
                              subtitle: Text(
                                '${NotebookItemCatalog.medalGradeLabel(earned[i].grade)} · ${earned[i].awardedOn}',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  'الأوسمة القادمة (${locked.length})',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (locked.isNotEmpty)
                  Card.outlined(
                    child: Column(
                      children: [
                        for (int i = 0; i < locked.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          Semantics(
                            container: true,
                            label: _lockedMedalLabel(locked[i]),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    colorScheme.surfaceContainerHigh,
                                foregroundColor: colorScheme.onSurfaceVariant,
                                child: const Icon(Symbols.lock),
                              ),
                              title: Text(locked[i].key),
                              subtitle: locked[i].progress != null
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 4,
                                      children: [
                                        Text(
                                          'لحد دلوقتي ${locked[i].progress?.value ?? 0} من ${locked[i].progress?.goal ?? 0}',
                                        ),
                                        LinearProgressIndicator(
                                          value: locked[i].progress?.ratio ?? 0,
                                        ),
                                      ],
                                    )
                                  : Text(
                                      NotebookItemCatalog.medalGradeLabel(
                                        locked[i].grade,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _lockedMedalLabel(LockedMedal medal) {
    final progress = medal.progress;
    if (progress != null) {
      return 'وسام قادم: ${medal.key}، ${progress.value} من ${progress.goal}';
    }

    return 'وسام قادم: ${medal.key}، ${NotebookItemCatalog.medalGradeLabel(medal.grade)}';
  }
}
