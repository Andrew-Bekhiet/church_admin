import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «الترتيب»: the points board of a school year.
class ServantLeaderboardScreen extends StatefulWidget {
  /// The cohort it was opened from; its school year is shown first.
  final CoreCohort? cohort;

  /// Told when the board of [cohort]'s school year is off, before the screen
  /// closes.
  final VoidCallback? onFeatureDisabled;

  const ServantLeaderboardScreen({
    this.cohort,
    this.onFeatureDisabled,
    super.key,
  });

  @override
  State<ServantLeaderboardScreen> createState() =>
      _ServantLeaderboardScreenState();
}

class _ServantLeaderboardScreenState extends State<ServantLeaderboardScreen> {
  late final ServantLeaderboardCubit _cubit = ServantLeaderboardCubit(
    studyYear: widget.cohort?.studyYear,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<ServantLeaderboardCubit, ServantLeaderboardState>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: const Text('الترتيب'),
            actions: [
              if (state case ServantLeaderboardLoaded(
                data: LeaderboardData(:final rules?),
              ))
                IconButton(
                  key: ServantLeaderboardScreenKeys.rulesButton,
                  tooltip: 'النقط بتتحسب إزاي؟',
                  icon: const Icon(Symbols.help_outline),
                  onPressed: () => _showRulesSheet(context, rules),
                ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                top: 12,
                end: 16,
                bottom: 24,
              ),
              children: [
                ServantLeaderboardFilters(
                  studyYears: state.studyYears,
                  studyYear: state.studyYear,
                  period: state.period,
                  onStudyYearSelected: (year) =>
                      unawaited(_load(studyYear: year)),
                  onPeriodSelected: (period) =>
                      unawaited(_load(period: period)),
                ),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: switchDuration,
                  switchInCurve: Easing.standard,
                  switchOutCurve: Easing.standard,
                  child: switch (state) {
                    ServantLeaderboardLoading() => const Padding(
                      key: ServantLeaderboardScreenKeys.loading,
                      padding: EdgeInsetsDirectional.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    ServantLeaderboardComingSoon() =>
                      CoreStatusView.followUpComingSoon(
                        key: ServantLeaderboardScreenKeys.comingSoon,
                      ),
                    ServantLeaderboardFeatureDisabled() => const CoreStatusView(
                      key: ServantLeaderboardScreenKeys.featureDisabled,
                      icon: Symbols.trophy,
                      title: 'الترتيب غير مفعّل',
                      subtitle: 'ميزة النقط والترتيب مقفولة حالياً للسنة دي.',
                    ),
                    ServantLeaderboardLoadFailed(:final error) =>
                      CoreStatusView.retryableError(
                        key: ServantLeaderboardScreenKeys.loadFailed,
                        title: 'تعذر تحميل الترتيب',
                        message: error.userMessage,
                        onRetry: () => unawaited(_load()),
                      ),
                    ServantLeaderboardLoaded(:final data)
                        when data.items.isEmpty =>
                      const CoreStatusView(
                        key: ServantLeaderboardScreenKeys.empty,
                        icon: Symbols.trophy,
                        title: 'مفيش نقط مسجلة دلوقتي',
                        subtitle: 'أول ما المخدومين يعلّموا في نوتتهم هيظهر الترتيب هنا.',
                      ),
                    ServantLeaderboardLoaded(:final data, :final directory) =>
                      ServantLeaderboardBoard(
                        key: ServantLeaderboardScreenKeys.board,
                        data: data,
                        onEntryTap: (entry) =>
                            _showPartsSheet(context, entry, directory),
                      ),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Loads the board; when the class's own school year has it off, hides its
  /// card and leaves rather than show an error.
  Future<void> _load({LeaderboardPeriod? period, int? studyYear}) async {
    await _cubit.load(period: period, studyYear: studyYear);
    final state = _cubit.state;
    if (!mounted ||
        state is! ServantLeaderboardFeatureDisabled ||
        state.studyYear != widget.cohort?.studyYear) {
      return;
    }
    widget.onFeatureDisabled?.call();
    Navigator.of(context).pop();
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
              trailing: Text('${rules.mark.inArabicDigits} نقطة'),
            ),
            ListTile(
              leading: const Icon(Symbols.wb_sunny),
              title: const Text('اليوم الكامل'),
              trailing: Text('${rules.completeDay.inArabicDigits} نقطة'),
            ),
            ListTile(
              leading: const Icon(Symbols.menu_book),
              title: const Text('كتاب مكتمل'),
              trailing: Text('${rules.finishedBook.inArabicDigits} نقطة'),
            ),
          ],
        ),
      ),
    );
  }

  /// Where [entry]'s points come from, and «صفحة المخدوم» for a row he
  /// follows (only those carry a `person_ref`).
  void _showPartsSheet(
    BuildContext context,
    LeaderboardEntry entry,
    Map<String, ResolvedPersonInfo> directory,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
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
            Text(entry.name, style: TextTheme.of(sheetContext).titleLarge),
            ListTile(
              title: Text('البنود (${entry.parts.itemsDone.inArabicDigits})'),
              trailing: Text('${entry.parts.itemsPoints.inArabicDigits} نقطة'),
            ),
            ListTile(
              title: Text(
                'الأيام الكاملة (${entry.parts.completeDays.inArabicDigits})',
              ),
              trailing: Text(
                '${entry.parts.completeDaysPoints.inArabicDigits} نقطة',
              ),
            ),
            ListTile(
              title: Text('الكتب (${entry.parts.books.inArabicDigits})'),
              trailing: Text('${entry.parts.booksPoints.inArabicDigits} نقطة'),
            ),
            if (entry.personRef case final ref?)
              FilledButton(
                key: ServantLeaderboardScreenKeys.openMemberButton,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  unawaited(
                    ServantMemberLookupRoute(
                      person:
                          directory[ref] ?? ResolvedPersonInfo.unresolved(ref),
                    ).push(sheetContext),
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

abstract final class ServantLeaderboardScreenKeys extends WidgetKeys {
  static const Key rulesButton = ValueKey(
    (ServantLeaderboardScreenKeys, #rulesButton),
  );
  static const Key loading = ValueKey((ServantLeaderboardScreenKeys, #loading));
  static const Key comingSoon = ValueKey(
    (ServantLeaderboardScreenKeys, #comingSoon),
  );
  static const Key featureDisabled = ValueKey(
    (ServantLeaderboardScreenKeys, #featureDisabled),
  );
  static const Key loadFailed = ValueKey(
    (ServantLeaderboardScreenKeys, #loadFailed),
  );
  static const Key empty = ValueKey((ServantLeaderboardScreenKeys, #empty));
  static const Key board = ValueKey((ServantLeaderboardScreenKeys, #board));
  static const Key openMemberButton = ValueKey(
    (ServantLeaderboardScreenKeys, #openMemberButton),
  );
}
