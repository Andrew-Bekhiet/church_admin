import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_account_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/core_session_gate.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_account_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// «حسابي»: the servant's inbox, reminders, notification preferences,
/// followers and claim code, under [CoreSessionGate].
class ServantAccountScreen extends ConsumerStatefulWidget {
  const ServantAccountScreen({super.key});

  @override
  ConsumerState<ServantAccountScreen> createState() =>
      _ServantAccountScreenState();
}

class _ServantAccountScreenState extends ConsumerState<ServantAccountScreen> {
  late final ServantAccountCubit _cubit = ServantAccountCubit(
    notebookApi: ref.read(coreNotebookApiProvider),
    bootstrap: ref.read(spiritualNotebookBootstrapCubitProvider),
  );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookAccount;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: Text(texts.title)),
        body:
            BlocBuilder<
              SpiritualNotebookBootstrapCubit,
              SpiritualNotebookBootstrapState
            >(
              builder: (context, bootstrap) => switch (bootstrap.profile) {
                null when bootstrap.isLoading => const NotebookSkeleton.page(
                  key: ServantAccountScreenKeys.loading,
                  shape: NotebookSkeletonShape.cards,
                ),
                null => CoreStatusView.retryableError(
                  title: texts.loadFailed,
                  message: bootstrap.error?.userMessage,
                  onRetry: () => unawaited(
                    context.read<SpiritualNotebookBootstrapCubit>().load(
                      force: true,
                    ),
                  ),
                ),
                final profile => ServantAccountView(profile: profile),
              },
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

abstract final class ServantAccountScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey((ServantAccountScreenKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantAccountScreenKeys, #loadFailed),
  );
}
