import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/dot_field.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/home/application/home_search_cubit.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_state.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_view.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_type.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

class ManageUsersCubit extends Cubit<ManageUsersState> {
  static const int _pageSize = 1000;

  final BehaviorSubject<String?> _search = BehaviorSubject.seeded(null);
  late final StreamSubscription<List<User>> _usersSubscription;
  late final StreamSubscription<String> _searchTrackingSubscription;
  final UsersDAO _usersDao;
  final AnalyticsService _analyticsService;
  final LoggingService _loggingService;
  late final PaginatableStreamBase<User> _users = _usersDao.streamAllWithConfig(
    streamAllConfig: _usersDao.baseStreamAllConfig,
    searchQuery: _search.stream,
    where: Stream.value([
      Filter(const DotField(), LogicalOperator.or, [
        Filter(
          UserFields().currentUserCanManageThisUser,
          PrimitiveOperator.eq,
          true,
        ),
        Filter(
          UserFields().userType,
          MultiSelectOperator.noneOf,
          [UserType.human.storedName],
        ),
      ]),
    ]),
    overrideTotalLimit: _pageSize,
  );

  ManageUsersCubit({
    UsersDAO? usersDao,
    AnalyticsService? analyticsService,
    LoggingService? loggingService,
  }) : _usersDao = usersDao ?? DatabaseService.I.users,
       _analyticsService = analyticsService ?? AnalyticsService.I,
       _loggingService = loggingService ?? LoggingService.I,
       super(const ManageUsersState()) {
    _usersSubscription = _users.listen(
      _loadNextPage,
      onError: _reportAndShowLoadError,
    );

    _searchTrackingSubscription = _search
        .debounceTime(HomeSearchCubit.debounceDuration)
        .distinct()
        .whereNotNull()
        .listen(
          (query) => _analyticsService.track(
            ManageUsersSearchRun(
              queryLength: query.length,
              preferredView: state.preferredView,
            ),
          ),
        );
  }

  void search(String query) {
    _search.add(query.isEmpty ? null : query);
    emit(state.copyWith(searchQuery: query, isLoading: true));
  }

  void showGrouped() => _showView(ManageUsersView.grouped);

  void showFlat() => _showView(ManageUsersView.flat);

  void _showView(ManageUsersView view) {
    _analyticsService.track(ManageUsersViewSwitch(view));
    emit(state.copyWith(preferredView: view));
  }

  void _reportAndShowLoadError(Object error, StackTrace stackTrace) {
    unawaited(
      _loggingService.exception(
        LogRecord(
          moduleName: '$ManageUsersCubit',
          eventName: 'loadUsers',
          error: error,
          stackTrace: stackTrace,
        ),
      ),
    );
    emit(state.copyWith(isLoading: false, error: error));
  }

  void _loadNextPage(List<User> users) {
    emit(state.copyWith(users: users, isLoading: _users.hasMore));

    if (_users.hasMore) unawaited(_users.listenToNextPage());
  }

  @override
  Future<void> close() async {
    await _usersSubscription.cancel();
    await _searchTrackingSubscription.cancel();
    await _users.dispose();
    await _search.close();
    await super.close();
  }
}
