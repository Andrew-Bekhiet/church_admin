import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:material_ui/material_ui.dart';

class TotalCountLabel extends StatelessWidget {
  final Stream<String?> countStream;

  const TotalCountLabel({required this.countStream, super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: countStream,
      builder: (context, snapshot) => SessionReplayUnmask(
        child: Text(
          snapshot.data ?? '',
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
