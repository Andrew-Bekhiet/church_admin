import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantLeaderboardScreen extends StatefulWidget {
  final CoreCohort? cohort;

  const ServantLeaderboardScreen({this.cohort, super.key});

  @override
  State<ServantLeaderboardScreen> createState() =>
      _ServantLeaderboardScreenState();
}

class _ServantLeaderboardScreenState extends State<ServantLeaderboardScreen> {
  late final ServantLeaderboardCubit _cubit = ServantLeaderboardCubit(
    supervisionApi: globalProviderContainer.read(coreSupervisionApiProvider),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load(studyYear: widget.cohort?.studyYear));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الترتيب'),
          actions: [
            IconButton(
              tooltip: 'النقط بتتحسب إزاي؟',
              icon: const Icon(Symbols.help_outline),
              onPressed: () {
                final rules = _cubit.state.data?.rules;
                if (rules != null) _showRulesSheet(context, rules);
              },
            ),
          ],
        ),
        body: BlocBuilder<ServantLeaderboardCubit, ServantLeaderboardState>(
          builder: (context, state) {
            if (state.featureDisabled) {
              return const CoreStatusView(
                icon: Symbols.trophy,
                title: 'الترتيب غير مفعّل',
                subtitle: 'ميزة النقط والترتيب مقفولة حالياً للسنة دي.',
              );
            }

            final data = state.data;

            return RefreshIndicator(
              onRefresh: _cubit.load,
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
                children: [
                  if (data != null && data.studyYears.isNotEmpty) ...[
                    Text('السنة', style: textTheme.labelLarge),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final year in data.studyYears)
                          ChoiceChip(
                            selected: state.selectedStudyYear == year,
                            label: Text(
                              NotebookItemCatalog.studyYearLabel(year),
                            ),
                            onSelected: (_) =>
                                unawaited(_cubit.load(studyYear: year)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text('الفترة', style: textTheme.labelLarge),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        selected: state.period == 'year',
                        label: const Text('السنة (من النيروز)'),
                        onSelected: (_) =>
                            unawaited(_cubit.load(period: 'year')),
                      ),
                      ChoiceChip(
                        selected: state.period == 'month',
                        label: const Text('الشهر ده'),
                        onSelected: (_) =>
                            unawaited(_cubit.load(period: 'month')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (state.isLoading && data == null)
                    const Padding(
                      padding: EdgeInsetsDirectional.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (data == null || data.items.isEmpty)
                    const CoreStatusView(
                      icon: Symbols.trophy,
                      title: 'مفيش نقط مسجلة دلوقتي',
                      subtitle: 'أول ما المخدومين يعلّموا في نوتتهم هيظهر الترتيب هنا.',
                    )
                  else ...[
                    Card.filled(
                      color: colorScheme.primaryContainer.withValues(
                        alpha: 0.45,
                      ),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final entry in data.items.take(3))
                              Expanded(
                                child: InkWell(
                                  onTap: () => _showPartsSheet(context, entry),
                                  child: Column(
                                    spacing: 6,
                                    children: [
                                      CircleAvatar(
                                        radius: entry.rank == 1 ? 28 : 22,
                                        backgroundColor: entry.rank == 1
                                            ? ServantThemeColors.warning
                                            : colorScheme.primary,
                                        foregroundColor: Colors.white,
                                        child: Text('${entry.rank}'),
                                      ),
                                      Text(
                                        entry.name,
                                        style: textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        '${entry.points} نقطة',
                                        style: textTheme.labelMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'مشوار الكل',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card.outlined(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (int i = 0; i < data.items.length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            ListTile(
                              leading: CircleAvatar(
                                child: Text('${data.items[i].rank}'),
                              ),
                              title: Text(data.items[i].name),
                              trailing: Text(
                                '${data.items[i].points}',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onTap: () =>
                                  _showPartsSheet(context, data.items[i]),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showRulesSheet(BuildContext context, LeaderboardRules rules) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text(
                'النقط بتتحسب إزاي؟',
                style: TextTheme.of(context).titleLarge,
              ),
              ListTile(
                leading: const Icon(Symbols.check_circle),
                title: const Text('كل بند مكتمل'),
                trailing: Text('${rules.mark} نقطة'),
              ),
              ListTile(
                leading: const Icon(Symbols.wb_sunny),
                title: const Text('اليوم الكامل'),
                trailing: Text('${rules.completeDay} نقطة'),
              ),
              ListTile(
                leading: const Icon(Symbols.menu_book),
                title: const Text('كتاب مكتمل'),
                trailing: Text('${rules.finishedBook} نقطة'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPartsSheet(BuildContext context, LeaderboardEntry entry) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(entry.name, style: TextTheme.of(context).titleLarge),
              ListTile(
                title: Text('البنود (${entry.parts.itemsDone})'),
                trailing: Text('${entry.parts.itemsPoints} نقطة'),
              ),
              ListTile(
                title: Text('الأيام الكاملة (${entry.parts.completeDays})'),
                trailing: Text('${entry.parts.completeDaysPoints} نقطة'),
              ),
              ListTile(
                title: Text('الكتب (${entry.parts.books})'),
                trailing: Text('${entry.parts.booksPoints} نقطة'),
              ),
              if (entry.personRef case final ref? when widget.cohort != null)
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    unawaited(
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ServantChildScreen(
                            cohort: widget.cohort!,
                            person: ResolvedPersonInfo(
                              personRef: ref,
                              displayName: entry.name,
                              isCoreOnly: ref.startsWith(
                                CohortMemberSummary.corePersonPrefix,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  child: const Text('صفحة المخدوم'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}
