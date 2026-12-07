import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PendingRequestsBadge extends StatelessWidget {
  final Widget child;

  const PendingRequestsBadge({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      SpiritualNotebookBootstrapCubit,
      SpiritualNotebookBootstrapState,
      int
    >(
      bloc: SpiritualNotebookBootstrapCubit.I,
      selector: (state) => state.pendingRequestsCount,
      builder: (context, count) => Badge.count(
        key: PendingRequestsBadgeKeys.self,
        count: count,
        isLabelVisible: count > 0,
        child: child,
      ),
    );
  }
}

abstract final class PendingRequestsBadgeKeys extends WidgetKeys {
  static const Key self = ValueKey((PendingRequestsBadgeKeys, #self));
}
