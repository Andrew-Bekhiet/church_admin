import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantRequestsContent extends StatelessWidget {
  final CoreCohort cohort;
  final ServantRequestsState state;
  final Future<void> Function() onRefresh;
  final VoidCallback onOpenInvite;
  final VoidCallback onApproveAllLinks;
  final ValueChanged<LinkRequest> onApproveLink;
  final ValueChanged<LinkRequest> onRejectLink;
  final ValueChanged<EditRequest> onApproveEdit;
  final ValueChanged<EditRequest> onRejectEdit;

  const ServantRequestsContent({
    required this.cohort,
    required this.state,
    required this.onRefresh,
    required this.onOpenInvite,
    required this.onApproveAllLinks,
    required this.onApproveLink,
    required this.onRejectLink,
    required this.onApproveEdit,
    required this.onRejectEdit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final notebookColors = ServantNotebookColors.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 12,
          end: 16,
          bottom: 24,
        ),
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
                key: ServantRequestsScreenKeys.inviteButton,
                onPressed: onOpenInvite,
                icon: const Icon(Symbols.qr_code_2, size: 18),
                label: const Text('لينك الفصل'),
              ),
            ],
          ),
          AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: switch (state.toastMessage) {
              final toast? => Padding(
                key: ServantRequestsScreenKeys.toastBanner,
                padding: const EdgeInsetsDirectional.only(top: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Card.filled(
                    color: notebookColors.successContainer,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(12),
                      child: Text(
                        toast,
                        style: textTheme.bodyMedium?.copyWith(
                          color: notebookColors.onSuccessContainer,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              null => const SizedBox.shrink(key: ValueKey('no_toast')),
            },
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: state.isLoading && state.totalCount == 0
                ? const Padding(
                    key: ValueKey('loading'),
                    padding: EdgeInsetsDirectional.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : state.errorMessage != null && state.totalCount == 0
                ? CoreStatusView(
                    key: const ValueKey('error'),
                    icon: Symbols.error_outline,
                    title: 'تعذر تحميل الطلبات',
                    subtitle: state.errorMessage ?? 'جرّب تاني.',
                    actionLabel: 'إعادة المحاولة',
                    onAction: onRefresh,
                  )
                : state.totalCount == 0
                ? const CoreStatusView(
                    key: ServantRequestsScreenKeys.emptyState,
                    icon: Symbols.check_circle,
                    title: 'مفيش طلبات دلوقتي',
                    subtitle: 'أول ما حد يبعت طلب ينضم لفصلك أو يعدّل بياناته، هيوصلك إشعار وهيظهر هنا.',
                  )
                : Column(
                    key: ValueKey(
                      'requests_${state.linkRequests.length}_${state.editRequests.length}',
                    ),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                                key: ServantRequestsScreenKeys.approveAllButton,
                                onPressed: state.isSubmitting
                                    ? null
                                    : onApproveAllLinks,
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
                            child: ServantLinkRequestCard(
                              key: ServantRequestsScreenKeys.linkRequestFor(
                                req.id,
                              ),
                              request: req,
                              isSubmitting: state.isSubmitting,
                              onApprove: () => onApproveLink(req),
                              onReject: () => onRejectLink(req),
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
                            child: ServantEditRequestCard(
                              key: ServantRequestsScreenKeys.editRequestFor(
                                req.id,
                              ),
                              request: req,
                              isSubmitting: state.isSubmitting,
                              onApprove: () => onApproveEdit(req),
                              onReject: () => onRejectEdit(req),
                            ),
                          ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
