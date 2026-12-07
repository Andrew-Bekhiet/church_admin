import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The bell on home's app bar: how many join and edit requests wait in all the
/// servant's classes; it opens «الطلبات». It starts his notebook session and
/// loads his cohorts, and shows nothing until they are ready or when he has no
/// class to review.
class ServantRequestsBellAction extends StatefulWidget {
  const ServantRequestsBellAction({super.key});

  @override
  State<ServantRequestsBellAction> createState() =>
      _ServantRequestsBellActionState();
}

class _ServantRequestsBellActionState extends State<ServantRequestsBellAction> {
  late final CoreSessionCubit _sessionCubit = CoreSessionCubit.I;
  late final SpiritualNotebookBootstrapCubit _bootstrapCubit =
      SpiritualNotebookBootstrapCubit.I;

  @override
  void initState() {
    super.initState();
    unawaited(_sessionCubit.ensureSession());
    if (_sessionCubit.state is CoreSessionReady) {
      unawaited(_bootstrapCubit.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CoreSessionCubit, CoreSessionState>(
      bloc: _sessionCubit,
      listener: (context, session) {
        if (session is CoreSessionReady) unawaited(_bootstrapCubit.load());
      },
      builder: (context, session) => switch (session) {
        CoreSessionReady() =>
          BlocBuilder<
            SpiritualNotebookBootstrapCubit,
            SpiritualNotebookBootstrapState
          >(
            bloc: _bootstrapCubit,
            builder: (context, bootstrap) =>
                _bootstrapCubit.requestCohorts.isEmpty
                ? const SizedBox.shrink()
                : ServantRequestsBell(
                    count: bootstrap.pendingRequestsCount,
                    onPressed: () =>
                        unawaited(const ServantRequestsRoute().push(context)),
                  ),
          ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
