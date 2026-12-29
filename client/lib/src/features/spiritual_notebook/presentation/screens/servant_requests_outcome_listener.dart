import 'dart:async';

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
        LinkRequestApproved(:final typedName) => 'تم قبول طلب $typedName',
        LinkRequestRejected(:final typedName) => 'تم رفض طلب $typedName',
        JoinedByLinkKept(:final typedName) => '$typedName فضل في الفصل',
        JoinedByLinkRemoved(:final typedName) => '$typedName اتشال من الفصل',
        LinkRequestsApprovedAll(:final count) => switch (count) {
          0 => 'مفيش طلبات اتأكدت',
          _ => 'تم تأكيد ${count.requestsInWords}',
        },
        EditRequestApproved(:final displayName, waitsForChurchAdmin: true) =>
          'تمت الموافقة على تعديل $displayName، '
              'وهيظهر في بياناته بعد شوية',
        EditRequestApproved(:final displayName) =>
          'تمت الموافقة على تعديل $displayName',
        EditRequestRejected(:final displayName) => 'تم رفض تعديل $displayName',
      },
      ServantRequestsActionFailed(error: CoreConflictException()) =>
        'الطلب ده اتحسم قبل كده بشكل تاني، حدّثنا القائمة',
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
