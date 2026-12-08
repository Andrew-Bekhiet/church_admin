import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// «فصلي» on the home, for a servant with a class: «قريبا» until following
/// his members opens.
///
/// Goes under [CoreSessionGate.quiet], which provides the bootstrap.
class HomeMyClassSection extends StatelessWidget {
  const HomeMyClassSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      SpiritualNotebookBootstrapCubit,
      SpiritualNotebookBootstrapState,
      CoreCohort?
    >(
      selector: (bootstrap) => bootstrap.myClass,
      builder: (context, myClass) => switch (myClass) {
        final myClass? => HomeMyClassCard.comingSoon(
          className: myClass.name,
          tag: const SpiritualNotebookTag.comingSoon(),
        ),
        null => const SizedBox.shrink(),
      },
    );
  }
}
