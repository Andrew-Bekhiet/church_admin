import 'package:church_admin/src/features/user_management/application/manage_users_view.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/user_admin_group.dart';
import 'package:equatable/equatable.dart';

class ManageUsersState with Equatable {
  final List<User> users;
  final bool isLoading;
  final String searchQuery;
  final ManageUsersView preferredView;
  final Object? error;

  ManageUsersView get view =>
      searchQuery.isEmpty ? preferredView : ManageUsersView.flat;

  List<UserAdminGroup> get groups => UserAdminGroup.groupUsers(users);

  @override
  List<Object?> get props => [
    users,
    isLoading,
    searchQuery,
    preferredView,
    error,
  ];

  const ManageUsersState({
    this.users = const [],
    this.isLoading = true,
    this.searchQuery = '',
    this.preferredView = ManageUsersView.grouped,
    this.error,
  });

  ManageUsersState copyWith({
    List<User>? users,
    bool? isLoading,
    String? searchQuery,
    ManageUsersView? preferredView,
    Object? error,
  }) => ManageUsersState(
    users: users ?? this.users,
    isLoading: isLoading ?? this.isLoading,
    searchQuery: searchQuery ?? this.searchQuery,
    preferredView: preferredView ?? this.preferredView,
    error: error,
  );
}
