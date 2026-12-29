import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits_in_text.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notification_pref_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_setting_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The kinds of notification the servant gets, each with a switch.
class ServantPrefsCard extends StatelessWidget {
  final List<NotificationPref> prefs;
  final void Function(NotificationPref pref, bool enabled) onSetPrefEnabled;

  /// The kinds being switched.
  final Set<String> savingKinds;

  const ServantPrefsCard({
    required this.prefs,
    required this.onSetPrefEnabled,
    this.savingKinds = const {},
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          texts.notebookAccount.notifications.title,
          style: TextTheme.of(
            context,
          ).titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        // The theme paints cards in primary's tan, where a switch that is
        // on loses its track: «حسابي» draws all its cards light.
        Card.outlined(
          key: ServantPrefsCardKeys.self,
          color: ColorScheme.of(context).surfaceContainerLowest,
          child: Column(
            children: [
              for (final (i, pref) in prefs.indexed) ...[
                if (i > 0) const Divider(height: 1),
                ServantSettingTile(
                  tileKey: ServantPrefsCardKeys.prefFor(pref.kind),
                  progressKey: ServantPrefsCardKeys.progressFor(pref.kind),
                  isSaving: savingKinds.contains(pref.kind),
                  title: Text(
                    pref.labelIn(texts),
                    key: ServantPrefsCardKeys.titleFor(pref.kind),
                  ),
                  subtitle: switch (pref.time) {
                    final time? => Text(
                      texts.notebookAccount.notifications.time(
                        time: time.asArabicTime,
                      ),
                    ),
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

  static Key progressFor(String kind) =>
      ValueKey((ServantPrefsCardKeys, #progressFor, kind));

  static Key prefFor(String kind) =>
      ValueKey((ServantPrefsCardKeys, #prefFor, kind));

  static Key titleFor(String kind) =>
      ValueKey((ServantPrefsCardKeys, #titleFor, kind));
}
