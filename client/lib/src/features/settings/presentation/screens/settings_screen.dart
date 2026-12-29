import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/settings/domain/theme_choice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  late final userPreferencesService = ref.read(userPreferencesServiceProvider);

  late ThemeChoice themeChoice = userPreferencesService.themeChoice;
  late bool greatFeastTheme = userPreferencesService.greatFeastTheme;

  bool _needsSaving = false;

  void _chooseTheme(ThemeChoice value) => setState(() {
    themeChoice = value;
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).settings;

    return SessionReplayUnmask(
      child: Scaffold(
        appBar: AppBar(title: Text(texts.screen.title)),
        body: Form(
          key: _formKey,
          onChanged: () => setState(() => _needsSaving = true),
          canPop: !_needsSaving,
          onPopInvokedWithResult: _onPopWithResult,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ExpansionTile(
                    key: SettingsScreenKeys.appearanceTile,
                    title: Text(texts.appearance.title),
                    subtitle: Text(texts.appearance.subtitle),
                    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceAround,
                        children: <Widget>[
                          ChoiceChip(
                            key: SettingsScreenKeys.themeChipFor(
                              ThemeChoice.dark,
                            ),
                            label: Text(texts.appearance.themeChoice.dark),
                            selected: themeChoice == ThemeChoice.dark,
                            onSelected: (_) => _chooseTheme(ThemeChoice.dark),
                          ),
                          ChoiceChip(
                            key: SettingsScreenKeys.themeChipFor(
                              ThemeChoice.light,
                            ),
                            label: Text(texts.appearance.themeChoice.light),
                            selected: themeChoice == ThemeChoice.light,
                            onSelected: (_) => _chooseTheme(ThemeChoice.light),
                          ),
                          ChoiceChip(
                            key: SettingsScreenKeys.themeChipFor(
                              ThemeChoice.system,
                            ),
                            label: Text(texts.appearance.themeChoice.system),
                            selected: themeChoice == ThemeChoice.system,
                            onSelected: (_) => _chooseTheme(ThemeChoice.system),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        value: greatFeastTheme,
                        onChanged: (v) => setState(() {
                          greatFeastTheme = v;
                        }),
                        title: Text(
                          texts.appearance.greatFeastTheme,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _applyThemeChange,
                        icon: const Icon(Symbols.done),
                        label: Text(texts.appearance.apply),
                      ),
                    ],
                  ),
                  ExpansionTile(
                    key: SettingsScreenKeys.notificationsTile,
                    title: Text(texts.notifications.title),
                    subtitle: Text(texts.notifications.subtitle),
                    // TODO: Implement notifications settings
                  ),
                ],
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: texts.screen.save,
          onPressed: _save,
          child: const Icon(Symbols.save),
        ),
      ),
    );
  }

  Future<void> _applyThemeChange() async {
    final themingService = ref.read(themingServiceProvider);

    _maybeTrackThemeApply();

    await userPreferencesService.setThemeChoice(themeChoice);
    await userPreferencesService.setGreatFeastTheme(greatFeastTheme);

    themingService.switchTheme(themeChoice);
  }

  void _maybeTrackThemeApply() {
    final isThemeChanged =
        themeChoice != userPreferencesService.themeChoice ||
        greatFeastTheme != userPreferencesService.greatFeastTheme;
    if (!isThemeChanged) return;

    AnalyticsService.I.track(
      ThemeApply(
        themeChoice: themeChoice,
        isGreatFeastTheme: greatFeastTheme,
      ),
    );
  }

  Future<void> _save() async {
    final texts = Translations.of(context).settings;
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    form.save();

    final scaffoldMessenger = ScaffoldMessenger.of(context);

    await _applyThemeChange();

    _needsSaving = false;

    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(
          texts.screen.saved,
          key: SettingsScreenKeys.savedMessage,
        ),
      ),
    );
  }

  Future<void> _onPopWithResult(bool didPop, Object? result) async {
    final texts = Translations.of(context).settings;

    if (didPop) return;

    final navigator = Navigator.of(context);

    if (_needsSaving) {
      final confirmExit = await showDialog<bool>(
        context: context,
        builder: (_) => ConfirmationDialog(
          title: texts.unsavedChanges.title,
          explanation: texts.unsavedChanges.explanation,
          confirmLabel: texts.unsavedChanges.confirm,
          cancelLabel: texts.unsavedChanges.cancel,
          isDestructive: true,
        ),
      );

      final isDiscarded = confirmExit ?? false;
      AnalyticsService.I.track(
        UnsavedChangesPromptAnswer(isDiscarded: isDiscarded),
      );

      if (!isDiscarded) return;
    }

    navigator.pop(result);
  }
}

abstract final class SettingsScreenKeys extends WidgetKeys {
  static const Key appearanceTile = ValueKey((
    SettingsScreenKeys,
    #appearanceTile,
  ));
  static const Key notificationsTile = ValueKey((
    SettingsScreenKeys,
    #notificationsTile,
  ));
  static const Key savedMessage = ValueKey((
    SettingsScreenKeys,
    #savedMessage,
  ));

  static Key themeChipFor(ThemeChoice themeChoice) =>
      ValueKey((SettingsScreenKeys, #themeChipFor, themeChoice.name));
}
