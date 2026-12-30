import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_options.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_rights.dart';
import 'package:church_admin/src/features/data_analysis/application/meetings_analysis_cubit.dart';
import 'package:church_admin/src/features/data_analysis/application/meetings_analysis_state.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_granularity.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_range_selector_tile.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/meetings_attendance_view.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/single_day_attendance_view.dart';
import 'package:church_admin/src/features/data_analysis/utils/date_time_range_single_day.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingsAnalysisScreen extends ConsumerStatefulWidget {
  final String title;
  final DateTimeRangePreset initialRangePreset;
  final MeetingsAnalysisSubject subject;

  const MeetingsAnalysisScreen({
    required this.title,
    required this.initialRangePreset,
    required this.subject,
    super.key,
  });

  @override
  ConsumerState<MeetingsAnalysisScreen> createState() =>
      _MeetingsAnalysisScreenState();
}

class _MeetingsAnalysisScreenState
    extends ConsumerState<MeetingsAnalysisScreen> {
  late DateTimeRangePreset _rangePreset = widget.initialRangePreset;

  late AttendanceGranularity _granularity =
      AttendanceGranularity.bestForDuration(
        _rangePreset.duration,
      );

  DateTimeRange get _range => _rangePreset.range;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).dataAnalysis;
    final textTheme = TextTheme.of(context);

    return BlocProvider(
      create: (_) => MeetingsAnalysisCubit(
        subject: widget.subject,
        initialRangePreset: _rangePreset,
        dao: ref.read(databaseServiceProvider).meetings,
        classesDao: ref.read(databaseServiceProvider).classes,
        analyticsService: AnalyticsService.I,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          actions: [
            if (widget.subject
                case MeetingAnalysisSubject(
                  :final meeting,
                )
                when AttendanceExportRights.resolve(
                  user: ref.read(authBlocProvider).currentUserData,
                  meeting: meeting,
                ).canExport)
              IconButton(
                key: MeetingsAnalysisScreenKeys.export,
                tooltip: texts.meetingsScreen.exportAttendance,
                icon: const Icon(Symbols.upload_file),
                onPressed: () => _openExport(context, meeting),
              ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Builder(
                builder: (context) => AttendanceRangeSelectorTile(
                  preset: _rangePreset,
                  onChanged: (preset) => _applyPreset(context, preset),
                ),
              ),
              if (!_range.isSingleDay)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 16,
                    end: 24,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    spacing: 8,
                    children: [
                      Text(
                        texts.meetingsScreen.splitBy,
                        style: textTheme.titleMedium,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          reverse: true,
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            spacing: 8,
                            children: [
                              for (final g in AttendanceGranularity.values)
                                ChoiceChip(
                                  shape: const StadiumBorder(),
                                  label: Text(
                                    texts.granularity(granularity: g),
                                  ),
                                  selected: _granularity == g,
                                  onSelected: (_) =>
                                      _selectGranularityIfChanged(g),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 16),
              BlocBuilder<MeetingsAnalysisCubit, MeetingsAnalysisState>(
                builder: (context, state) => switch (state) {
                  MeetingsAnalysisLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  MeetingsAnalysisError(:final error) => Center(
                    child: Column(
                      spacing: 8,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(texts.meetingsScreen.loadFailed(error: error)),
                        OutlinedButton.icon(
                          onPressed: () => _retry(context),
                          icon: const Icon(Icons.refresh),
                          label: Text(texts.meetingsScreen.retry),
                        ),
                      ],
                    ),
                  ),
                  MeetingsAnalysisLoaded(
                    :final SingleDayMeetingsAttendanceAnalysis analysis,
                  ) =>
                    SingleDayAttendanceView(analysis: analysis),
                  MeetingsAnalysisLoaded(:final analysis) =>
                    MeetingsAttendanceView(
                      analysis: analysis,
                      granularity: _granularity,
                    ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _applyPreset(BuildContext context, DateTimeRangePreset preset) {
    setState(() {
      _rangePreset = preset;
      _granularity = AttendanceGranularity.bestForDuration(
        _rangePreset.duration,
      );
    });

    unawaited(context.read<MeetingsAnalysisCubit>().load(preset));
  }

  void _selectGranularityIfChanged(AttendanceGranularity granularity) {
    if (granularity == _granularity) return;

    AnalyticsService.I.track(
      AnalysisGranularitySelect(
        granularity,
        autoGranularity: AttendanceGranularity.bestForDuration(
          _rangePreset.duration,
        ),
      ),
    );
    setState(() => _granularity = granularity);
  }

  void _openExport(BuildContext context, Meeting meeting) => unawaited(
    AttendanceExportRoute(
      meeting: meeting,
      initialOptions: AttendanceExportOptions(
        period: _rangePreset,
        audience: meeting.audience,
      ),
    ).push(context),
  );

  void _retry(BuildContext context) {
    AnalyticsService.I.track(const AnalysisRetryTap());
    unawaited(context.read<MeetingsAnalysisCubit>().load(_rangePreset));
  }
}

abstract final class MeetingsAnalysisScreenKeys extends WidgetKeys {
  static const Key export = ValueKey((MeetingsAnalysisScreenKeys, #export));
}
