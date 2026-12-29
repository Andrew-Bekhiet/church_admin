import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// «الطلبات»: the join and edit requests of all the servant's classes, and a
/// class's invite link. It reads them only while it is shown, as reading edit
/// requests is logged for every requester.
class ServantRequestsScreen extends StatefulWidget {
  const ServantRequestsScreen({super.key});

  @override
  State<ServantRequestsScreen> createState() => _ServantRequestsScreenState();
}

class _ServantRequestsScreenState extends State<ServantRequestsScreen> {
  late final ServantRequestsCubit _cubit = ServantRequestsCubit();

  @override
  void initState() {
    super.initState();
    _cubit.followCohorts(
      context.read<SpiritualNotebookBootstrapCubit>().requestCohortsWhileShown,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<ServantRequestsCubit, ServantRequestsState>(
        listener: (context, state) {
          if (state is! ServantRequestsLoaded) return;
          context
              .read<SpiritualNotebookBootstrapCubit>()
              .setPendingRequestsCount(state.totalCount);
        },
        child: const ServantRequestsOutcomeListener(
          child: ServantRequestsView(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}
