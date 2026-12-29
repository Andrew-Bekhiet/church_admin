import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_levels_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/program_levels_def_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_level_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_rule_card.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A member's page with no progress to show: why, and, when it is offered,
/// the way to his rule, which needs none. One not activated has his level too.
class ServantMemberWithoutPageView extends StatelessWidget {
  final ServantMemberWithoutPage state;
  final VoidCallback onRetry;
  final VoidCallback? onOpenRule;

  /// The program's levels, which name his.
  final ProgramLevelsDef? levels;

  /// Null when the servant may not set it.
  final VoidCallback? onEditLevel;

  const ServantMemberWithoutPageView({
    required this.state,
    required this.onRetry,
    this.onOpenRule,
    this.levels,
    this.onEditLevel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final state = this.state;
    final status = switch (state) {
      ServantMemberLoading() => const NotebookSkeleton.page(
        key: ServantMemberScreenKeys.loading,
        shape: NotebookSkeletonShape.member,
      ),
      ServantMemberComingSoon() => CoreStatusView.followUpComingSoon(
        key: ServantMemberScreenKeys.comingSoon,
      ),
      ServantMemberNotSynced() => CoreStatusView(
        key: ServantMemberScreenKeys.notSynced,
        icon: Symbols.hourglass_top,
        title: texts.notebookClass.member.notSyncedTitle,
        subtitle: texts.notebookClass.member.notSyncedHint,
      ),
      ServantMemberFeatureDisabled() => CoreStatusView(
        key: ServantMemberScreenKeys.featureDisabled,
        icon: Symbols.visibility_off,
        title: texts.notebookClass.member.notebookOffTitle,
        subtitle: texts.notebookClass.member.notebookOffHint,
      ),
      ServantMemberLoadFailed(:final error) => CoreStatusView.retryableError(
        key: ServantMemberScreenKeys.loadFailed,
        title: texts.notebookClass.member.loadFailed,
        message: error.userMessage,
        onRetry: onRetry,
      ),
      ServantMemberUnlinked() => CoreStatusView(
        key: ServantMemberScreenKeys.unlinked,
        icon: Symbols.smartphone,
        title: texts.notebookClass.member.notLinkedTitle,
        subtitle: texts.notebookClass.member.notLinkedHint,
      ),
    };
    final openRule = onOpenRule;
    if (openRule == null) return status;
    final cards = Padding(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ServantMemberRuleCard(onTap: openRule),
          if (state case ServantMemberUnlinked(
            :final levelAndPart,
            :final writeOnItsWay,
          ))
            ServantLevelCard(
              level: levelAndPart?.level,
              part: levelAndPart?.part,
              levelName: switch (levelAndPart) {
                final known? => levels?.levelNameIn(
                  texts,
                  known.level,
                ),
                null => null,
              },
              isSaving: writeOnItsWay != null,
              isEditEnabled: writeOnItsWay == null,
              onEdit: onEditLevel,
            ),
        ],
      ),
    );
    if (state is ServantMemberLoading) {
      return Column(
        children: [
          Expanded(child: status),
          cards,
        ],
      );
    }

    return LayoutBuilder(
      builder: (_, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [const SizedBox.shrink(), status, cards],
          ),
        ),
      ),
    );
  }
}
