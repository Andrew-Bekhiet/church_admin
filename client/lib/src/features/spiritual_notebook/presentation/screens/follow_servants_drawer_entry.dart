import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The row of home's drawer that opens following servants, for whoever follows
/// those of a servants cohort, while follow-up is on. Tapping it selects that
/// cohort.
class FollowServantsDrawerEntry extends StatelessWidget {
  final CoreUserRole role;

  final VoidCallback onOpen;

  const FollowServantsDrawerEntry({
    required this.role,
    required this.onOpen,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (!FeatureFlagsRepository.I.enableSpiritualNotebookSupervision) {
      return const SizedBox.shrink();
    }

    return BlocSelector<
      SpiritualNotebookBootstrapCubit,
      SpiritualNotebookBootstrapState,
      CoreCohort?
    >(
      bloc: SpiritualNotebookBootstrapCubit.I,
      selector: (bootstrap) =>
          [?bootstrap.selectedCohort, ...bootstrap.cohorts].firstWhereOrNull(
            (cohort) => !cohort.deleted && role.canFollowServantsCohort(cohort),
          ),
      builder: (_, servants) => switch (servants) {
        final servants? => ListTile(
          key: FollowServantsDrawerEntryKeys.self,
          leading: const Icon(Symbols.shield_person),
          title: Text(CoreCohortKind.servants.label),
          onTap: () {
            SpiritualNotebookBootstrapCubit.I.selectCohort(servants);
            onOpen();
          },
        ),
        null => const SizedBox.shrink(),
      },
    );
  }
}

abstract final class FollowServantsDrawerEntryKeys extends WidgetKeys {
  static const Key self = ValueKey((FollowServantsDrawerEntryKeys, #self));
}
