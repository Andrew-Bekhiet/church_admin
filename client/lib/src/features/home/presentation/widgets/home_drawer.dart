import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:graphql_cache_inspector/graphql_cache_inspector.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

typedef _DrawerEntry = ({
  NavigationDrawerDestination destination,
  HomeDrawerDestination? analyticsDestination,
  VoidCallback onTap,
});

class HomeDrawer extends StatefulWidget {
  const HomeDrawer({super.key});

  @override
  State<HomeDrawer> createState() => _HomeDrawerState();
}

class _HomeDrawerState extends State<HomeDrawer> {
  @override
  void initState() {
    super.initState();
    unawaited(_askCoreForNotebook());
  }

  @override
  Widget build(BuildContext context) {
    final homeCubit = context.read<HomeCubit>();

    // Until the home has a card for it, «نوتتي» opens from here.
    return BlocSelector<
      SpiritualNotebookBootstrapCubit,
      SpiritualNotebookBootstrapState,
      bool
    >(
      bloc: SpiritualNotebookBootstrapCubit.I,
      selector: (bootstrap) => bootstrap.offersNotebook,
      builder: (context, offersNotebook) => BlocBuilder<HomeCubit, HomeState>(
        buildWhen: (previous, current) =>
            previous.mode != current.mode ||
            previous.canManageUsers != current.canManageUsers ||
            previous.account != current.account,
        builder: (context, state) {
          final destinations = <_DrawerEntry>[
            (
              destination: NavigationDrawerDestination(
                icon: Icon(state.mode.other.icon),
                label: Text('تبديل إلى ${state.mode.other.label}'),
              ),
              analyticsDestination: null,
              onTap: () => unawaited(
                homeCubit.switchMode(HomeModeSwitchEntry.drawer),
              ),
            ),
            if (offersNotebook && CoreUserRole.of(state.account).isServant)
              (
                destination: const NavigationDrawerDestination(
                  icon: Icon(Symbols.menu_book),
                  label: Text('نوتتي', key: HomeDrawerKeys.notebook),
                ),
                analyticsDestination: null,
                onTap: () => const ServantNotebookRoute().push(context),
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
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) {
                      final gqlClient = globalProviderContainer.read(
                        graphQLClientProvider,
                      );

                      return GraphqlCacheInspector(
                        title: 'GraphQL Cache',
                        data: (gqlClient.cache.store as HiveStore).box.toMap(),
                        getCacheData:
                            (gqlClient.cache.store as HiveStore).box.toMap,
                      );
                    },
                  ),
                ),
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
                        onDestinationSelected: (i) {
                          Scaffold.of(context).openEndDrawer();

                          final destination = destinations[i];
                          if (destination.analyticsDestination
                              case final analyticsDestination?) {
                            AnalyticsService.I.track(
                              DrawerDestinationOpen(analyticsDestination),
                            );
                          }
                          destination.onTap();
                        },
                        children: destinations
                            .map((entry) => entry.destination)
                            .toList(),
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
                              AboutAppService.I.showAboutDialog(context),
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
      ),
    );
  }

  /// Asks the Core whether a servant's notebook is on, so «نوتتي» shows
  /// only to one who has it; anyone else has nothing in the Core.
  Future<void> _askCoreForNotebook() async {
    final account = context.read<HomeCubit>().state.account;
    if (!CoreUserRole.of(account).isServant) return;

    final session = CoreSessionCubit.I;
    await session.ensureSession();
    if (session.state is CoreSessionReady) {
      await SpiritualNotebookBootstrapCubit.I.load();
    }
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
  static const Key notebook = ValueKey((HomeDrawerKeys, #notebook));
  static const Key lostNotebookMarks = ValueKey(
    (HomeDrawerKeys, #lostNotebookMarks),
  );

  static const Key manageUsers = ValueKey('Home Drawer Manage Users Key');
  static const Key exportData = ValueKey('Home Drawer Export Data Key');
  static const Key signOut = ValueKey('Home Drawer Sign Out Key');
  static const Key advancedSearch = ValueKey(
    'Home Drawer Advanced Search Key',
  );
}
