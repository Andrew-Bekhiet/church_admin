import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_cubit.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_state.dart';
import 'package:church_admin/src/features/user_management/application/manage_users_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ManageUsersViewToggle extends StatelessWidget {
  const ManageUsersViewToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).userManagement;

    return BlocBuilder<ManageUsersCubit, ManageUsersState>(
      builder: (context, state) {
        if (state.searchQuery.isNotEmpty) return const SizedBox.shrink();

        final cubit = context.read<ManageUsersCubit>();

        return switch (state.preferredView) {
          ManageUsersView.grouped => IconButton(
            key: ManageUsersViewToggleKeys.showFlatListButton,
            tooltip: texts.manageUsers.showFlatList,
            icon: const Icon(Symbols.format_list_bulleted),
            onPressed: cubit.showFlat,
          ),
          ManageUsersView.flat => IconButton(
            tooltip: texts.manageUsers.showGrouped,
            icon: const Icon(Symbols.account_tree),
            onPressed: cubit.showGrouped,
          ),
        };
      },
    );
  }
}

abstract final class ManageUsersViewToggleKeys extends WidgetKeys {
  static const Key showFlatListButton = ValueKey((
    ManageUsersViewToggleKeys,
    #showFlatListButton,
  ));
}
