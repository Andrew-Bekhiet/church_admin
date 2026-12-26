import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceKodasToggle extends StatelessWidget {
  final Person person;
  final bool? tookCommunionOrNullWhileLoading;

  const AttendanceKodasToggle({
    required this.person,
    required this.tookCommunionOrNullWhileLoading,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return AttendanceLabelledToggle(
      selected: tookCommunionOrNullWhileLoading ?? false,
      label: 'تناول',
      semanticsLabel: 'تناول ${person.name}',
      icon: const KodasChaliceIcon(),
      fillColor: colorScheme.primary,
      iconColor: colorScheme.onPrimary,
      selectedLabelColor: colorScheme.primary,
      onTap: switch (tookCommunionOrNullWhileLoading) {
        null => null,
        _ => () => _toggle(context),
      },
    );
  }

  void _toggle(BuildContext context) {
    unawaited(context.read<RecordKodasCubit>().toggleKodas(person));
    const AttendanceMarkedNotification().dispatch(context);
  }
}
