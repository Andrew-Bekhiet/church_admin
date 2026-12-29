import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/widgets/splash_branding.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AppSwitcherPrivacyCover extends ConsumerStatefulWidget {
  static const Color _nativeSplashColor = Color(0xFFE2CABF);

  final Widget child;

  const AppSwitcherPrivacyCover({required this.child, super.key});

  @override
  ConsumerState<AppSwitcherPrivacyCover> createState() =>
      _AppSwitcherPrivacyCoverState();
}

class _AppSwitcherPrivacyCoverState
    extends ConsumerState<AppSwitcherPrivacyCover>
    with WidgetsBindingObserver {
  late bool _isCovered = _mustCoverIn(WidgetsBinding.instance.lifecycleState);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_isCovered)
          const ColoredBox(
            key: AppSwitcherPrivacyCoverKeys.cover,
            color: AppSwitcherPrivacyCover._nativeSplashColor,
            child: Padding(
              padding: EdgeInsets.only(bottom: 24),
              child: SplashBranding(),
            ),
          ),
      ],
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final mustCover = _mustCoverIn(state);
    if (mustCover == _isCovered) return;

    setState(() => _isCovered = mustCover);
  }

  bool _mustCoverIn(AppLifecycleState? state) {
    if (!ref.read(currentPlatformServiceProvider).isIOS ||
        ref.read(localAuthServiceProvider).isAuthenticationInProgress) {
      return false;
    }

    return switch (state) {
      AppLifecycleState.inactive ||
      AppLifecycleState.hidden ||
      AppLifecycleState.paused => true,
      AppLifecycleState.resumed || AppLifecycleState.detached || null => false,
    };
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

abstract final class AppSwitcherPrivacyCoverKeys extends WidgetKeys {
  static const Key cover = ValueKey((AppSwitcherPrivacyCoverKeys, #cover));
}
