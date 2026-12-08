import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// The kinds of notification the servant gets, each with a switch.
class ServantPrefsCard extends StatelessWidget {
  final List<NotificationPref> prefs;
  final void Function(NotificationPref pref, bool enabled) onSetPrefEnabled;

  const ServantPrefsCard({
    required this.prefs,
    required this.onSetPrefEnabled,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          'إعدادات التنبيهات',
          style: TextTheme.of(
            context,
          ).titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        // The theme paints cards in primary's tan, where a switch that is
        // on loses its track: the light card shows the theme's switch.
        Card.outlined(
          key: ServantPrefsCardKeys.self,
          color: ColorScheme.of(context).surfaceContainerLowest,
          child: Column(
            children: [
              for (final (i, pref) in prefs.indexed) ...[
                if (i > 0) const Divider(height: 1),
                SwitchListTile(
                  key: ServantPrefsCardKeys.prefFor(pref.kind),
                  title: Text(
                    pref.label,
                    key: ServantPrefsCardKeys.titleFor(pref.kind),
                  ),
                  subtitle: switch (pref.time) {
                    final time? => Text('الساعة ${time.withArabicDigits}'),
                    null => null,
                  },
                  value: pref.enabled,
                  onChanged: (enabled) => onSetPrefEnabled(pref, enabled),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

abstract final class ServantPrefsCardKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantPrefsCardKeys, #self));

  static Key prefFor(String kind) =>
      ValueKey((ServantPrefsCardKeys, #prefFor, kind));

  static Key titleFor(String kind) =>
      ValueKey((ServantPrefsCardKeys, #titleFor, kind));
}
