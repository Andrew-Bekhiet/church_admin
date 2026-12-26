import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_filter_section.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_period_field.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_start_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceExportOptionsView extends StatelessWidget {
  final AttendanceExportChoosing state;

  const AttendanceExportOptionsView({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AttendanceExportCubit>();
    final meeting = cubit.meeting;
    final AttendanceExportChoosing(
      :options,
      :studyYears,
      :heldDays,
      :forecast,
    ) = state;
    final onlyServantsOfWholeGroup =
        meeting.groupId != null && !options.audience.includesPersons;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                MeetingColorStripe(
                  color: meeting.color,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 16, 8),
                    child: Text(
                      meeting.name,
                      style: TextTheme.of(context).titleLarge,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      AttendanceExportPeriodField(
                        period: options.period,
                        heldDays: heldDays,
                        heldDayColor: meeting.color,
                        onChanged: cubit.changePeriod,
                      ),
                      if (meeting.audience ==
                          MeetingAudience.personsAndServants)
                        AttendanceExportFilterSection(
                          icon: Symbols.groups,
                          title: 'الفئة',
                          chips: [
                            for (final (audience, label) in const [
                              (MeetingAudience.personsAndServants, 'الكل'),
                              (MeetingAudience.onlyPersons, 'المخدومين'),
                              (MeetingAudience.onlyServants, 'الخدام'),
                            ])
                              ChoiceChip(
                                key:
                                    AttendanceExportOptionsViewKeys.audienceFor(
                                      audience,
                                    ),
                                label: Text(label),
                                selected: options.audience == audience,
                                onSelected: (_) =>
                                    cubit.changeAudience(audience),
                              ),
                          ],
                        ),
                      if (!onlyServantsOfWholeGroup &&
                          meeting.serviceStudyYear == null &&
                          studyYears.length > 1)
                        AttendanceExportFilterSection(
                          icon: Symbols.school,
                          title: 'السنوات الدراسية',
                          chips: [
                            ChoiceChip(
                              key:
                                  AttendanceExportOptionsViewKeys.allStudyYears,
                              label: const Text('الكل'),
                              selected: options.studyYears.isEmpty,
                              onSelected: (_) => cubit.chooseAllStudyYears(),
                            ),
                            for (final studyYear in studyYears)
                              FilterChip(
                                key:
                                    AttendanceExportOptionsViewKeys.studyYearFor(
                                      studyYear,
                                    ),
                                label: Text(studyYear.name),
                                selected: options.studyYears.contains(
                                  studyYear.order,
                                ),
                                onSelected: (_) =>
                                    cubit.toggleStudyYear(studyYear),
                              ),
                          ],
                        ),
                      if (!onlyServantsOfWholeGroup &&
                          meeting.serviceGender == Gender.any)
                        AttendanceExportFilterSection(
                          icon: Symbols.wc,
                          title: 'النوع',
                          chips: [
                            for (final gender in const [
                              Gender.any,
                              Gender.male,
                              Gender.female,
                            ])
                              ChoiceChip(
                                key: AttendanceExportOptionsViewKeys.genderFor(
                                  gender,
                                ),
                                label: Text(gender.groupLabel),
                                selected: options.gender == gender,
                                onSelected: (_) => cubit.changeGender(gender),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        AttendanceExportStartBar(
          forecast: forecast,
          hasUncountedServants:
              !meeting.isArchived &&
              options.audience.includesServants &&
              options.isFiltered,
          onStart: () => unawaited(cubit.startExport()),
        ),
      ],
    );
  }
}

abstract final class AttendanceExportOptionsViewKeys extends WidgetKeys {
  static const Key allStudyYears = ValueKey((
    AttendanceExportOptionsViewKeys,
    #allStudyYears,
  ));

  static Key audienceFor(MeetingAudience audience) =>
      ValueKey((AttendanceExportOptionsViewKeys, #audienceFor, audience));

  static Key studyYearFor(StudyYear studyYear) => ValueKey((
    AttendanceExportOptionsViewKeys,
    #studyYearFor,
    studyYear.order,
  ));

  static Key genderFor(Gender gender) =>
      ValueKey((AttendanceExportOptionsViewKeys, #genderFor, gender));
}
