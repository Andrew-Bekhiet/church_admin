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
  bool _isOpeningInvite = false;

  @override
  void initState() {
    super.initState();
    _maybeLoadCohort(SpiritualNotebookBootstrapCubit.I.state.selectedCohort);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child:
          BlocConsumer<
            SpiritualNotebookBootstrapCubit,
            SpiritualNotebookBootstrapState
          >(
            listener: (context, bootstrap) {
              _maybeLoadCohort(bootstrap.selectedCohort);
            },
            builder: (context, bootstrap) {
              final cohort = bootstrap.selectedCohort;
              if (cohort == null || cohort.isServantsCohort) {
                return const CoreStatusView(
                  key: ServantRequestsScreenKeys.emptyState,
                  icon: Symbols.fact_check,
                  title: 'مفيش طلبات هنا',
                  subtitle: 'اختر فصل من «فصلي» عشان تشوف طلبات الانضمام وتعديل البيانات.',
                );
              }

              return BlocConsumer<ServantRequestsCubit, ServantRequestsState>(
                listener: (context, state) {
                  context
                      .read<SpiritualNotebookBootstrapCubit>()
                      .setPendingRequestsCount(state.totalCount);
                },
                builder: (context, state) => ServantRequestsContent(
                  cohort: cohort,
                  state: state,
                  onRefresh: () => _cubit.loadCohort(cohort.id),
                  onOpenInvite: () => unawaited(_openInvite(context, cohort)),
                  onApproveAllLinks: () =>
                      unawaited(_cubit.approveAllLinks(cohort.id)),
                  onApproveLink: (req) =>
                      unawaited(_handleApproveLink(context, req)),
                  onRejectLink: (req) =>
                      unawaited(_confirmRejectLink(context, req)),
                  onApproveEdit: (req) => unawaited(_cubit.approveEdit(req)),
                  onRejectEdit: (req) =>
                      unawaited(_confirmRejectEdit(context, req)),
                ),
              );
            },
          ),
    );
  }

  void _maybeLoadCohort(CoreCohort? cohort) {
    if (cohort == null ||
        cohort.isServantsCohort ||
        _loadedCohortId == cohort.id) {
      return;
    }
    _loadedCohortId = cohort.id;
    unawaited(_cubit.loadCohort(cohort.id));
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
    if (!mounted || chosen == null) return;
    await _cubit.approveLink(request, personRef: chosen);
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
    if (!mounted || confirmed != true) return;
    await _cubit.rejectLink(request);
  }

  Future<void> _confirmRejectEdit(
    BuildContext context,
    EditRequest request,
  ) async {
    final reason = await RejectEditRequestDialog.show(
      context,
      displayName: request.displayName,
    );
    if (!mounted || reason == null) return;
    final trimmed = reason.trim();
    await _cubit.rejectEdit(
      request,
      reason: trimmed.isEmpty ? null : trimmed,
    );
  }

  Future<void> _openInvite(BuildContext context, CoreCohort cohort) async {
    if (_isOpeningInvite) return;
    _isOpeningInvite = true;
    try {
      final invite = await _cubit.createInvite(cohort.id);
      if (invite != null && context.mounted) {
        await CohortInviteSheet.show(
          context,
          cohortName: cohort.name,
          invite: invite,
        );
      }
    } finally {
      _isOpeningInvite = false;
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ServantRequestsScreenKeys extends WidgetKeys {
  static const Key inviteButton = ValueKey(
    (ServantRequestsScreenKeys, #inviteButton),
  );
  static const Key approveAllButton = ValueKey(
    (ServantRequestsScreenKeys, #approveAllButton),
  );
  static const Key toastBanner = ValueKey(
    (ServantRequestsScreenKeys, #toastBanner),
  );
  static const Key emptyState = ValueKey(
    (ServantRequestsScreenKeys, #emptyState),
  );
  static const Key rejectEditReasonField = ValueKey(
    (ServantRequestsScreenKeys, #rejectEditReasonField),
  );

  static Key linkRequestFor(String id) =>
      ValueKey((ServantRequestsScreenKeys, #linkRequestFor, id));
  static Key editRequestFor(String id) =>
      ValueKey((ServantRequestsScreenKeys, #editRequestFor, id));
}
