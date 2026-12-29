import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_forecast.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

/// What the file would hold, above the button that makes it.
class AttendanceExportStartBar extends StatelessWidget {
  final AttendanceExportForecast forecast;
  final VoidCallback onStart;

  const AttendanceExportStartBar({
    required this.forecast,
    required this.onStart,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final theme = Theme.of(context);
    final ThemeData(:colorScheme, :textTheme) = theme;
    final emphasisColor = forecast.canExport
        ? colorScheme.onSurface
        : colorScheme.error;
    final (title, hint) = _titleAndHintIn(texts);

    return Material(
      color: colorScheme.surfaceContainerLow,
      elevation: 3,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                spacing: 12,
                children: [
                  if (forecast is AttendanceExportCounting)
                    const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  else
                    Icon(
                      switch (forecast) {
                        _ when !forecast.canExport => Symbols.event_busy,
                        AttendanceExportCountFailed() => Symbols.info,
                        _ => Symbols.table,
                      },
                      color: emphasisColor,
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          key: AttendanceExportStartBarKeys.title,
                          style: textTheme.titleMedium?.copyWith(
                            color: emphasisColor,
                          ),
                        ),
                        if (hint != null)
                          Text(
                            hint,
                            key: AttendanceExportStartBarKeys.hint,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              FilledButton.icon(
                key: AttendanceExportStartBarKeys.start,
                style: theme.largeFilledButtonStyle,
                onPressed: forecast.canExport ? onStart : null,
                icon: const Icon(Symbols.upload_file),
                label: Text(texts.attendanceExport.forecast.start),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (String, String?) _titleAndHintIn(Translations texts) {
    final forecastTexts = texts.attendanceExport.forecast;

    return switch (forecast) {
      AttendanceExportCounting() => (forecastTexts.counting, null),
      AttendanceExportCounted(
        :final heldDaysCount,
        :final rosterPersonsCount,
        :final rosterServantsCount,
        :final hasUncountedServants,
        :final hasOnlyFormerPersons,
      ) =>
        (
          [
            forecastTexts.heldDays(count: heldDaysCount),
            if (hasOnlyFormerPersons)
              forecastTexts.onlyFormerPersons
            else if (rosterPersonsCount != null)
              forecastTexts.persons(count: rosterPersonsCount),
            if (rosterServantsCount != null)
              forecastTexts.servants(count: rosterServantsCount),
            if (hasUncountedServants) forecastTexts.uncountedServants,
          ].join(forecastTexts.separator),
          null,
        ),
      AttendanceExportCountFailed() => (
        forecastTexts.countFailed,
        forecastTexts.countFailedHint,
      ),
      AttendanceExportPeriodTooLong() => (
        forecastTexts.periodTooLong,
        forecastTexts.periodTooLongHint,
      ),
      AttendanceExportWithoutDays() => (
        forecastTexts.withoutDays,
        forecastTexts.withoutDaysHint,
      ),
      AttendanceExportWithoutPeople(:final isFiltered) => (
        forecastTexts.withoutPeople,
        isFiltered ? forecastTexts.withoutPeopleFilteredHint : null,
      ),
    };
  }
}

abstract final class AttendanceExportStartBarKeys extends WidgetKeys {
  static const Key title = ValueKey((AttendanceExportStartBarKeys, #title));
  static const Key hint = ValueKey((AttendanceExportStartBarKeys, #hint));
  static const Key start = ValueKey((AttendanceExportStartBarKeys, #start));
}
