import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/features/data_analysis/application/person_meetings_cubit.dart';
import 'package:church_admin/src/features/data_analysis/application/person_meetings_state.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_analysis_options.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_analysis_section.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_analysis_content.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_analysis_error_view.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

typedef AnalysisBodyBuilder = Widget Function(
  BuildContext context,
  PersonAnalysisOptions options,
  int refreshTick,
);

class AttendanceAnalysisScaffold extends ConsumerStatefulWidget {
  final String title;
  final String? personId;
  final bool? asServant;
  final DateTimeRangePreset initialRangePreset;
  final PersonAnalysisOptions? initialOptions;
  final List<PersonAnalysisSection> sections;
  final AnalysisBodyBuilder bodyBuilder;

  const AttendanceAnalysisScaffold({
    required this.title,
    required this.initialRangePreset,
    required this.sections,
    required this.bodyBuilder,
    this.initialOptions,
    this.personId,
    this.asServant,
    super.key,
  });

  @override
  ConsumerState<AttendanceAnalysisScaffold> createState() =>
      _AttendanceAnalysisScaffoldState();
}

class _AttendanceAnalysisScaffoldState
    extends ConsumerState<AttendanceAnalysisScaffold> {
  late DateTimeRangePreset _preset = widget.initialRangePreset;
  late PersonAnalysisOptions _options =
      widget.initialOptions?.copyWith(
        dateRange: widget.initialRangePreset.range,
      ) ??
      PersonAnalysisOptions(dateRange: widget.initialRangePreset.range);

  int _refreshTick = 0;

  bool _seededMeetings = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Symbols.refresh),
            tooltip: Translations.of(context).dataAnalysis.scaffold.refresh,
          ),
        ],
      ),
      body: switch (widget.personId) {
        null => AttendanceAnalysisContent(
          personId: null,
          meetings: const [],
          preset: _preset,
          options: _options,
          sections: widget.sections,
          refreshTick: _refreshTick,
          bodyBuilder: widget.bodyBuilder,
          onPresetChanged: _applyPreset,
          onToggleSection: _toggleSection,
          onMeetingsChanged: _applyMeetings,
        ),
        final String personId => BlocProvider(
          create: (_) => PersonMeetingsCubit(
            personId: personId,
            asServant: widget.asServant,
            dao: ref.read(databaseServiceProvider).meetings,
          ),
          child: BlocConsumer<PersonMeetingsCubit, PersonMeetingsState>(
            listener: (_, state) {
              if (state is! PersonMeetingsLoaded) return;

              _seedMeetings(state.meetings);
            },
            builder: (context, state) => switch (state) {
              PersonMeetingsLoading() => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
              PersonMeetingsError(:final error) => AttendanceAnalysisErrorView(
                error: error,
                onRetry: () {
                  AnalyticsService.I.track(const AnalysisRetryTap());
                  unawaited(context.read<PersonMeetingsCubit>().load());
                },
              ),
              PersonMeetingsLoaded(:final meetings) =>
                AttendanceAnalysisContent(
                  personId: personId,
                  meetings: meetings,
                  preset: _preset,
                  options: _options,
                  sections: widget.sections,
                  refreshTick: _refreshTick,
                  bodyBuilder: widget.bodyBuilder,
                  onPresetChanged: _applyPreset,
                  onToggleSection: _toggleSection,
                  onMeetingsChanged: _applyMeetings,
                ),
            },
          ),
        ),
      },
    );
  }

  void _applyPreset(DateTimeRangePreset preset) {
    setState(() {
      _preset = preset;
      _options = _options.copyWith(dateRange: preset.range);
    });
  }

  void _refresh() {
    AnalyticsService.I.track(const AnalysisRefreshTap());
    setState(() => _refreshTick++);
  }

  void _toggleSection(PersonAnalysisSection section, bool enabled) {
    AnalyticsService.I.track(
      AnalysisSectionToggle(section, isEnabled: enabled),
    );
    setState(() => _options = section.apply(_options, enabled));
  }

  void _applyMeetings(List<Meeting> meetings) {
    setState(() => _options = _options.copyWith(meetings: meetings));
  }

  void _seedMeetings(List<Meeting> meetings) {
    if (_seededMeetings) return;
    setState(() {
      _seededMeetings = true;
      _options = _options.copyWith(meetings: meetings);
    });
  }
}
