import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_my_class_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_class_figures_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_class_figures_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/core_session_gate.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/my_class_while_shown.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/notebook_entry_visibility.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// «فصلي» on the home, for a servant with a class: how it did today, opening
/// «فصلي», while follow-up is on (`spiritual_notebook_supervision`);
/// «قريبا» while it is off, with nothing asked of the Core. While the
/// class's figures load, their shape stands in their place; then, and when
/// they cannot load, it still opens the class page.
///
/// Goes under [CoreSessionGate.quiet], which provides the bootstrap.
class HomeMyClassSection extends StatefulWidget {
  const HomeMyClassSection({super.key});

  @override
  State<HomeMyClassSection> createState() => _HomeMyClassSectionState();
}

class _HomeMyClassSectionState extends State<HomeMyClassSection> {
  late final ServantClassFiguresCubit _figures = ServantClassFiguresCubit(
    supervisionApi: globalProviderContainer.read(coreSupervisionApiProvider),
    featureFlags: FeatureFlagsRepository.I,
  );

  @override
  void initState() {
    super.initState();
    _figures.followClasses(
      context.read<SpiritualNotebookBootstrapCubit>().myClassWhileShown,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      SpiritualNotebookBootstrapCubit,
      SpiritualNotebookBootstrapState,
      CoreCohort?
    >(
      selector: (bootstrap) => bootstrap.myClass,
      builder: (_, myClass) => switch (myClass) {
        final myClass? =>
          BlocBuilder<ServantClassFiguresCubit, ServantClassFiguresState>(
            bloc: _figures,
            builder: (context, figures) => switch (figures) {
              ServantClassFiguresLoaded(:final summary) => HomeMyClassCard.open(
                className: myClass.name,
                members: summary.items.length,
                completeToday: summary.completedTodayCount,
                thirsty: summary.thirstyCount,
                onOpen: () => _openClass(context, myClass),
              ),
              ServantClassFiguresComingSoon() => HomeMyClassCard.comingSoon(
                className: myClass.name,
                tag: const SpiritualNotebookTag.comingSoon(),
              ),
              ServantClassFiguresLoading() => HomeMyClassCard.loading(
                className: myClass.name,
                onOpen: () => _openClass(context, myClass),
              ),
              ServantClassFiguresLoadFailed() =>
                HomeMyClassCard.openWithoutFigures(
                  className: myClass.name,
                  onOpen: () => _openClass(context, myClass),
                ),
            },
          ),
        null => const SizedBox.shrink(),
      },
    );
  }

  void _openClass(BuildContext context, CoreCohort myClass) {
    context.read<SpiritualNotebookBootstrapCubit>().selectCohort(myClass);
    unawaited(const ServantClassRoute().push(context));
  }

  @override
  void dispose() {
    unawaited(_figures.close());

    super.dispose();
  }
}
