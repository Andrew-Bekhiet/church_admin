import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class CoreSessionGate extends StatefulWidget {
  final Widget child;

  const CoreSessionGate({required this.child, super.key});

  @override
  State<CoreSessionGate> createState() => _CoreSessionGateState();
}

class _CoreSessionGateState extends State<CoreSessionGate> {
  late final CoreSessionCubit _sessionCubit = CoreSessionCubit.I;
  late final SpiritualNotebookBootstrapCubit _bootstrapCubit =
      SpiritualNotebookBootstrapCubit.I;

  @override
  void initState() {
    super.initState();
    unawaited(_sessionCubit.ensureSession());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _sessionCubit),
        BlocProvider.value(value: _bootstrapCubit),
      ],
      child: BlocConsumer<CoreSessionCubit, CoreSessionState>(
        listener: (context, sessionState) {
          if (sessionState is CoreSessionReady) {
            unawaited(_bootstrapCubit.load());
          }
        },
        builder: (context, sessionState) {
          if (sessionState is CoreSessionReady &&
              !_bootstrapCubit.state.hasLoaded) {
            unawaited(_bootstrapCubit.load());
          }

          return switch (sessionState) {
            CoreSessionInitial() || CoreSessionLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            CoreSessionNotProvisioned() => CoreStatusView(
              key: CoreSessionGateKeys.notProvisioned,
              icon: Symbols.hourglass_top,
              title: 'حسابك لسه بيتجهز',
              subtitle: 'أول ما بياناتك تتزامن مع النوتة الروحية هتقدر تستخدمها هنا. باقي التطبيق شغال طبيعي.',
              actionLabel: 'جرّب تاني',
              onAction: () =>
                  unawaited(_sessionCubit.signedIn(forceRefresh: true)),
            ),
            CoreSessionUnavailable() => CoreStatusView(
              key: CoreSessionGateKeys.unavailable,
              icon: Symbols.cloud_off,
              title: 'مش قادرين نوصل للنوتة دلوقتي',
              subtitle: 'تأكد من الاتصال بالإنترنت وجرّب تاني. باقي التطبيق شغال طبيعي.',
              actionLabel: 'إعادة المحاولة',
              onAction: () =>
                  unawaited(_sessionCubit.signedIn(forceRefresh: true)),
            ),
            CoreSessionSignedOut() => CoreStatusView(
              key: CoreSessionGateKeys.signedOut,
              icon: Symbols.lock,
              title: 'محتاجين نجدد الجلسة',
              subtitle: 'اضغط إعادة المحاولة لتسجيل الدخول في النوتة الروحية.',
              actionLabel: 'إعادة المحاولة',
              onAction: () =>
                  unawaited(_sessionCubit.signedIn(forceRefresh: true)),
            ),
            CoreSessionReady() => widget.child,
          };
        },
      ),
    );
  }
}

abstract final class CoreSessionGateKeys extends WidgetKeys {
  static const Key notProvisioned = ValueKey(
    (CoreSessionGateKeys, #notProvisioned),
  );
  static const Key unavailable = ValueKey((CoreSessionGateKeys, #unavailable));
  static const Key signedOut = ValueKey((CoreSessionGateKeys, #signedOut));
}
