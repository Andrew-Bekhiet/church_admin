import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantNotebookScreen extends StatefulWidget {
  const ServantNotebookScreen({super.key});

  @override
  State<ServantNotebookScreen> createState() => _ServantNotebookScreenState();
}

class _ServantNotebookScreenState extends State<ServantNotebookScreen> {
  late final ServantNotebookCubit _cubit = ServantNotebookCubit(
    notebookApi: globalProviderContainer.read(coreNotebookApiProvider),
    offlineQueue: globalProviderContainer.read(offlineMarkQueueProvider),
  );

  String? _loadedProfileId;

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
        builder: (context, bootstrap) {
          final profile = bootstrap.profile;
          if (profile == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!profile.hasFeature('notebook')) {
            return const CoreStatusView(
              icon: Symbols.auto_stories,
              title: 'النوتة غير مفعّلة',
              subtitle: 'ميزة النوتة الروحية مقفولة حالياً لحسابك.',
            );
          }

          if (_loadedProfileId != profile.id) {
            _loadedProfileId = profile.id;
            unawaited(_cubit.loadDay(profile.id));
          }

          return BlocBuilder<ServantNotebookCubit, ServantNotebookState>(
            builder: (context, state) {
              final dayView = state.dayView;
              final progress = dayView?.progress;

              return RefreshIndicator(
                onRefresh: () => _cubit.loadDay(profile.id),
                child: ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                'نوتتي',
                                style: textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                profile.displayName,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (state.medals != null)
                          IconButton.filledTonal(
                            tooltip: 'أوسمتي',
                            icon: const Icon(Symbols.workspace_premium),
                            onPressed: () => unawaited(
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ServantChildMedalsScreen(
                                    firstName: profile.displayName,
                                    medals: state.medals!,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (state.queuedMarksCount > 0) ...[
                      const SizedBox(height: 8),
                      Card.filled(
                        color: ServantThemeColors.warning.withValues(
                          alpha: 0.14,
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(10),
                          child: Text(
                            'فيه ${state.queuedMarksCount} علامة محفوظة وهتتبعت أول ما النت يرجع',
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (progress != null)
                      Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            child: ServantStatCard(
                              value: '${progress.streak}',
                              label: 'سلسلة الأيام',
                            ),
                          ),
                          Expanded(
                            child: ServantStatCard(
                              value: 'م${progress.level} ج${progress.part}',
                              label:
                                  '${progress.completeDays}/${progress.daysNeeded} يوم',
                            ),
                          ),
                          Expanded(
                            child: ServantStatCard(
                              value: NotebookItemCatalog.treeShapeLabel(
                                progress.tree.shape,
                              ),
                              label: progress.tree.thirst.state.arabicLabel,
                            ),
                          ),
                        ],
                      ),
                    if (state.weekDays.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Card.outlined(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (final d in state.weekDays)
                                InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => unawaited(
                                    _cubit.loadDay(profile.id, day: d.day),
                                  ),
                                  child: Container(
                                    padding:
                                        const EdgeInsetsDirectional.symmetric(
                                          horizontal: 8,
                                          vertical: 6,
                                        ),
                                    decoration: BoxDecoration(
                                      color: d.day == state.selectedDay
                                          ? colorScheme.primaryContainer
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      spacing: 4,
                                      children: [
                                        CircleAvatar(
                                          radius: 12,
                                          backgroundColor: d.complete
                                              ? ServantThemeColors.success
                                              : d.marked
                                              ? ServantThemeColors.warning
                                              : colorScheme
                                                    .surfaceContainerHigh,
                                          foregroundColor:
                                              d.complete || d.marked
                                              ? Colors.white
                                              : colorScheme.onSurfaceVariant,
                                          child: Icon(
                                            d.complete
                                                ? Symbols.check
                                                : Symbols.remove,
                                            size: 14,
                                          ),
                                        ),
                                        Text(
                                          d.day.length >= 10
                                              ? d.day.substring(8)
                                              : d.day,
                                          style: textTheme.labelSmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    if (state.isLoading && dayView == null)
                      const Padding(
                        padding: EdgeInsetsDirectional.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (dayView == null)
                      CoreStatusView(
                        icon: Symbols.error_outline,
                        title: 'تعذر تحميل النوتة',
                        subtitle: state.errorMessage ?? 'جرّب تاني.',
                        actionLabel: 'إعادة المحاولة',
                        onAction: () => unawaited(_cubit.loadDay(profile.id)),
                      )
                    else ...[
                      Text(
                        'علامات يوم ${dayView.day}',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card.outlined(
                        child: Column(
                          children: [
                            for (int i = 0; i < dayView.items.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              ListTile(
                                leading: Icon(
                                  NotebookItemCatalog.iconFor(
                                    dayView.items[i].key,
                                  ),
                                ),
                                title: Text(
                                  NotebookItemCatalog.labelFor(
                                    dayView.items[i].key,
                                  ),
                                ),
                                subtitle: dayView.items[i].isCheck
                                    ? null
                                    : Text(
                                        '${dayView.items[i].value} من ${dayView.items[i].target}',
                                      ),
                                trailing: dayView.items[i].isCheck
                                    ? Checkbox(
                                        value: dayView.items[i].isCompleted,
                                        onChanged: dayView.editable
                                            ? (checked) => unawaited(
                                                _cubit.markItem(
                                                  profileId: profile.id,
                                                  itemKey: dayView.items[i].key,
                                                  value: checked == true
                                                      ? 1
                                                      : 0,
                                                ),
                                              )
                                            : null,
                                      )
                                    : Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Symbols.remove),
                                            onPressed:
                                                dayView.editable &&
                                                    dayView.items[i].value > 0
                                                ? () => unawaited(
                                                    _cubit.markItem(
                                                      profileId: profile.id,
                                                      itemKey:
                                                          dayView.items[i].key,
                                                      value:
                                                          dayView
                                                              .items[i]
                                                              .value -
                                                          1,
                                                    ),
                                                  )
                                                : null,
                                          ),
                                          Text('${dayView.items[i].value}'),
                                          IconButton(
                                            icon: const Icon(Symbols.add),
                                            onPressed:
                                                dayView.editable &&
                                                    dayView.items[i].value <
                                                        dayView.items[i].target
                                                ? () => unawaited(
                                                    _cubit.markItem(
                                                      profileId: profile.id,
                                                      itemKey:
                                                          dayView.items[i].key,
                                                      value:
                                                          dayView
                                                              .items[i]
                                                              .value +
                                                          1,
                                                    ),
                                                  )
                                                : null,
                                          ),
                                        ],
                                      ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        spacing: 10,
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _recordSacrament(
                                context,
                                profileId: profile.id,
                                kind: 'communion',
                                label: 'تم تسجيل التناول',
                              ),
                              icon: const Icon(Symbols.church),
                              label: const Text('اتناولت النهارده'),
                            ),
                          ),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _recordSacrament(
                                context,
                                profileId: profile.id,
                                kind: 'confession',
                                label: 'تم تسجيل الاعتراف',
                              ),
                              icon: const Icon(Symbols.favorite),
                              label: const Text('اعترفت النهارده'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _recordSacrament(
    BuildContext context, {
    required String profileId,
    required String kind,
    required String label,
  }) async {
    final today = NotebookItemCatalog.formatIsoDay(clock.now());
    final error = await _cubit.recordSacrament(
      profileId: profileId,
      kind: kind,
      date: today,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error ?? label)));
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}
