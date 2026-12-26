import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «فصلي»: the selected cohort, once the classes are read.
class ServantClassScreen extends StatelessWidget {
  const ServantClassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فصلي')),
      body: CoreSessionGate(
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
                    title: 'تعذر تحميل الفصول',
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
                    title: 'مفيش فصول متاحة دلوقتي',
                    subtitle: 'لو عندك خدمة أو فصل في Church Admin هتظهر هنا بعد المزامنة.',
                    actionLabel: 'تحديث',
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
  static const Key loading = ValueKey((ServantClassScreenKeys, #loading));
  static const Key emptyState = ValueKey((ServantClassScreenKeys, #emptyState));
  static const Key loadFailed = ValueKey((ServantClassScreenKeys, #loadFailed));
}
