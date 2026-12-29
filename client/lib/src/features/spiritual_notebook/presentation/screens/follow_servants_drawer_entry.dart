import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The row of home's drawer that opens following servants, for whoever follows
/// those of a servants cohort, while follow-up is on. Tapping it selects that
/// cohort.
class FollowServantsDrawerEntry extends ConsumerWidget {
  final CoreUserRole role;

  final VoidCallback onOpen;

  const FollowServantsDrawerEntry({
    required this.role,
    required this.onOpen,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref
        .read(featureFlagsRepoProvider)
        .enableSpiritualNotebookSupervision) {
      return const SizedBox.shrink();
    }

    return BlocSelector<
      SpiritualNotebookBootstrapCubit,
      SpiritualNotebookBootstrapState,
      CoreCohort?
    >(
      bloc: ref.read(spiritualNotebookBootstrapCubitProvider),
      selector: (bootstrap) =>
          [?bootstrap.selectedCohort, ...bootstrap.cohorts].firstWhereOrNull(
            (cohort) => !cohort.deleted && role.canFollowServantsCohort(cohort),
          ),
      builder: (context, servants) => switch (servants) {
        final servants? => ListTile(
          key: FollowServantsDrawerEntryKeys.self,
          leading: const Icon(Symbols.shield_person),
          title: Text(
            Translations.of(context).notebookClass
                .cohortKind(kind: CoreCohortKind.servants),
          ),
          onTap: () {
            ref
                .read(spiritualNotebookBootstrapCubitProvider)
                .selectCohort(servants);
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
