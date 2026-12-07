import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The «الطلبات» tab. It reads the requests only while the tab is the one
/// shown, as reading edit requests is logged for every requester
/// (church-admin.md §A14).
class ServantRequestsScreen extends StatefulWidget {
  const ServantRequestsScreen({super.key});

  @override
  State<ServantRequestsScreen> createState() => _ServantRequestsScreenState();
}

class _ServantRequestsScreenState extends State<ServantRequestsScreen> {
  late final ServantRequestsCubit _cubit = ServantRequestsCubit(
    supervisionApi: globalProviderContainer.read(coreSupervisionApiProvider),
    personResolver: globalProviderContainer.read(
      personDirectoryResolverProvider,
    ),
  );

  String? _loadedCohortId;
  bool _isSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _loadCohortIfShown();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: MultiBlocListener(
        listeners: [
          BlocListener<HomeCubit, HomeState>(
            listenWhen: (previous, current) =>
                previous.currentTab != current.currentTab,
            listener: (context, _) => _loadCohortIfShown(),
          ),
          BlocListener<
            SpiritualNotebookBootstrapCubit,
            SpiritualNotebookBootstrapState
          >(
            listenWhen: (previous, current) =>
                previous.selectedCohort != current.selectedCohort,
            listener: (context, _) => _loadCohortIfShown(),
          ),
          BlocListener<ServantRequestsCubit, ServantRequestsState>(
            listener: _reportOutcome,
          ),
        ],
        child:
            BlocBuilder<
              SpiritualNotebookBootstrapCubit,
              SpiritualNotebookBootstrapState
            >(
              buildWhen: (previous, current) =>
                  previous.selectedCohort != current.selectedCohort,
              builder: (context, bootstrap) {
                final cohort = bootstrap.selectedCohort;
                if (cohort == null || cohort.isServantsCohort) {
                  return const CoreStatusView(
                    key: ServantRequestsScreenKeys.noCohort,
                    icon: Symbols.fact_check,
                    title: 'مفيش طلبات هنا',
                    subtitle: 'اختر فصل من «فصلي» عشان تشوف طلبات الانضمام وتعديل البيانات.',
                  );
                }

                return BlocBuilder<ServantRequestsCubit, ServantRequestsState>(
                  builder: (context, state) => ServantRequestsContent(
                    cohort: cohort,
                    state: state,
                    onRefresh: () => _cubit.loadCohort(cohort.id),
                    onOpenInvite: () => unawaited(_cubit.createInvite()),
                    onApproveAllLinks: () =>
                        unawaited(_cubit.approveAllLinks()),
                    onApproveLink: (request) =>
                        unawaited(_approveLink(context, request)),
                    onRejectLink: (request) =>
                        unawaited(_confirmRejectLink(context, request)),
                    onApproveEdit: (request) =>
                        unawaited(_cubit.approveEdit(request)),
                    onRejectEdit: (request) =>
                        unawaited(_confirmRejectEdit(context, request)),
                  ),
                );
              },
            ),
      ),
    );
  }

  /// Loads the selected cohort's requests once this tab is the one shown,
  /// and again when another cohort is picked.
  void _loadCohortIfShown() {
    final cohort = context
        .read<SpiritualNotebookBootstrapCubit>()
        .state
        .selectedCohort;
    final isShown =
        context.read<HomeCubit>().state.currentTab == HomeTab.servantRequests;
    if (cohort == null ||
        cohort.isServantsCohort ||
        !isShown ||
        _loadedCohortId == cohort.id) {
      return;
    }
    _loadedCohortId = cohort.id;
    unawaited(_cubit.loadCohort(cohort.id));
  }

  /// Keeps the pending-requests badge, says what an action did, opens a new
  /// invite, and reloads the cohorts on a 403 (church-admin.md §A3, §A17).
  void _reportOutcome(BuildContext context, ServantRequestsState state) {
    final bootstrap = context.read<SpiritualNotebookBootstrapCubit>();
    if (state is ServantRequestsLoaded) {
      bootstrap.setPendingRequestsCount(state.linkRequests.length);
    }
    if (state
        case ServantRequestsLoadFailed(
              error: CoreForbiddenException(),
            ) ||
            ServantRequestsActionFailed(error: CoreForbiddenException())) {
      unawaited(bootstrap.load(force: true));
    }
    if (state case ServantRequestsActionDone(
      outcome: CohortInviteCreated(:final invite),
    )) {
      unawaited(_openInvite(context, invite));

      return;
    }
    final message = switch (state) {
      ServantRequestsActionDone(:final outcome) => switch (outcome) {
        LinkRequestApproved(:final typedName) => 'تم قبول طلب $typedName',
        LinkRequestRejected(:final typedName) => 'تم رفض طلب $typedName',
        LinkRequestsApprovedAll(:final count) => 'تم تأكيد $count طلب',
        EditRequestApproved(:final displayName) =>
          'تمت الموافقة على تعديل $displayName',
        EditRequestRejected(:final displayName) => 'تم رفض تعديل $displayName',
        CohortInviteCreated() => null,
      },
      ServantRequestsActionFailed(error: CoreConflictException()) =>
        'الطلب ده اتحسم قبل كده بشكل تاني، حدّثنا القائمة',
      ServantRequestsActionFailed(:final error) => error.userMessage,
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _approveLink(BuildContext context, LinkRequest request) async {
    if (!request.needsCandidateSelection) {
      await _cubit.approveLink(
        request,
        personRef: request.selectableCandidates.singleOrNull?.personRef,
      );

      return;
    }
    if (_isSheetOpen) return;
    _isSheetOpen = true;
    final String? chosen;
    try {
      chosen = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (context) => ListView(
          shrinkWrap: true,
          children: [
            for (final candidate in request.selectableCandidates)
              ListTile(
                key: ServantRequestsScreenKeys.candidateFor(
                  candidate.personRef ?? '',
                ),
                title: Text(candidate.name),
                subtitle: Text(
                  [
                    ?candidate.birthDate,
                    ?candidate.phoneMatches?.label,
                  ].join(' · '),
                ),
                onTap: () => Navigator.of(context).pop(candidate.personRef),
              ),
          ],
        ),
      );
    } finally {
      _isSheetOpen = false;
    }
    if (!mounted || chosen == null) return;
    await _cubit.approveLink(request, personRef: chosen);
  }

  Future<void> _confirmRejectLink(
    BuildContext context,
    LinkRequest request,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: 'ترفض طلب ${request.typedName}؟',
        explanation: 'هنقوله إن الطلب ما اتقبلش. يقدر يكلّمك أو يبعت طلب تاني من لينك الفصل.',
        confirmLabel: 'ارفض الطلب',
        cancelLabel: 'رجوع',
        isDestructive: true,
      ),
    );
    if (!mounted || confirmed != true) return;
    await _cubit.rejectLink(request);
  }

  Future<void> _confirmRejectEdit(
    BuildContext context,
    EditRequest request,
  ) async {
    final rejection = await RejectEditRequestDialog.show(
      context,
      displayName: request.displayName,
    );
    if (!mounted || rejection == null) return;
    await _cubit.rejectEdit(request, reason: rejection.reason);
  }

  Future<void> _openInvite(BuildContext context, CohortInvite invite) async {
    final cohort = context
        .read<SpiritualNotebookBootstrapCubit>()
        .state
        .selectedCohort;
    if (cohort == null || _isSheetOpen) return;
    _isSheetOpen = true;
    try {
      await CohortInviteSheet.show(
        context,
        cohortName: cohort.name,
        invite: invite,
        link: invite.shareableOn(CohortInvite.appLinkDomain),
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

abstract final class ServantRequestsScreenKeys extends WidgetKeys {
  static const Key noCohort = ValueKey((ServantRequestsScreenKeys, #noCohort));

  static Key candidateFor(String personRef) =>
      ValueKey((ServantRequestsScreenKeys, #candidateFor, personRef));
}
