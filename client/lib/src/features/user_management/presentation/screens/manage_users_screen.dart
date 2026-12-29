import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/title_search_field.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_cubit.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_state.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_view.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/user_edit_intent.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/manage_users_flat_list.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/manage_users_grouped_list.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/manage_users_view_toggle.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

class ManageUsersScreen extends ConsumerStatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  ConsumerState<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends ConsumerState<ManageUsersScreen> {
  final _search = BehaviorSubject<String?>.seeded(null);
  late final _cubit = ManageUsersCubit(
    usersDao: ref.read(databaseServiceProvider).users,
    analyticsService: AnalyticsService.I,
    loggingService: LoggingService.I,
  );
  late final StreamSubscription<String?> _searchSubscription;

  @override
  void initState() {
    super.initState();

    _searchSubscription = _search.listen(
      (query) => _cubit.search(query ?? ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).userManagement;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: TitleSearchField(
            searchStream: _search,
            title: Text(texts.manageUsers.title),
          ),
          actions: const [ManageUsersViewToggle()],
        ),
        body: BlocBuilder<ManageUsersCubit, ManageUsersState>(
          builder: (_, state) {
            if (state.error case final error?) {
              return Center(child: Text(error.toString()));
            }

            if (state.users.isEmpty) {
              return Center(
                child: state.isLoading
                    ? const CircularProgressIndicator()
                    : Text(texts.manageUsers.empty),
              );
            }

            return switch (state.view) {
              ManageUsersView.grouped => ManageUsersGroupedList(
                groups: state.groups,
                isLoading: state.isLoading,
              ),
              ManageUsersView.flat => ManageUsersFlatList(
                users: state.users,
                isLoading: state.isLoading,
              ),
            };
          },
        ),
        floatingActionButton: BlocBuilder<AuthBloc, AuthState>(
          bloc: ref.read(authBlocProvider),
          builder: (context, state) {
            final canCreateUsers = switch (state.unwrapped) {
              AuthAuthenticated(userData: User(:final permissions)) =>
                permissions.manageAllUsers || permissions.onboardUsers,
              _ => false,
            };

            if (!canCreateUsers) return const SizedBox.shrink();

            return FloatingActionButton.extended(
              key: ManageUsersScreenKeys.addUserButton,
              icon: const Icon(Symbols.person_add),
              label: Text(texts.manageUsers.addUser),
              onPressed: () {
                AnalyticsService.I.track(const UserCreateTap());
                unawaited(
                  const EditUserRoute(intent: CreateUser()).push(context),
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_searchSubscription.cancel());
    unawaited(_search.close());
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ManageUsersScreenKeys extends WidgetKeys {
  static const Key addUserButton = ValueKey((
    ManageUsersScreenKeys,
    #addUserButton,
  ));
}
