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
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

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
                padding: const EdgeInsetsDirectional.only(
                  start: 16,
                  top: 12,
                  end: 16,
                  bottom: 24,
                ),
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
                  AnimatedSwitcher(
                    duration: switchDuration,
                    switchInCurve: Easing.standard,
                    switchOutCurve: Easing.standard,
                    child: state.isLoading && data == null
                        ? const Padding(
                            key: ValueKey('loading'),
                            padding: EdgeInsetsDirectional.all(32),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : state.errorMessage != null && data == null
                        ? CoreStatusView(
                            key: const ValueKey('error'),
                            icon: Symbols.error_outline,
                            title: 'تعذر تحميل الترتيب',
                            subtitle: state.errorMessage ?? 'جرّب تاني.',
                            actionLabel: 'إعادة المحاولة',
                            onAction: () => unawaited(_cubit.load()),
                          )
                        : data == null || data.items.isEmpty
                        ? const CoreStatusView(
                            key: ValueKey('empty'),
                            icon: Symbols.trophy,
                            title: 'مفيش نقط مسجلة دلوقتي',
                            subtitle: 'أول ما المخدومين يعلّموا في نوتتهم هيظهر الترتيب هنا.',
                          )
                        : ServantLeaderboardBoard(
                            key: ValueKey(
                              'board_${state.period}_${state.selectedStudyYear}_${data.items.length}',
                            ),
                            data: data,
                            onEntryTap: (entry) =>
                                _showPartsSheet(context, entry),
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showRulesSheet(BuildContext context, LeaderboardRules rules) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsetsDirectional.only(
          start: 20,
          top: 4,
          end: 20,
          bottom: 28,
        ),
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
    );
  }

  void _showPartsSheet(BuildContext context, LeaderboardEntry entry) {
    final cohort = widget.cohort;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsetsDirectional.only(
          start: 20,
          top: 4,
          end: 20,
          bottom: 28,
        ),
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
            if (entry.personRef case final ref? when cohort != null)
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ServantChildScreen(
                        cohort: cohort,
                        person: ResolvedPersonInfo(
                          personRef: ref,
                          displayName: entry.name,
                          isCoreOnly: ref.startsWith(
                            CohortMemberSummary.corePersonPrefix,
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
    );
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}
