import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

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

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.loadPerson(widget.person.personRef));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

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
              onPressed: () => unawaited(
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ServantRuleScreen(person: widget.person),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: BlocBuilder<ServantChildCubit, ServantChildState>(
          builder: (context, state) {
            if (state.isLoading && state.summary == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.personNotSynced) {
              return const CoreStatusView(
                icon: Symbols.hourglass_top,
                title: 'لسه بيتجهز، جرّب بعدين',
                subtitle: 'بيانات الشخص لسه موصلتش للنوتة الروحية.',
              );
            }

            if (state.featureDisabled) {
              return const CoreStatusView(
                icon: Symbols.visibility_off,
                title: 'النوتة مقفولة للخدمة دي',
                subtitle: 'ميزة النوتة الروحية مش مفعّلة حالياً للمخدوم ده.',
              );
            }

            final summary = state.summary;
            if (summary == null) {
              return CoreStatusView(
                icon: Symbols.error_outline,
                title: 'تعذر تحميل بيانات المخدوم',
                subtitle: state.errorMessage ?? 'جرّب تاني بعد شوية.',
                actionLabel: 'إعادة المحاولة',
                onAction: () =>
                    unawaited(_cubit.loadPerson(widget.person.personRef)),
              );
            }

            if (!summary.linked) {
              return const CoreStatusView(
                icon: Symbols.smartphone,
                title: 'لسه مفعّلش الأبلكيشن',
                subtitle: 'أول ما يسجّل ويدخل في فصلك هتظهر متابعته هنا.',
              );
            }

            final tree = summary.tree;
            final thirstState = tree?.thirst.state ?? TreeThirstState.none;
            final phone =
                widget.person.phone ??
                summary.contact?.phone ??
                summary.contact?.fatherPhone ??
                summary.contact?.motherPhone;
            final birthDate =
                widget.person.birthDate ?? summary.contact?.birthDate;

            return RefreshIndicator(
              onRefresh: () => _cubit.loadPerson(widget.person.personRef),
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 28),
                children: [
                  Card.filled(
                    color: ServantThemeColors.thirstColor(
                      thirstState,
                    ).withValues(alpha: 0.14),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(16),
                      child: Row(
                        spacing: 12,
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: ServantThemeColors.thirstColor(
                              thirstState,
                            ),
                            foregroundColor: Colors.white,
                            child: const Icon(Symbols.park, size: 28),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                                Text(
                                  NotebookItemCatalog.treeShapeLabel(
                                    tree?.shape,
                                  ),
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'الحالة: ${thirstState.arabicLabel} · المرحلة ${tree?.stage ?? 0}',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: ServantStatCard(
                          value: '${summary.streak ?? 0}',
                          label: 'سلسلة الأيام',
                        ),
                      ),
                      Expanded(
                        child: ServantStatCard(
                          value: '${summary.level ?? 1}',
                          label: 'المستوى (ج${summary.part ?? 1})',
                        ),
                      ),
                      Expanded(
                        child: ServantStatCard(
                          value: '${summary.medals ?? 0}',
                          label: 'وسام',
                          onTap: () => _openMedals(context, state.medals),
                        ),
                      ),
                    ],
                  ),
                  if (!widget.cohort.isServantsCohort) ...[
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: state.isSendingEncouragement
                          ? null
                          : () => _sendEncouragement(context),
                      icon: const Icon(Symbols.favorite),
                      label: Text(
                        state.isSendingEncouragement
                            ? 'جاري الإرسال...'
                            : 'ابعتله تشجيع',
                      ),
                    ),
                    if (state.encouragementSent)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: 8),
                        child: Card.filled(
                          color: ServantThemeColors.success.withValues(
                            alpha: 0.14,
                          ),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(12),
                            child: Text(
                              'اتبعتت لـ ${widget.person.firstName}، هتوصله في الإشعارات',
                              style: textTheme.bodySmall,
                            ),
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: 14),
                  Card.outlined(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'آخر ٧ أيام',
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                '${summary.completeDays7d ?? 0} من ٧ كاملين',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (final dayItem in state.last7Days)
                                InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () =>
                                      _openDayDetails(context, dayItem.day),
                                  child: Padding(
                                    padding: const EdgeInsetsDirectional.all(4),
                                    child: Column(
                                      spacing: 4,
                                      children: [
                                        CircleAvatar(
                                          radius: 14,
                                          backgroundColor: dayItem.complete
                                              ? ServantThemeColors.success
                                              : dayItem.marked
                                              ? ServantThemeColors.warning
                                              : colorScheme
                                                    .surfaceContainerHigh,
                                          foregroundColor:
                                              dayItem.complete || dayItem.marked
                                              ? Colors.white
                                              : colorScheme.onSurfaceVariant,
                                          child: Icon(
                                            dayItem.complete
                                                ? Symbols.check
                                                : Symbols.remove,
                                            size: 16,
                                          ),
                                        ),
                                        Text(
                                          dayItem.day.length >= 10
                                              ? dayItem.day.substring(8)
                                              : dayItem.day,
                                          style: textTheme.labelSmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card.outlined(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Symbols.workspace_premium),
                      ),
                      title: Text('أوسمة ${widget.person.firstName}'),
                      subtitle: Text(
                        '${state.medals?.earned.length ?? summary.medals ?? 0} وسام مكتسب',
                      ),
                      trailing: const Icon(Symbols.chevron_left),
                      onTap: () => _openMedals(context, state.medals),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card.outlined(
                    child: Column(
                      children: [
                        ListTile(
                          title: const Text('آخر تناول'),
                          trailing: Text(summary.lastCommunion ?? 'غير مسجل'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          title: const Text('آخر اعتراف'),
                          trailing: Text(summary.lastConfession ?? 'غير مسجل'),
                        ),
                        if (birthDate != null) ...[
                          const Divider(height: 1),
                          ListTile(
                            title: const Text('تاريخ الميلاد'),
                            trailing: Text(birthDate),
                          ),
                        ],
                        if (phone != null) ...[
                          const Divider(height: 1),
                          ListTile(
                            title: const Text('التليفون'),
                            subtitle: Text(phone),
                            trailing: IconButton.filledTonal(
                              icon: const Icon(Symbols.call),
                              onPressed: () => unawaited(
                                launchUrl(Uri(scheme: 'tel', path: phone)),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    spacing: 8,
                    children: [
                      Icon(
                        Symbols.lock,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      Expanded(
                        child: Text(
                          'مش بتشوف كتابته ولا خزنته ولا مراجعة نفسه.',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _sendEncouragement(BuildContext context) async {
    final text = await EncouragementSheet.show(
      context,
      firstName: widget.person.firstName,
    );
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
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ServantChildMedalsScreen(
            firstName: widget.person.firstName,
            medals: medals,
          ),
        ),
      ),
    );
  }

  Future<void> _openDayDetails(BuildContext context, String day) async {
    final dayView = await _cubit.loadDay(widget.person.personRef, day);
    if (dayView == null || !context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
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
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}
