import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_outcome_listener.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/request_cohorts_while_shown.dart';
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
  late final ServantRequestsCubit _cubit = ServantRequestsCubit(
    supervisionApi: globalProviderContainer.read(coreSupervisionApiProvider),
    personResolver: globalProviderContainer.read(
      personDirectoryResolverProvider,
    ),
  );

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
