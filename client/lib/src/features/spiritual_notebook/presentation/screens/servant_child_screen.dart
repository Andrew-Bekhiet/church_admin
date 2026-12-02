import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantChildScreen extends StatefulWidget {
  final CoreCohort cohort;
  final ResolvedPersonInfo person;

  const ServantChildScreen({
    required this.cohort,
    required this.person,
    super.key,
  });

  @override
  State<ServantChildScreen> createState() => _ServantChildScreenState();
}

class _ServantChildScreenState extends State<ServantChildScreen> {
  late final ServantChildCubit _cubit = ServantChildCubit(
    supervisionApi: globalProviderContainer.read(coreSupervisionApiProvider),
  );
  bool _isSheetOpen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.loadPerson(widget.person.personRef));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.person.displayName),
              Text(
                widget.cohort.name,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'القانون والمستوى',
              icon: const Icon(Symbols.tune),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ServantRuleScreen(person: widget.person),
                  ),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<ServantChildCubit, ServantChildState>(
          builder: (context, state) {
            final summary = state.summary;

            return AnimatedSwitcher(
              duration: switchDuration,
              switchInCurve: Easing.standard,
              switchOutCurve: Easing.standard,
              child: state.isLoading && summary == null
                  ? const Center(
                      key: ValueKey('loading'),
                      child: CircularProgressIndicator(),
                    )
                  : state.personNotSynced
                  ? const CoreStatusView(
                      key: ValueKey('not_synced'),
                      icon: Symbols.hourglass_top,
                      title: 'لسه بيتجهز، جرّب بعدين',
                      subtitle: 'بيانات المخدوم لسه موصلتش للنوتة الروحية.',
                    )
                  : state.featureDisabled
                  ? const CoreStatusView(
                      key: ValueKey('disabled'),
                      icon: Symbols.visibility_off,
                      title: 'النوتة مقفولة للخدمة دي',
                      subtitle:
                          'ميزة النوتة الروحية مش مفعّلة حالياً للمخدوم ده.',
                    )
                  : summary == null
                  ? CoreStatusView(
                      key: const ValueKey('error'),
                      icon: Symbols.error_outline,
                      title: 'تعذر تحميل بيانات المخدوم',
                      subtitle: state.errorMessage ?? 'جرّب تاني بعد شوية.',
                      actionLabel: 'إعادة المحاولة',
                      onAction: () =>
                          unawaited(_cubit.loadPerson(widget.person.personRef)),
                    )
                  : !summary.linked
                  ? const CoreStatusView(
                      key: ValueKey('unlinked'),
                      icon: Symbols.smartphone,
                      title: 'لسه مفعّلش الأبلكيشن',
                      subtitle: 'أول ما يسجّل ويدخل في فصلك هتظهر متابعته هنا.',
                    )
                  : ServantChildContent(
                      key: const ValueKey('content'),
                      cohort: widget.cohort,
                      person: widget.person,
                      state: state,
                      summary: summary,
                      onRefresh: () =>
                          _cubit.loadPerson(widget.person.personRef),
                      onSendEncouragement: () =>
                          unawaited(_sendEncouragement(context)),
                      onOpenMedals: () => _openMedals(context, state.medals),
                      onDaySelected: (day) =>
                          unawaited(_openDayDetails(context, day)),
                    ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _sendEncouragement(BuildContext context) async {
    if (_isSheetOpen) return;
    _isSheetOpen = true;
    final String? text;
    try {
      text = await EncouragementSheet.show(
        context,
        firstName: widget.person.firstName,
      );
    } finally {
      _isSheetOpen = false;
    }
    if (text == null || !context.mounted) return;

    final error = await _cubit.sendEncouragement(
      cohortId: widget.cohort.id,
      personRef: widget.person.personRef,
      text: text,
    );
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _openMedals(BuildContext context, MedalCollection? medals) {
    if (medals == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServantChildMedalsScreen(
          firstName: widget.person.firstName,
          medals: medals,
        ),
      ),
    );
  }

  Future<void> _openDayDetails(BuildContext context, String day) async {
    if (_isSheetOpen) return;
    _isSheetOpen = true;
    try {
      final dayView = await _cubit.loadDay(widget.person.personRef, day);
      if (dayView == null || !context.mounted) return;

      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => ListView(
          shrinkWrap: true,
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            end: 16,
            bottom: 24,
          ),
          children: [
            Text(
              'علامات يوم ${dayView.day}',
              style: TextTheme.of(context).titleLarge,
            ),
            const SizedBox(height: 12),
            for (final item in dayView.items)
              ListTile(
                leading: Icon(NotebookItemCatalog.iconFor(item.key)),
                title: Text(NotebookItemCatalog.labelFor(item.key)),
                trailing: Text('${item.value} / ${item.target}'),
              ),
          ],
        ),
      );
    } finally {
      _isSheetOpen = false;
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}
