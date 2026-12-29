import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/application/home_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/follow_servants_drawer_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_library_drawer_entry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_cache_inspector/graphql_cache_inspector.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

typedef _DrawerEntry = ({
  NavigationDrawerDestination destination,
  HomeDrawerDestination? analyticsDestination,
  VoidCallback onTap,
});

class HomeDrawer extends ConsumerWidget {
  const HomeDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeCubit = context.read<HomeCubit>();

    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (previous, current) =>
          previous.mode != current.mode ||
          previous.canManageUsers != current.canManageUsers ||
          previous.account != current.account,
      builder: (context, state) {
        final destinations = <_DrawerEntry>[
          (
            destination: NavigationDrawerDestination(
              icon: Icon(state.mode.other.icon),
              label: Flexible(
                child: Text(
                  'تبديل إلى ${state.mode.other.label}',
                  key: HomeDrawerKeys.switchMode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            analyticsDestination: null,
            onTap: () => unawaited(
              homeCubit.switchMode(HomeModeSwitchEntry.drawer),
            ),
          ),
          if (state.canManageUsers)
            (
              destination: const NavigationDrawerDestination(
                icon: Icon(Symbols.manage_accounts),
                label: Text(
                  'إدارة الخدام',
                  key: HomeDrawerKeys.manageUsers,
                ),
              ),
              analyticsDestination: HomeDrawerDestination.manageUsers,
              onTap: () => const ManageUsersRoute().push(context),
            ),
          (
            destination: const NavigationDrawerDestination(
              icon: Icon(Symbols.search),
              label: Text(
                'البحث المتقدم',
                key: HomeDrawerKeys.advancedSearch,
              ),
            ),
            analyticsDestination: HomeDrawerDestination.advancedSearch,
            onTap: () => const AdvancedSearchRoute().push(context),
          ),
          (
            destination: const NavigationDrawerDestination(
              icon: Icon(Symbols.upload_file),
              label: Text(
                'تصدير البيانات',
                key: HomeDrawerKeys.exportData,
              ),
            ),
            analyticsDestination: HomeDrawerDestination.exportData,
            onTap: () => const ExportEntitiesSelectionRoute().push(context),
          ),
          (
            destination: const NavigationDrawerDestination(
              icon: Icon(Symbols.map),
              label: Text('خريطة الافتقاد'),
            ),
            analyticsDestination: HomeDrawerDestination.visitsMap,
            onTap: () => const VisitsMapRoute().push(context),
          ),
          (
            destination: const NavigationDrawerDestination(
              icon: Icon(Symbols.settings),
              label: Text('الإعدادات'),
            ),
            analyticsDestination: HomeDrawerDestination.settings,
            onTap: () => const SettingsRoute().push(context),
          ),
          if (kDebugMode)
            (
              destination: const NavigationDrawerDestination(
                icon: Icon(Symbols.developer_mode),
                label: Text('gql cache'),
              ),
              analyticsDestination: null,
              onTap: () {
                final gqlClient = ref.read(graphQLClientProvider);

                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GraphqlCacheInspector(
                      title: 'GraphQL Cache',
                      data: (gqlClient.cache.store as HiveStore).box.toMap(),
                      getCacheData:
                          (gqlClient.cache.store as HiveStore).box.toMap,
                    ),
                  ),
                );
              },
            ),
        ];

        return Drawer(
          child: SafeArea(
            child: Column(
              children: [
                const DrawerHeader(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/logo.png'),
                    ),
                  ),
                  child: SizedBox.expand(),
                ),
                if (state.account case final account?)
                  ListTile(
                    leading: ImageObjectWidget(account),
                    title: const SessionReplayUnmask(child: Text('حسابي')),
                    onTap: () {
                      Scaffold.of(context).openEndDrawer();
                      AnalyticsService.I.track(
                        const DrawerDestinationOpen(
                          HomeDrawerDestination.myAccount,
                        ),
                      );
                      unawaited(const MyAccountRoute().push(context));
                    },
                  ),
                Expanded(
                  child: SessionReplayUnmask(
                    child: NavigationDrawer(
                      onDestinationSelected: (i) =>
                          _select(context, destinations[i]),
                      children: [
                        if (CoreUserRole.of(state.account) case final role
                            when role.isServant) ...[
                          SessionReplayUnmask(
                            child: ServantLibraryDrawerEntry(
                              onOpen: () => _openUnlessOnTop(
                                context,
                                HomeDrawerDestination.library,
                                const ServantLibraryRoute(),
                              ),
                            ),
                          ),
                          SessionReplayUnmask(
                            child: FollowServantsDrawerEntry(
                              role: role,
                              onOpen: () => _openUnlessOnTop(
                                context,
                                HomeDrawerDestination.followServants,
                                const ServantClassRoute(),
                              ),
                            ),
                          ),
                        ],
                        for (final entry in destinations) entry.destination,
                      ],
                    ),
                  ),
                ),
                SessionReplayUnmask(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Symbols.info),
                        title: const Text('حول'),
                        onTap: () {
                          Scaffold.of(context).openEndDrawer();
                          AnalyticsService.I.track(
                            const DrawerDestinationOpen(
                              HomeDrawerDestination.about,
                            ),
                          );
                          unawaited(
                            ref
                                .read(aboutAppServiceProvider)
                                .showAboutDialog(context),
                          );
                        },
                      ),
                      ListTile(
                        key: HomeDrawerKeys.signOut,
                        leading: const Icon(Symbols.logout),
                        title: const Text('تسجيل الخروج'),
                        onTap: () {
                          Scaffold.of(context).openEndDrawer();

                          unawaited(_signOut(homeCubit));
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _select(BuildContext context, _DrawerEntry destination) {
    Scaffold.of(context).openEndDrawer();

    if (destination.analyticsDestination case final analyticsDestination?) {
      AnalyticsService.I.track(DrawerDestinationOpen(analyticsDestination));
    }
    destination.onTap();
  }

  void _openUnlessOnTop(
    BuildContext context,
    HomeDrawerDestination destination,
    AppRoute route,
  ) {
    if (context.router<AppRoute>().stack.last == route) return;
    Scaffold.of(context).openEndDrawer();
    AnalyticsService.I.track(DrawerDestinationOpen(destination));
    unawaited(route.push(context));
  }

  Future<void> _signOut(HomeCubit homeCubit) async {
    final lostNotebookMarks = await homeCubit.signOut();
    if (lostNotebookMarks == 0) return;

    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          '${lostNotebookMarks.inArabicDigits} علامة في النوتة الروحية '
          'متبعتتش قبل الخروج '
          'واتمسحت',
          key: HomeDrawerKeys.lostNotebookMarks,
        ),
      ),
    );
  }
}

abstract final class HomeDrawerKeys extends WidgetKeys {
  static const Key lostNotebookMarks = ValueKey(
    (HomeDrawerKeys, #lostNotebookMarks),
  );

  static const Key switchMode = ValueKey((HomeDrawerKeys, #switchMode));
  static const Key manageUsers = ValueKey((HomeDrawerKeys, #manageUsers));
  static const Key exportData = ValueKey((HomeDrawerKeys, #exportData));
  static const Key signOut = ValueKey((HomeDrawerKeys, #signOut));
  static const Key advancedSearch = ValueKey((HomeDrawerKeys, #advancedSearch));
}
