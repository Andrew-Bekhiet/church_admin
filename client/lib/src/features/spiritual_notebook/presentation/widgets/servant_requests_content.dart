import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «الطلبات»: a cohort's link and edit requests, and its invite link.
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
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;
    final isSubmitting = state is ServantRequestsSubmitting;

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
                key: ServantRequestsContentKeys.inviteButton,
                onPressed: state is ServantRequestsLoaded && !isSubmitting
                    ? onOpenInvite
                    : null,
                icon: const Icon(Symbols.qr_code_2, size: 18),
                label: const Text('لينك الفصل'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: switch (state) {
              ServantRequestsLoading() => const Padding(
                key: ServantRequestsContentKeys.loading,
                padding: EdgeInsetsDirectional.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              ServantRequestsLoadFailed(:final error) =>
                CoreStatusView.retryableError(
                  key: ServantRequestsContentKeys.loadFailed,
                  title: 'تعذر تحميل الطلبات',
                  message: error.userMessage,
                  onRetry: onRefresh,
                ),
              final ServantRequestsLoaded loaded when loaded.totalCount == 0 =>
                const CoreStatusView(
                  key: ServantRequestsContentKeys.emptyState,
                  icon: Symbols.check_circle,
                  title: 'مفيش طلبات دلوقتي',
                  subtitle: 'أول ما حد يبعت طلب ينضم لفصلك أو يعدّل بياناته، هيوصلك إشعار وهيظهر هنا.',
                ),
              final ServantRequestsLoaded loaded => ServantRequestsList(
                key: ServantRequestsContentKeys.requests,
                state: loaded,
                isSubmitting: isSubmitting,
                onApproveAllLinks: onApproveAllLinks,
                onApproveLink: onApproveLink,
                onRejectLink: onRejectLink,
                onApproveEdit: onApproveEdit,
                onRejectEdit: onRejectEdit,
              ),
            },
          ),
        ],
      ),
    );
  }
}

abstract final class ServantRequestsContentKeys extends WidgetKeys {
  static const Key inviteButton = ValueKey(
    (ServantRequestsContentKeys, #inviteButton),
  );
  static const Key loading = ValueKey((ServantRequestsContentKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantRequestsContentKeys, #loadFailed),
  );
  static const Key emptyState = ValueKey(
    (ServantRequestsContentKeys, #emptyState),
  );
  static const Key requests = ValueKey((ServantRequestsContentKeys, #requests));
}
