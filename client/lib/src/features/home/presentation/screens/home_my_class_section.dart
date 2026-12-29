import 'dart:async';

import 'package:church_admin/church_admin.dart';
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
  late final ServantClassFiguresCubit _figures = ServantClassFiguresCubit();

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
      builder: (context, myClass) => switch (myClass) {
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

  /// Opens «فصلي» on [myClass], the class the card names, even when «فصلي»
  /// was left on another cohort.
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
