import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A member's page with no progress to show.
class ServantMemberAwayView extends StatelessWidget {
  final ServantMemberAway state;
  final VoidCallback onRetry;
  final VoidCallback onOpenRule;
  final VoidCallback onOpenUnlinkedRule;

  const ServantMemberAwayView({
    required this.state,
    required this.onRetry,
    required this.onOpenRule,
    required this.onOpenUnlinkedRule,
    super.key,
  });

  @override
  Widget build(BuildContext context) => ServantMemberStatus(
    fillsHeight: state is ServantMemberLoading,
    // While group rules are off, his rule opens from every state.
    onOpenRule: switch (state) {
      ServantMemberUnlinked() => onOpenUnlinkedRule,
      ServantMemberLoadFailed() => onOpenRule,
      _ when FeatureFlagsRepository.I.enableSpiritualNotebookGroupRules => null,
      _ => onOpenRule,
    },
    status: switch (state) {
      ServantMemberLoading() => const NotebookSkeleton.page(
        key: ServantMemberScreenKeys.loading,
        shape: NotebookSkeletonShape.person,
      ),
      ServantMemberComingSoon() => CoreStatusView.followUpComingSoon(
        key: ServantMemberScreenKeys.comingSoon,
      ),
      ServantMemberNotSynced() => const CoreStatusView(
        key: ServantMemberScreenKeys.notSynced,
        icon: Symbols.hourglass_top,
        title: 'لسه بيتجهز، جرّب بعدين',
        subtitle: 'بيانات المخدوم لسه موصلتش للنوتة الروحية.',
      ),
      ServantMemberFeatureDisabled() => const CoreStatusView(
        key: ServantMemberScreenKeys.featureDisabled,
        icon: Symbols.visibility_off,
        title: 'النوتة مقفولة للخدمة دي',
        subtitle: 'ميزة النوتة الروحية مش مفعّلة حالياً للمخدوم ده.',
      ),
      ServantMemberLoadFailed(:final error) => CoreStatusView.retryableError(
        key: ServantMemberScreenKeys.loadFailed,
        title: 'تعذر تحميل بيانات المخدوم',
        message: error.userMessage,
        onRetry: onRetry,
      ),
      ServantMemberUnlinked() => const CoreStatusView(
        key: ServantMemberScreenKeys.unlinked,
        icon: Symbols.smartphone,
        title: 'لسه مفعّلش الأبلكيشن',
        subtitle: 'أول ما يسجّل ويدخل في فصلك هتظهر متابعته هنا.',
      ),
    },
  );
}
