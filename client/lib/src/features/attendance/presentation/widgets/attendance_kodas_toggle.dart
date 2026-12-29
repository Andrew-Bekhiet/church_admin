import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/application/record_kodas_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_kodas_state.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_labelled_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_marked_notification.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/kodas_chalice_icon.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceKodasToggle extends StatelessWidget {
  final Person person;

  const AttendanceKodasToggle({required this.person, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).attendance;
    final colorScheme = ColorScheme.of(context);
    final tookKodas = context.select<RecordKodasCubit, bool?>(
      (cubit) => switch (cubit.state) {
        final RecordKodasReady ready => ready.tookKodas(person.id),
        RecordKodasLoading() || RecordKodasHidden() => null,
      },
    );

    return AttendanceLabelledToggle(
      selected: tookKodas ?? false,
      label: texts.communionToggle.label,
      semanticsLabel: texts.communionToggle.semantics(name: person.name),
      icon: const KodasChaliceIcon(),
      fillColor: colorScheme.primary,
      iconColor: colorScheme.onPrimary,
      selectedLabelColor: colorScheme.primary,
      onTap: switch (tookKodas) {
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
