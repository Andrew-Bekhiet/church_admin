import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantRequestsScreen extends StatefulWidget {
  const ServantRequestsScreen({super.key});

  @override
  State<ServantRequestsScreen> createState() => _ServantRequestsScreenState();
}

class _ServantRequestsScreenState extends State<ServantRequestsScreen> {
  late final ServantRequestsCubit _cubit = ServantRequestsCubit(
    supervisionApi: globalProviderContainer.read(coreSupervisionApiProvider),
  );

  String? _loadedCohortId;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<SpiritualNotebookBootstrapCubit, SpiritualNotebookBootstrapState>(
        builder: (context, bootstrap) {
          final cohort = bootstrap.selectedCohort;
          if (cohort == null || cohort.isServantsCohort) {
            return const CoreStatusView(
              icon: Symbols.fact_check,
              title: 'مفيش طلبات هنا',
              subtitle: 'اختر فصل من «فصلي» عشان تشوف طلبات الانضمام وتعديل البيانات.',
            );
          }

          if (_loadedCohortId != cohort.id) {
            _loadedCohortId = cohort.id;
            unawaited(_cubit.loadCohort(cohort.id));
          }

          return BlocConsumer<ServantRequestsCubit, ServantRequestsState>(
            listener: (context, state) {
              context
                  .read<SpiritualNotebookBootstrapCubit>()
                  .setPendingRequestsCount(state.totalCount);
            },
            builder: (context, state) {
              return RefreshIndicator(
                onRefresh: () => _cubit.loadCohort(cohort.id),
                child: ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
                  children: [
                    Row(
                      spacing: 10,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                'الطلبات',
                                style: textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                cohort.name,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => _openInvite(context, cohort),
                          icon: const Icon(Symbols.qr_code_2, size: 18),
                          label: const Text('لينك الفصل'),
                        ),
                      ],
                    ),
                    if (state.toastMessage case final toast?) ...[
                      const SizedBox(height: 12),
                      Card.filled(
                        color: ServantThemeColors.success.withValues(
                          alpha: 0.14,
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(12),
                          child: Text(toast),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (state.isLoading && state.totalCount == 0)
                      const Padding(
                        padding: EdgeInsetsDirectional.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (state.totalCount == 0)
                      const CoreStatusView(
                        icon: Symbols.check_circle,
                        title: 'مفيش طلبات دلوقتي',
                        subtitle: 'أول ما حد يبعت طلب ينضم لفصلك أو يعدّل بياناته، هيوصلك إشعار وهيظهر هنا.',
                      )
                    else ...[
                      if (state.linkRequests.isNotEmpty) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'طلبات الانضمام (${state.linkRequests.length})',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (state.hasProvisionalHighLinks)
                              TextButton(
                                onPressed: state.isSubmitting
                                    ? null
                                    : () => unawaited(
                                        _cubit.approveAllLinks(cohort.id),
                                      ),
                                child: const Text('قبول الكل'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        for (final req in state.linkRequests)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              bottom: 12,
                            ),
                            child: Card.outlined(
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
                                            req.typedName,
                                            style: textTheme.titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                        Chip(
                                          label: Text(
                                            req.isProvisional
                                                ? 'مربوط مؤقتاً'
                                                : 'بانتظار الموافقة',
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (req.typedBirthDate != null)
                                      Text(
                                        'تاريخ الميلاد المكتوب: ${req.typedBirthDate}',
                                        style: textTheme.bodySmall,
                                      ),
                                    if (req.held.isNotEmpty)
                                      Text(
                                        'المطابق في الكنيسة: ${req.held.map((c) => c.name).join(' / ')}',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    Row(
                                      spacing: 10,
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: FilledButton(
                                            onPressed: state.isSubmitting
                                                ? null
                                                : () => _handleApproveLink(
                                                    context,
                                                    req,
                                                  ),
                                            child: const Text('اقبل في الفصل'),
                                          ),
                                        ),
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: state.isSubmitting
                                                ? null
                                                : () => _confirmRejectLink(
                                                    context,
                                                    req,
                                                  ),
                                            child: const Text('ارفض'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                      if (state.editRequests.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'تعديل بيانات (${state.editRequests.length})',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final req in state.editRequests)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              bottom: 12,
                            ),
                            child: Card.outlined(
                              child: Padding(
                                padding: const EdgeInsetsDirectional.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 10,
                                  children: [
                                    Text(
                                      req.displayName,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    for (final entry in req.changes.entries)
                                      Row(
                                        spacing: 8,
                                        children: [
                                          Expanded(
                                            child: Card.filled(
                                              color: colorScheme
                                                  .surfaceContainerHigh,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsetsDirectional.all(
                                                      8,
                                                    ),
                                                child: Text(
                                                  'دلوقتي (${entry.key}): ${req.current[entry.key] ?? '—'}',
                                                  style: textTheme.bodySmall,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Card.filled(
                                              color:
                                                  colorScheme.primaryContainer,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsetsDirectional.all(
                                                      8,
                                                    ),
                                                child: Text(
                                                  'عايز يبقى: ${entry.value ?? 'مسح'}',
                                                  style: textTheme.bodySmall,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    if (req.note != null &&
                                        req.note!.isNotEmpty)
                                      Text(
                                        'ملاحظة: ${req.note}',
                                        style: textTheme.bodySmall,
                                      ),
                                    Row(
                                      spacing: 10,
                                      children: [
                                        Expanded(
                                          child: FilledButton(
                                            onPressed: state.isSubmitting
                                                ? null
                                                : () => unawaited(
                                                    _cubit.approveEdit(req),
                                                  ),
                                            child: const Text('وافق'),
                                          ),
                                        ),
                                        Expanded(
                                          child: OutlinedButton(
                                            onPressed: state.isSubmitting
                                                ? null
                                                : () => unawaited(
                                                    _cubit.rejectEdit(req),
                                                  ),
                                            child: const Text('ارفض'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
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

  Future<void> _handleApproveLink(
    BuildContext context,
    LinkRequest request,
  ) async {
    if (!request.needsCandidateSelection) {
      await _cubit.approveLink(request);

      return;
    }

    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          for (final candidate in request.held)
            ListTile(
              title: Text(candidate.name),
              subtitle: Text(candidate.birthDate ?? ''),
              onTap: () => Navigator.of(context).pop(candidate.personRef),
            ),
        ],
      ),
    );
    if (chosen != null) {
      await _cubit.approveLink(request, personRef: chosen);
    }
  }

  Future<void> _confirmRejectLink(
    BuildContext context,
    LinkRequest request,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('ترفض طلب ${request.typedName}؟'),
        content: const Text(
          'هنقوله إن الطلب ما اتقبلش. يقدر يكلّمك أو يبعت طلب تاني من لينك الفصل.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ارفض الطلب'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _cubit.rejectLink(request);
    }
  }

  Future<void> _openInvite(BuildContext context, CoreCohort cohort) async {
    final invite = await _cubit.createInvite(cohort.id);
    if (invite != null && context.mounted) {
      await CohortInviteSheet.show(
        context,
        cohortName: cohort.name,
        invite: invite,
      );
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}
