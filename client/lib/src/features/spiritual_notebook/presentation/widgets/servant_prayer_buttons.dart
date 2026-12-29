import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_prayer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_prayer_label.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Items done or not, as buttons that toggle: the prayers left once the
/// water and the counters are shown.
class ServantPrayerButtons extends StatelessWidget {
  static const double _minButtonHeight = 48;
  static const double _checkIconSize = 18;

  final List<ServantPrayer> prayers;

  /// Called with the tapped prayer's id; null leaves every button disabled.
  final ValueChanged<String>? onToggle;
  final String? title;

  final ButtonStyle? markedStyle;
  final Color? unmarkedColor;

  const ServantPrayerButtons({
    required this.prayers,
    required this.onToggle,
    this.title = 'باقي الصلوات',
    this.markedStyle,
    this.unmarkedColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (prayers.isEmpty) return const SizedBox.shrink();

    final toggle = onToggle;

    final textTheme = TextTheme.of(context);
    final buttonStyle = ButtonStyle(
      minimumSize: WidgetStateProperty.all(
        const Size(_minButtonHeight, _minButtonHeight),
      ),
      shape: WidgetStateProperty.all(const StadiumBorder()),
      padding: WidgetStateProperty.all(
        const EdgeInsetsDirectional.symmetric(horizontal: 14, vertical: 10),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (title case final heading? when heading.isNotEmpty)
          Text(
            heading,
            key: ServantPrayerButtonsKeys.title,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final prayer in prayers)
              MergeSemantics(
                child: Semantics(
                  toggled: prayer.done,
                  child: prayer.done
                      ? FilledButton.icon(
                          key: ServantPrayerButtonsKeys.buttonFor(prayer.id),
                          style: buttonStyle.merge(markedStyle),
                          onPressed: toggle == null
                              ? null
                              : () => toggle(prayer.id),
                          icon: Icon(
                            Symbols.check,
                            key: ServantPrayerButtonsKeys.checkFor(prayer.id),
                            size: _checkIconSize,
                          ),
                          label: ServantPrayerLabel(prayer: prayer),
                        )
                      : OutlinedButton(
                          key: ServantPrayerButtonsKeys.buttonFor(prayer.id),
                          style: buttonStyle.copyWith(
                            foregroundColor: OutlinedButton.styleFrom(
                              foregroundColor: unmarkedColor,
                            ).foregroundColor,
                          ),
                          onPressed: toggle == null
                              ? null
                              : () => toggle(prayer.id),
                          child: ServantPrayerLabel(prayer: prayer),
                        ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

abstract final class ServantPrayerButtonsKeys extends WidgetKeys {
  static const Key title = ValueKey((ServantPrayerButtonsKeys, #title));
  static Key buttonFor(String id) =>
      ValueKey((ServantPrayerButtonsKeys, #buttonFor, id));
  static Key checkFor(String id) =>
      ValueKey((ServantPrayerButtonsKeys, #checkFor, id));
}
