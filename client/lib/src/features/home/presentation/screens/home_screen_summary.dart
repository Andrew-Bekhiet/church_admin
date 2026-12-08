import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreenSummary extends StatefulWidget {
  const HomeScreenSummary({super.key});

  @override
  State<HomeScreenSummary> createState() => _HomeScreenSummaryState();
}

class _HomeScreenSummaryState extends State<HomeScreenSummary> {
  static const double _heroScreenHeightFraction = 0.24;

  late final ScrollController _scrollController = ScrollController(
    initialScrollOffset: _heroExpandedHeight,
  );

  double get _heroExpandedHeight =>
      MediaQuery.sizeOf(context).height * _heroScreenHeightFraction;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (previous, current) =>
          previous.mode != current.mode ||
          previous.dailyData != current.dailyData ||
          previous.birthdays != current.birthdays ||
          previous.hero != current.hero ||
          previous.account != current.account,
      builder: (context, homeState) {
        // Only a servant has anything in the Core: anyone else never
        // reaches it from the home.
        final isServant = CoreUserRole.of(homeState.account).isServant;

        return CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverAppBar(
              pinned: true,
              toolbarHeight: 0,
              automaticallyImplyLeading: false,
              expandedHeight: _heroExpandedHeight,
              backgroundColor: Colors.transparent,
              scrolledUnderElevation: 0,
              flexibleSpace: SessionReplayUnmask(
                child: HomeHeroImage(imageAsset: homeState.hero.imageAsset),
              ),
            ),
            const SliverToBoxAdapter(child: UpdateAvailableWidget()),
            SliverPadding(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                end: 16,
                bottom: 16,
              ),
              sliver: SliverList.list(
                children: [
                  const HomeSectionHeader(title: 'الخدمة'),
                  SessionReplayUnmask(
                    child: HomeModeCards(
                      selectedMode: homeState.mode,
                      onModeSelected: context.read<HomeCubit>().openFirstTabOf,
                    ),
                  ),
                  if (isServant)
                    const CoreSessionGate.quiet(
                      child: HomeNotebookTodaySection(),
                    ),
                  HomeBirthdaysSection(
                    birthdays: homeState.birthdays,
                    onTap: (birthdays) {
                      AnalyticsService.I.track(
                        BirthdaysCardTap(birthdays.names.length),
                      );
                      unawaited(
                        AdvancedSearchRoute(
                          initialQuery: birthdays.query,
                        ).push(context),
                      );
                    },
                  ),
                  if (isServant)
                    const CoreSessionGate.quiet(child: HomeMyClassSection()),
                  HomeDailyTextRows(
                    dailyData: homeState.dailyData,
                    onTap: (type) {
                      AnalyticsService.I.track(DailyTextOpen(type));
                      unawaited(HomeDailyTextSheet.show(context, type));
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();

    super.dispose();
  }
}
