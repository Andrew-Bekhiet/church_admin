import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «المكتبة» in home's drawer, only while the library is on for the servant's
/// profile and has not answered that it is off for him.
class ServantLibraryDrawerEntry extends ConsumerWidget {
  final VoidCallback onOpen;

  const ServantLibraryDrawerEntry({required this.onOpen, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).notebookLibrary;

    return BlocSelector<
      SpiritualNotebookBootstrapCubit,
      SpiritualNotebookBootstrapState,
      bool
    >(
      bloc: ref.read(spiritualNotebookBootstrapCubitProvider),
      selector: (bootstrap) =>
          (bootstrap.profile?.hasFeature(CoreFeature.library) ?? false) &&
          !bootstrap.isLibraryReportedOff,
      builder: (_, isLibraryOn) => isLibraryOn
          ? ListTile(
              key: ServantLibraryDrawerEntryKeys.self,
              leading: const Icon(Symbols.local_library),
              title: Text(texts.title),
              onTap: onOpen,
            )
          : const SizedBox.shrink(),
    );
  }
}

abstract final class ServantLibraryDrawerEntryKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantLibraryDrawerEntryKeys, #self));
}
