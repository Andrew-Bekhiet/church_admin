import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/requests_in_words.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Says what the [ServantRequestsCubit] above it did. It stands as long as the
/// page does, so an answer is said whichever part of the page is open.
class ServantRequestsOutcomeListener extends StatelessWidget {
  final Widget child;

  const ServantRequestsOutcomeListener({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ServantRequestsCubit, ServantRequestsState>(
      listener: _report,
      child: child,
    );
  }

  // Says what an action did, and reloads the cohorts on a 403.
  void _report(BuildContext context, ServantRequestsState state) {
    final texts = Translations.of(context).notebookRequests;
    final bootstrap = context.read<SpiritualNotebookBootstrapCubit>();
    if (state
        case ServantRequestsLoadFailed(
              error: CoreForbiddenException(),
            ) ||
            ServantRequestsActionFailed(error: CoreForbiddenException())) {
      unawaited(bootstrap.load(force: true));
    }
    final message = switch (state) {
      ServantRequestsActionDone(:final outcome) => switch (outcome) {
        LinkRequestApproved(:final typedName) => texts.outcome.linkApproved(
          name: typedName,
        ),
        LinkRequestRejected(:final typedName) => texts.outcome.linkRejected(
          name: typedName,
        ),
        JoinedByLinkKept(:final typedName) => texts.outcome.joinedKept(
          name: typedName,
        ),
        JoinedByLinkRemoved(:final typedName) => texts.outcome.joinedRemoved(
          name: typedName,
        ),
        LinkRequestsApprovedAll(:final count) => switch (count) {
          0 => texts.outcome.noLinksApproved,
          _ => texts.outcome.linksApproved(requests: count.requestsInWords),
        },
        EditRequestApproved(:final displayName, waitsForChurchAdmin: true) =>
          texts.outcome.editApprovedWaits(name: displayName),
        EditRequestApproved(:final displayName) => texts.outcome.editApproved(
          name: displayName,
        ),
        EditRequestRejected(:final displayName) => texts.outcome.editRejected(
          name: displayName,
        ),
      },
      ServantRequestsActionFailed(error: CoreConflictException()) =>
        texts.outcome.alreadyDecided,
      ServantRequestsActionFailed(:final error) => error.userMessage,
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          key: ServantRequestsOutcomeListenerKeys.outcomeMessage,
        ),
      ),
    );
  }
}

abstract final class ServantRequestsOutcomeListenerKeys extends WidgetKeys {
  static const Key outcomeMessage = ValueKey(
    (ServantRequestsOutcomeListenerKeys, #outcomeMessage),
  );
}
