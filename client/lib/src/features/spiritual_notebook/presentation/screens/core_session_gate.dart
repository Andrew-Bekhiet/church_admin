import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [child] once the servant has a Core session, and provides
/// [SpiritualNotebookBootstrapCubit] to it.
class CoreSessionGate extends ConsumerStatefulWidget {
  final Widget child;

  /// The page's title while the session is not ready. With one, a route can
  /// open on the gate itself: every state but ready shows under an app bar
  /// with this title, and [child] brings its own once ready.
  final String? title;

  /// The shape of a page that holds its place while the session loads; a
  /// spinner otherwise.
  final NotebookSkeletonShape? loadingShape;

  // Whether the states before ready show: a loader, or why the notebook is
  // out of reach and a way to retry.
  final bool _showsStatus;

  const CoreSessionGate({
    required this.child,
    this.title,
    this.loadingShape,
    super.key,
  }) : _showsStatus = true;

  /// Shows nothing until the session is ready, for a part of a page that is
  /// not the notebook's own (the home's cards): the Core loading, or out of
  /// reach, is not that page's business.
  const CoreSessionGate.quiet({required this.child, super.key})
    : title = null,
      loadingShape = null,
      _showsStatus = false;

  @override
  ConsumerState<CoreSessionGate> createState() => _CoreSessionGateState();
}

class _CoreSessionGateState extends ConsumerState<CoreSessionGate> {
  late final CoreSessionCubit _sessionCubit = ref.read(
    coreSessionCubitProvider,
  );
  late final SpiritualNotebookBootstrapCubit _bootstrapCubit = ref.read(
    spiritualNotebookBootstrapCubitProvider,
  );
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () => unawaited(_sessionCubit.ensureSessionAfterOutage()),
    );
    unawaited(_sessionCubit.ensureSession());
    if (_sessionCubit.state is CoreSessionReady) {
      unawaited(_bootstrapCubit.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebook;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final switchDuration = disableAnimations
        ? Duration.zero
        : Durations.medium2;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _sessionCubit),
        BlocProvider.value(value: _bootstrapCubit),
      ],
      child: BlocConsumer<CoreSessionCubit, CoreSessionState>(
        listener: (_, sessionState) {
          if (sessionState is CoreSessionReady) {
            unawaited(_bootstrapCubit.load());
          }
        },
        builder: (_, sessionState) {
          final status = switch (sessionState) {
            CoreSessionInitial() ||
            CoreSessionLoading() => switch (widget.loadingShape) {
              final shape? => NotebookSkeleton.page(
                key: CoreSessionGateKeys.loading,
                shape: shape,
              ),
              null => const Center(
                key: CoreSessionGateKeys.loading,
                child: CircularProgressIndicator(),
              ),
            },
            CoreSessionNotProvisioned() => CoreStatusView(
              key: CoreSessionGateKeys.notProvisioned,
              icon: Symbols.hourglass_top,
              title: texts.sessionGate.notProvisionedTitle,
              subtitle: texts.sessionGate.notProvisionedHint,
              actionLabel: texts.actions.tryAgain,
              onAction: () => unawaited(_sessionCubit.retry()),
            ),
            CoreSessionUnavailable() => CoreStatusView(
              key: CoreSessionGateKeys.unavailable,
              icon: Symbols.cloud_off,
              title: texts.sessionGate.unavailableTitle,
              subtitle: texts.sessionGate.unavailableHint,
              actionLabel: texts.actions.retry,
              onAction: () => unawaited(_sessionCubit.retry()),
            ),
            CoreSessionSignedOut() => CoreStatusView(
              key: CoreSessionGateKeys.signedOut,
              icon: Symbols.lock,
              title: texts.sessionGate.signedOutTitle,
              subtitle: texts.sessionGate.signedOutHint,
              actionLabel: texts.actions.retry,
              onAction: () => unawaited(_sessionCubit.retry()),
            ),
            CoreSessionReady() => null,
          };

          return AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: switch ((status, widget.title)) {
              (null, _) => KeyedSubtree(
                key: CoreSessionGateKeys.ready,
                child: widget.child,
              ),
              _ when !widget._showsStatus => const SizedBox.shrink(
                key: CoreSessionGateKeys.quiet,
              ),
              (final status?, final title?) => Scaffold(
                appBar: AppBar(
                  title: Text(title, key: CoreSessionGateKeys.title),
                ),
                body: status,
              ),
              (final status?, null) => status,
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();

    super.dispose();
  }
}

abstract final class CoreSessionGateKeys extends WidgetKeys {
  static const Key loading = ValueKey((CoreSessionGateKeys, #loading));
  static const Key notProvisioned = ValueKey(
    (CoreSessionGateKeys, #notProvisioned),
  );
  static const Key unavailable = ValueKey((CoreSessionGateKeys, #unavailable));
  static const Key signedOut = ValueKey((CoreSessionGateKeys, #signedOut));
  static const Key ready = ValueKey((CoreSessionGateKeys, #ready));
  static const Key title = ValueKey((CoreSessionGateKeys, #title));
  static const Key quiet = ValueKey((CoreSessionGateKeys, #quiet));
}
