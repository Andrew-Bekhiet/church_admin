import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantAdminFeaturesContent extends StatelessWidget {
  static const List<(String, String)> _scopes = [
    ('all', 'الكل'),
    ('church', 'الكنيسة'),
    ('stage', 'المراحل'),
    ('service', 'الفصول'),
  ];
  static const int _maxStudyYear = 18;

  final ServantAdminFeaturesState state;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onScopeSelected;
  final void Function(AdminFeatureRow row, String featureKey, bool enabled)
  onToggleFeature;
  final ValueChanged<int> onUpdateMinStudyYear;

  const ServantAdminFeaturesContent({
    required this.state,
    required this.onRefresh,
    required this.onScopeSelected,
    required this.onToggleFeature,
    required this.onUpdateMinStudyYear,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final notebookColors = ServantNotebookColors.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;
    final features = state.table?.features ?? const <AdminFeatureKey>[];
    final rows = state.filteredRows;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 12,
          end: 16,
          bottom: 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Card.filled(
              color: colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(14),
                child: Row(
                  spacing: 12,
                  children: [
                    Icon(
                      Symbols.info,
                      color: colorScheme.onPrimaryContainer,
                    ),
                    Expanded(
                      child: Text(
                        'إيقاف أي ميزة بيخفيها فقط بدون حذف أي بيانات محفوظة.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: switchDuration,
              switchInCurve: Easing.standard,
              switchOutCurve: Easing.standard,
              child: switch (state.toastMessage) {
                final toast? => Semantics(
                  key: ServantAdminFeaturesScreenKeys.toastBanner,
                  liveRegion: true,
                  child: Card.filled(
                    color: notebookColors.successContainer,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(12),
                      child: Text(
                        toast,
                        style: textTheme.bodyMedium?.copyWith(
                          color: notebookColors.onSuccessContainer,
                        ),
                      ),
                    ),
                  ),
                ),
                null => const SizedBox.shrink(key: ValueKey('no_toast')),
              },
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (scope, label) in _scopes)
                  ChoiceChip(
                    key: ServantAdminFeaturesScreenKeys.scopeChipFor(scope),
                    label: Text(label),
                    selected: state.selectedScope == scope,
                    onSelected: (_) => onScopeSelected(scope),
                  ),
              ],
            ),
            Card.outlined(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Text(
                      'الحد الأدنى لسنة الاستقلالية',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    DropdownButtonFormField<int>(
                      key: ServantAdminFeaturesScreenKeys.studyYearDropdown,
                      initialValue: state.minIndependentStudyYear,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        for (int year = 1; year <= _maxStudyYear; year++)
                          DropdownMenuItem<int>(
                            value: year,
                            child: Text(
                              NotebookItemCatalog.studyYearLabel(year),
                            ),
                          ),
                      ],
                      onChanged: state.isSaving
                          ? null
                          : (year) {
                              if (year != null) onUpdateMinStudyYear(year);
                            },
                    ),
                  ],
                ),
              ),
            ),
            for (final row in rows)
              Card.outlined(
                key: ServantAdminFeaturesScreenKeys.rowCardFor(
                  row.scope,
                  row.ref,
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 16,
                        top: 12,
                        end: 16,
                        bottom: 10,
                      ),
                      child: Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            child: Text(
                              row.name,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          DecoratedBox(
                            decoration: ShapeDecoration(
                              color: colorScheme.secondaryContainer,
                              shape: const StadiumBorder(),
                            ),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              child: Text(
                                _scopeLabel(row.scope),
                                style: textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    for (final (i, feature) in features.indexed) ...[
                      if (i > 0) const Divider(height: 1),
                      SwitchListTile(
                        key: ServantAdminFeaturesScreenKeys.featureToggleFor(
                          row.scope,
                          row.ref,
                          feature.key,
                        ),
                        title: Text(feature.name),
                        subtitle: Text(
                          _sourceLabel(row.features[feature.key]?.source),
                        ),
                        value: row.features[feature.key]?.enabled ?? false,
                        onChanged: state.isSaving
                            ? null
                            : (enabled) =>
                                  onToggleFeature(row, feature.key, enabled),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _scopeLabel(String scope) => switch (scope) {
    'church' => 'الكنيسة',
    'stage' => 'مرحلة',
    _ => 'فصل',
  };

  String _sourceLabel(String? source) => switch (source) {
    'church' => 'مفعّل من الكنيسة',
    'stage' => 'من المرحلة',
    'service' => 'من الفصل',
    _ => 'افتراضي',
  };
}
