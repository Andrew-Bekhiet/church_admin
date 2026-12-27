import 'package:flutter/widgets.dart';

class PublicCounter extends StatefulWidget {
  const PublicCounter({super.key});

  @override
  State<PublicCounter> createState() => _PublicCounterState();
}

class _PublicCounterState extends State<PublicCounter> {
  @override
  Widget build(BuildContext context) => const _Hidden();

  @override
  void dispose() {
    super.dispose();
  }
}

// expect_lint: avoid_private_widget_classes
class _Hidden extends StatelessWidget {
  const _Hidden();

  @override
  Widget build(BuildContext context) => const SizedBox();
}

class AsyncDisposeState extends State<PublicCounter> {
  @override
  Widget build(BuildContext context) => const SizedBox();

  @override
  // expect_lint: dispose_last, dispose_returns_void
  Future<void> dispose() async {
    super.dispose();
  }

  void afterDispose() {}
}
