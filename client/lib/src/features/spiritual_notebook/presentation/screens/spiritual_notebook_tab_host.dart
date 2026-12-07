import 'package:church_admin/church_admin.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class SpiritualNotebookTabHost extends StatefulWidget {
  final HomeTab tab;

  const SpiritualNotebookTabHost({required this.tab, super.key});

  @override
  State<SpiritualNotebookTabHost> createState() =>
      _SpiritualNotebookTabHostState();
}

class _SpiritualNotebookTabHostState extends State<SpiritualNotebookTabHost> {
  late final HomeCubit _homeCubit = context.read<HomeCubit>();
  late final SpiritualNotebookBootstrapCubit _bootstrapCubit = context
      .read<SpiritualNotebookBootstrapCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _homeCubit.hideUnavailableTabs(_bootstrapCubit.state.disabledTabs);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<
      SpiritualNotebookBootstrapCubit,
      SpiritualNotebookBootstrapState
    >(
      listenWhen: (previous, current) =>
          !setEquals(previous.disabledTabs, current.disabledTabs),
      listener: (context, bootstrap) =>
          _homeCubit.hideUnavailableTabs(bootstrap.disabledTabs),
      child: switch (widget.tab) {
        HomeTab.servantClass => ServantClassScreen(
          onOpenRequests: () => _openTab(HomeTab.servantRequests),
          onOpenLeaderboard: _openLeaderboard,
          onOpenNotifications: () => _openTab(HomeTab.servantAccount),
        ),
        HomeTab.servantRequests => const ServantRequestsScreen(),
        HomeTab.servantLibrary => const ServantLibraryScreen(),
        HomeTab.servantNotebook => const ServantNotebookScreen(),
        HomeTab.servantAccount => const ServantAccountScreen(),
        _ => const SizedBox.shrink(),
      },
    );
  }

  void _openTab(HomeTab targetTab) {
    final index = _homeCubit.state.tabs.indexOf(targetTab);
    if (index != -1) _homeCubit.selectTab(index);
  }

  void _openLeaderboard() {
    final cohort = _bootstrapCubit.state.selectedCohort;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServantLeaderboardScreen(cohort: cohort),
      ),
    );
  }
}
