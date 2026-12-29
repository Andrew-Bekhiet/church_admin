import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/core_session_gate.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_class_cohort_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The selected cohort, once the classes are read.
class ServantClassScreen extends ConsumerWidget {
  const ServantClassScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context);

    return Scaffold(
      appBar: AppBar(
        title:
            BlocSelector<
              SpiritualNotebookBootstrapCubit,
              SpiritualNotebookBootstrapState,
              bool
            >(
              bloc: ref.read(spiritualNotebookBootstrapCubitProvider),
              selector: (bootstrap) =>
                  bootstrap.selectedCohort?.isServantsCohort ?? false,
              builder: (_, isServants) => Text(
                isServants
                    ? texts.notebookClass.cohortKind(
                        kind: CoreCohortKind.servants,
                      )
                    : texts.notebookClass.title,
                key: ServantClassScreenKeys.title,
              ),
            ),
      ),
      body: CoreSessionGate(
        loadingShape: NotebookSkeletonShape.rows,
        child:
            BlocBuilder<
              SpiritualNotebookBootstrapCubit,
              SpiritualNotebookBootstrapState
            >(
              builder: (context, bootstrap) {
                final cohort = bootstrap.selectedCohort;
                if (cohort == null && bootstrap.isLoading) {
                  return const NotebookSkeleton.page(
                    key: ServantClassScreenKeys.loading,
                    shape: NotebookSkeletonShape.rows,
                  );
                }
                if (bootstrap case SpiritualNotebookBootstrapFailed(
                  :final error,
                )) {
                  return CoreStatusView.retryableError(
                    key: ServantClassScreenKeys.loadFailed,
                    title: texts.notebookClass.loadFailed,
                    message: error.userMessage,
                    onRetry: () => unawaited(
                      context.read<SpiritualNotebookBootstrapCubit>().load(
                        force: true,
                      ),
                    ),
                  );
                }
                if (cohort == null) {
                  return CoreStatusView(
                    key: ServantClassScreenKeys.emptyState,
                    icon: Symbols.groups,
                    title: texts.notebookClass.noClassesTitle,
                    subtitle: texts.notebookClass.noClassesHint,
                    actionLabel: texts.notebook.actions.refresh,
                    onAction: () => unawaited(
                      context.read<SpiritualNotebookBootstrapCubit>().load(
                        force: true,
                      ),
                    ),
                  );
                }

                return ServantClassCohortView(
                  cohort: cohort,
                  cohorts: bootstrap.cohorts,
                );
              },
            ),
      ),
    );
  }
}

abstract final class ServantClassScreenKeys extends WidgetKeys {
  static const Key title = ValueKey((ServantClassScreenKeys, #title));
  static const Key loading = ValueKey((ServantClassScreenKeys, #loading));
  static const Key emptyState = ValueKey((ServantClassScreenKeys, #emptyState));
  static const Key loadFailed = ValueKey((ServantClassScreenKeys, #loadFailed));
}
