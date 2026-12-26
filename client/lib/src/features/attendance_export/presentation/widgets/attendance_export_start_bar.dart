import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';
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
    final theme = Theme.of(context);
    final ThemeData(:colorScheme, :textTheme) = theme;
    final emphasisColor = forecast.canExport
        ? colorScheme.onSurface
        : colorScheme.error;
    final (title, hint) = _titleAndHint();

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
                label: const Text('بدء التصدير'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (String, String?) _titleAndHint() {
    return switch (forecast) {
      AttendanceExportCounting() => (
        'جاري حساب ما سيضمه الملف...',
        null,
      ),
      AttendanceExportCounted(
        :final heldDaysCount,
        :final rosterPersonsCount,
        :final rosterServantsCount,
        :final hasUncountedServants,
        :final hasOnlyFormerPersons,
      ) =>
        (
          [
            _heldDaysInWords(heldDaysCount),
            if (hasOnlyFormerPersons)
              'مخدومين ليسوا في الكشف الآن'
            else if (rosterPersonsCount != null)
              _peopleInWords(
                rosterPersonsCount,
                none: 'بدون مخدومين',
                one: 'مخدوم واحد',
                two: 'مخدومَين',
                few: 'مخدومين',
                many: 'مخدومًا',
                other: 'مخدوم',
              ),
            if (rosterServantsCount != null)
              _peopleInWords(
                rosterServantsCount,
                none: 'بدون خدام',
                one: 'خادم واحد',
                two: 'خادمَين',
                few: 'خدام',
                many: 'خادمًا',
                other: 'خادم',
              ),
            if (hasUncountedServants) 'والخدام',
          ].join('، '),
          null,
        ),
      AttendanceExportCountFailed() => (
        'تعذر حساب ما سيضمه الملف',
        'يمكنك التصدير على أي حال',
      ),
      AttendanceExportPeriodTooLong() => (
        'الفترة أطول من سنة',
        'اختر فترة لا تزيد عن سنة للمتابعة',
      ),
      AttendanceExportWithoutDays() => (
        'لا يوجد حضور مسجل في هذه الفترة',
        'اختر فترة أخرى للمتابعة',
      ),
      AttendanceExportWithoutPeople(:final isFiltered) => (
        'لا يوجد أحد بهذه الاختيارات',
        isFiltered ? 'غيّر السنة الدراسية أو النوع للمتابعة' : null,
      ),
    };
  }

  String _heldDaysInWords(int count) => Intl.plural(
    count,
    one: 'يوم اجتماع واحد',
    two: 'يومين اجتماع',
    few: '${count.inArabicDigits} أيام اجتماع',
    other: '${count.inArabicDigits} يوم اجتماع',
    locale: 'ar',
  );

  String _peopleInWords(
    int count, {
    required String none,
    required String one,
    required String two,
    required String few,
    required String many,
    required String other,
  }) => Intl.plural(
    count,
    zero: none,
    one: one,
    two: two,
    few: '${count.inArabicDigits} $few',
    many: '${count.inArabicDigits} $many',
    other: '${count.inArabicDigits} $other',
    locale: 'ar',
  );
}

abstract final class AttendanceExportStartBarKeys extends WidgetKeys {
  static const Key title = ValueKey((AttendanceExportStartBarKeys, #title));
  static const Key hint = ValueKey((AttendanceExportStartBarKeys, #hint));
  static const Key start = ValueKey((AttendanceExportStartBarKeys, #start));
}
