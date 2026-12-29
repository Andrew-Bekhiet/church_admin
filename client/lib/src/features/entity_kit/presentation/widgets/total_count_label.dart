import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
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
          key: TotalCountLabelKeys.count,
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

abstract final class TotalCountLabelKeys extends WidgetKeys {
  static const Key count = ValueKey((TotalCountLabelKeys, #count));
}
