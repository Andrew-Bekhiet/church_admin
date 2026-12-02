import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class SpiritualNotebookTabHost extends StatelessWidget {
  final HomeTab tab;

  const SpiritualNotebookTabHost({required this.tab, super.key});

  @override
  Widget build(BuildContext context) {
    return switch (tab) {
      HomeTab.servantClass => ServantClassScreen(
        onOpenRequests: () => _openTab(context, HomeTab.servantRequests),
        onOpenLeaderboard: () => _openLeaderboard(context),
        onOpenNotifications: () => _openTab(context, HomeTab.servantAccount),
      ),
      HomeTab.servantRequests => const ServantRequestsScreen(),
      HomeTab.servantLibrary => const ServantLibraryScreen(),
      HomeTab.servantNotebook => const ServantNotebookScreen(),
      HomeTab.servantAccount => const ServantAccountScreen(),
      _ => const SizedBox.shrink(),
    };
  }

  void _openTab(BuildContext context, HomeTab targetTab) {
    final homeCubit = context.read<HomeCubit>();
    final index = homeCubit.state.tabs.indexOf(targetTab);
    if (index != -1) {
      homeCubit.selectTab(index);
    }
  }

  void _openLeaderboard(BuildContext context) {
    final cohort = context
        .read<SpiritualNotebookBootstrapCubit>()
        .state
        .selectedCohort;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServantLeaderboardScreen(cohort: cohort),
      ),
    );
  }
}
