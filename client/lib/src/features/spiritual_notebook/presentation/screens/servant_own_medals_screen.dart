import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_own_medals_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_own_medals_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_medals_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's own medals, «أوسمتي», opened from «نوتتي» or a medal push.
class ServantOwnMedalsScreen extends ConsumerStatefulWidget {
  final String profileId;

  const ServantOwnMedalsScreen({required this.profileId, super.key});

  @override
  ConsumerState<ServantOwnMedalsScreen> createState() =>
      _ServantOwnMedalsScreenState();
}

class _ServantOwnMedalsScreenState
    extends ConsumerState<ServantOwnMedalsScreen> {
  late final ServantOwnMedalsCubit _cubit = ServantOwnMedalsCubit(
    notebookApi: ref.read(coreNotebookApiProvider),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load(widget.profileId));
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return BlocBuilder<ServantOwnMedalsCubit, ServantOwnMedalsState>(
      bloc: _cubit,
      builder: (_, state) => switch (state) {
        ServantOwnMedalsLoaded(:final medals) => ServantMemberMedalsScreen(
          title: texts.notebookMedals.ownTitle,
          medals: medals,
        ),
        ServantOwnMedalsLoading() => Scaffold(
          appBar: AppBar(
            title: Text(
              texts.notebookMedals.ownTitle,
              key: ServantOwnMedalsScreenKeys.title,
            ),
          ),
          body: const NotebookSkeleton.page(
            key: ServantOwnMedalsScreenKeys.loading,
            shape: NotebookSkeletonShape.grid,
          ),
        ),
        ServantOwnMedalsLoadFailed(:final error) => Scaffold(
          appBar: AppBar(
            title: Text(
              texts.notebookMedals.ownTitle,
              key: ServantOwnMedalsScreenKeys.title,
            ),
          ),
          body: CoreStatusView(
            key: ServantOwnMedalsScreenKeys.loadFailed,
            icon: Symbols.error_outline,
            title: texts.notebookMedals.loadFailed,
            subtitle: error.userMessage,
            actionLabel: texts.notebook.actions.retry,
            onAction: () => unawaited(_cubit.load(widget.profileId)),
          ),
        ),
      },
    );
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ServantOwnMedalsScreenKeys extends WidgetKeys {
  static const Key title = ValueKey((ServantOwnMedalsScreenKeys, #title));
  static const Key loading = ValueKey((ServantOwnMedalsScreenKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantOwnMedalsScreenKeys, #loadFailed),
  );
}
