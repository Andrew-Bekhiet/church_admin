import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_color_stripe.dart';
import 'package:church_admin/src/features/attendance_export/application/attendance_export_cubit.dart';
import 'package:church_admin/src/features/attendance_export/application/attendance_export_state.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_filter_section.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_period_field.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_start_bar.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceExportOptionsView extends StatelessWidget {
  final AttendanceExportChoosing state;

  const AttendanceExportOptionsView({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final optionTexts = texts.attendanceExport.options;
    final cubit = context.read<AttendanceExportCubit>();
    final meeting = cubit.meeting;
    final AttendanceExportChoosing(
      :options,
      :studyYears,
      :heldDays,
      :forecast,
    ) = state;
    final canBeFiltered = options.canBeFilteredIn(meeting);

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
                    padding: const EdgeInsetsDirectional.only(
                      start: 20,
                      top: 8,
                      end: 16,
                      bottom: 8,
                    ),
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
                          title: optionTexts.audienceTitle,
                          chips: [
                            for (final audience in const [
                              MeetingAudience.personsAndServants,
                              MeetingAudience.onlyPersons,
                              MeetingAudience.onlyServants,
                            ])
                              ChoiceChip(
                                key:
                                    AttendanceExportOptionsViewKeys.audienceFor(
                                      audience,
                                    ),
                                label: Text(
                                  optionTexts.audience(audience: audience),
                                ),
                                selected: options.audience == audience,
                                onSelected: (_) =>
                                    cubit.changeAudience(audience),
                              ),
                          ],
                        ),
                      if (canBeFiltered &&
                          meeting.serviceStudyYear == null &&
                          studyYears.length > 1)
                        AttendanceExportFilterSection(
                          icon: Symbols.school,
                          title: optionTexts.studyYearsTitle,
                          chips: [
                            ChoiceChip(
                              key:
                                  AttendanceExportOptionsViewKeys.allStudyYears,
                              label: Text(optionTexts.allStudyYears),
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
                      if (canBeFiltered && meeting.serviceGender == Gender.any)
                        AttendanceExportFilterSection(
                          icon: Symbols.wc,
                          title: optionTexts.genderTitle,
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
                                label: Text(
                                  texts.entityKit.genderGroup(gender: gender),
                                ),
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
