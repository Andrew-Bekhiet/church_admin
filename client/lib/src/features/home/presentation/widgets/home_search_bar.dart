import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/home/application/home_search_cubit.dart';
import 'package:church_admin/src/features/home/application/home_search_state.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_search_results_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class HomeSearchBar extends StatefulWidget {
  const HomeSearchBar({super.key});

  @override
  State<HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends State<HomeSearchBar> {
  final SearchController _searchController = SearchController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = HomeSearchCubit(
          homeDao: DatabaseService.I.home,
          analyticsService: AnalyticsService.I,
        );
        _searchController.addListener(
          () => cubit.search(_searchController.text),
        );

        return cubit;
      },
      child: Builder(
        builder: (context) {
          final cubit = context.read<HomeSearchCubit>();

          return SearchAnchor.bar(
            barElevation: const WidgetStatePropertyAll(0),
            searchController: _searchController,
            constraints: const BoxConstraints(minHeight: 40),
            barHintText: 'بحث ...',
            barLeading: const Icon(Symbols.search),
            viewHintText: 'ابحث عن مخدوم، منطقة، خدمة ...',
            suggestionsBuilder: (_, _) => const [],
            viewBuilder: (_) => BlocBuilder<HomeSearchCubit, HomeSearchState>(
              bloc: cubit,
              builder: (_, state) => HomeSearchResultsView(state: state),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();

    super.dispose();
  }
}
