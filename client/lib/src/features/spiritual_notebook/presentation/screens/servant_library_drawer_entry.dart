import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «المكتبة» in home's drawer, only while the library is on for the servant's
/// profile and has not answered that it is off for him.
class ServantLibraryDrawerEntry extends StatelessWidget {
  final VoidCallback onOpen;

  const ServantLibraryDrawerEntry({required this.onOpen, super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      SpiritualNotebookBootstrapCubit,
      SpiritualNotebookBootstrapState,
      bool
    >(
      bloc: SpiritualNotebookBootstrapCubit.I,
      selector: (bootstrap) =>
          (bootstrap.profile?.hasFeature(CoreFeature.library) ?? false) &&
          !bootstrap.isLibraryReportedOff,
      builder: (context, isLibraryOn) => isLibraryOn
          ? ListTile(
              key: ServantLibraryDrawerEntryKeys.self,
              leading: const Icon(Symbols.local_library),
              title: const Text('المكتبة'),
              onTap: onOpen,
            )
          : const SizedBox.shrink(),
    );
  }
}

abstract final class ServantLibraryDrawerEntryKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantLibraryDrawerEntryKeys, #self));
}
