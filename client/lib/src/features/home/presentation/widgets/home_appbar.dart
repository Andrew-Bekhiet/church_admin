import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/application/home_state.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_mode_chip.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_search_bar.dart';
import 'package:church_admin/src/features/home/presentation/widgets/snowflake_animation.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_bell_action.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class HomeAppBar extends StatefulWidget implements PreferredSizeWidget {
  final PageController _pageController;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  const HomeAppBar({required this._pageController, super.key});

  @override
  State<HomeAppBar> createState() => _HomeAppBarState();
}

class _HomeAppBarState extends State<HomeAppBar> {
  double get _firstPageScrollProgress {
    final controller = widget._pageController;
    final page = controller.hasClients ? controller.page : null;

    return (page ?? controller.initialPage.toDouble()).clamp(0, 1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return SessionReplayUnmask(
      child: BlocBuilder<HomeCubit, HomeState>(
        buildWhen: (previous, current) =>
            previous.mode != current.mode ||
            previous.currentTab != current.currentTab ||
            previous.hero != current.hero ||
            previous.account != current.account,
        builder: (context, homeState) {
          final theme = Theme.of(context);
          final appbar = AppBar(
            backgroundColor: Colors.transparent,
            scrolledUnderElevation: 0,
            systemOverlayStyle: switch (theme.brightness) {
              Brightness.light => SystemUiOverlayStyle.dark,
              Brightness.dark => SystemUiOverlayStyle.light,
            },
            flexibleSpace: ListenableBuilder(
              listenable: widget._pageController,
              builder: (_, _) => ColoredBox(
                color:
                    (theme.appBarTheme.backgroundColor ??
                            theme.colorScheme.surface)
                        .withValues(alpha: _firstPageScrollProgress),
              ),
            ),
            actionsPadding: const EdgeInsetsDirectional.symmetric(
              horizontal: 8,
            ),
            actions: [
              ListenableBuilder(
                listenable: widget._pageController,
                builder: (_, child) => ClipRect(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: _firstPageScrollProgress,
                    child: child,
                  ),
                ),
                child: HomeModeChip(
                  mode: homeState.mode,
                  onPressed: () => context.read<HomeCubit>().switchMode(
                    HomeModeSwitchEntry.appBarChip,
                  ),
                ),
              ),
              if (CoreUserRole.of(homeState.account).isServant)
                const ServantRequestsBellAction(),
            ],
            titleSpacing: 0,
            title: const HomeSearchBar(),
          );

          if (homeState.hero.showsSnowfall) {
            return SnowflakeAnimation(child: appbar);
          }

          return appbar;
        },
      ),
    );
  }
}
