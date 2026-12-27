import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/application/home_state.dart';
import 'package:church_admin/src/features/home/presentation/screens/home_my_class_section.dart';
import 'package:church_admin/src/features/home/presentation/screens/home_notebook_today_section.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_birthdays_section.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_daily_text_rows.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_daily_text_sheet.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_hero_image.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_mode_cards.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_section_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/core_session_gate.dart';
import 'package:church_admin/src/features/updates/presentation/widgets/update_available_widget.dart';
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
                  HomeSectionHeader(
                    title: Translations.of(context).home.summary.serviceHeader,
                  ),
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
