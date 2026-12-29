import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/core_session_gate.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a person's page from outside a cohort list (his Church Admin page,
/// the points board): once the servant's cohorts are loaded, it finds the
/// one that holds him and replaces itself with [ServantMemberScreen] opened
/// through that cohort.
class ServantMemberLookupScreen extends StatefulWidget {
  final ResolvedPersonInfo person;

  const ServantMemberLookupScreen({required this.person, super.key});

  @override
  State<ServantMemberLookupScreen> createState() =>
      _ServantMemberLookupScreenState();
}

class _ServantMemberLookupScreenState extends State<ServantMemberLookupScreen> {
  bool _isOpeningMember = false;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookClass;

    return Scaffold(
      appBar: AppBar(title: Text(widget.person.displayName)),
      body: CoreSessionGate(
        loadingShape: NotebookSkeletonShape.member,
        child:
            BlocBuilder<
              SpiritualNotebookBootstrapCubit,
              SpiritualNotebookBootstrapState
            >(
              builder: (context, bootstrap) {
                if (bootstrap case SpiritualNotebookBootstrapFailed(
                  :final error,
                )) {
                  return CoreStatusView.retryableError(
                    key: ServantMemberLookupScreenKeys.loadFailed,
                    title: texts.loadFailed,
                    message: error.userMessage,
                    onRetry: () => unawaited(
                      context.read<SpiritualNotebookBootstrapCubit>().load(
                        force: true,
                      ),
                    ),
                  );
                }
                final cohort = switch (bootstrap) {
                  SpiritualNotebookBootstrapLoaded(:final cohorts) =>
                    widget.person.cohortIn(cohorts),
                  _ => null,
                };
                if (bootstrap is SpiritualNotebookBootstrapLoaded &&
                    cohort == null) {
                  return CoreStatusView(
                    key: ServantMemberLookupScreenKeys.notFollowed,
                    icon: Symbols.person_off,
                    title: texts.memberLookup.notFollowedTitle,
                    subtitle: texts.memberLookup.notFollowedHint,
                  );
                }
                if (cohort != null) _openMemberAfterThisFrame(cohort);

                return const NotebookSkeleton.page(
                  key: ServantMemberLookupScreenKeys.loading,
                  shape: NotebookSkeletonShape.member,
                );
              },
            ),
      ),
    );
  }

  void _openMemberAfterThisFrame(CoreCohort cohort) {
    if (_isOpeningMember) return;
    _isOpeningMember = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        ServantMemberRoute(
          cohort: cohort,
          person: widget.person,
        ).pushReplacement(context),
      );
    });
  }
}

abstract final class ServantMemberLookupScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey(
    (ServantMemberLookupScreenKeys, #loading),
  );
  static const Key notFollowed = ValueKey(
    (ServantMemberLookupScreenKeys, #notFollowed),
  );
  static const Key loadFailed = ValueKey(
    (ServantMemberLookupScreenKeys, #loadFailed),
  );
}
