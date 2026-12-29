import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:material_ui/material_ui.dart';

class SplashBranding extends StatelessWidget {
  final Widget? footer;

  const SplashBranding({this.footer, super.key});

  @override
  Widget build(BuildContext context) {
    return SessionReplayUnmask(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: Image.asset('assets/logo.png')),
            Image.asset('assets/branding.png', height: 80),
            ?footer,
          ],
        ),
      ),
    );
  }
}
