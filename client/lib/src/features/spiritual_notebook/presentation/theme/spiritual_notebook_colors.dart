import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_grade.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/medal_art_colors.dart';
import 'package:material_ui/material_ui.dart';

class SpiritualNotebookColors extends ThemeExtension<SpiritualNotebookColors> {
  static const Color _successSeed = Color(0xFF15803D);
  static const Color _warningSeed = Color(0xFFB45309);

  // The blue of the tree's water (`Notebook.dc.html`).
  static const Color _waterSeed = Color(0xFF2F72B3);

  // The grades' disc and ribbon on the light card, as the owner approved
  // them.
  static const MedalArtColors _bronzeLight = MedalArtColors(
    disc: Color(0xFFC98A5A),
    ribbon: Color(0xFF9C5F2E),
  );
  static const MedalArtColors _silverLight = MedalArtColors(
    disc: Color(0xFFB8BEC6),
    ribbon: Color(0xFF8E959E),
  );
  static const MedalArtColors _goldLight = MedalArtColors(
    disc: Color(0xFFE8B04A),
    ribbon: Color(0xFFC9862E),
  );
  static const MedalArtColors _diamondLight = MedalArtColors(
    disc: Color(0xFF8FD3E8),
    ribbon: Color(0xFF5FA9C2),
  );

  // The same hues on the dark card, lighter, so the ribbon too keeps 3:1.
  static const MedalArtColors _bronzeDark = MedalArtColors(
    disc: Color(0xFFD9A27A),
    ribbon: Color(0xFFB9804F),
  );
  static const MedalArtColors _silverDark = MedalArtColors(
    disc: Color(0xFFC9CED6),
    ribbon: Color(0xFFA0A7B0),
  );
  static const MedalArtColors _goldDark = MedalArtColors(
    disc: Color(0xFFF0C062),
    ribbon: Color(0xFFD69B42),
  );
  static const MedalArtColors _diamondDark = MedalArtColors(
    disc: Color(0xFFA6DFF0),
    ribbon: Color(0xFF6FBAD2),
  );

  final ColorScheme _base;
  final ColorScheme _successRoles;
  final ColorScheme _warningRoles;
  final ColorScheme _waterRoles;

  Color get success => _successRoles.primary;
  Color get onSuccess => _successRoles.onPrimary;
  Color get successContainer => _successRoles.primaryContainer;
  Color get onSuccessContainer => _successRoles.onPrimaryContainer;

  Color get warning => _warningRoles.primary;
  Color get onWarning => _warningRoles.onPrimary;
  Color get warningContainer => _warningRoles.primaryContainer;
  Color get onWarningContainer => _warningRoles.onPrimaryContainer;

  Color get accent => _warningRoles.primary;
  Color get onAccent => _warningRoles.onPrimary;

  Color get water => _waterRoles.primary;
  Color get onWater => _waterRoles.onPrimary;
  Color get waterContainer => _waterRoles.primaryContainer;
  Color get onWaterContainer => _waterRoles.onPrimaryContainer;

  Color get danger => _base.error;
  Color get onDanger => _base.onError;
  Color get dangerContainer => _base.errorContainer;
  Color get onDangerContainer => _base.onErrorContainer;

  Color get neutral => _base.outline;
  Color get onNeutral => _base.surface;
  Color get neutralContainer => _base.surfaceContainerHighest;
  Color get onNeutralContainer => _base.onSurfaceVariant;

  /// Of a [FilledButton] that ends an edit of a rule.
  ButtonStyle get submitButtonStyle => FilledButton.styleFrom(
    backgroundColor: accent,
    foregroundColor: onAccent,
    disabledBackgroundColor: neutralContainer,
    disabledForegroundColor: onNeutralContainer,
  );

  /// A locked medal's muted art, under its lock.
  MedalArtColors get lockedMedal => MedalArtColors(
    disc: _base.surfaceContainerHighest,
    ribbon: _base.outlineVariant,
  );

  /// The empty outline when no medal is earned yet.
  MedalArtColors get noMedal => MedalArtColors(disc: neutral, ribbon: neutral);

  SpiritualNotebookColors.from(this._base)
    : _successRoles = ColorScheme.fromSeed(
        seedColor: _successSeed,
        brightness: _base.brightness,
      ),
      _warningRoles = ColorScheme.fromSeed(
        seedColor: _warningSeed,
        brightness: _base.brightness,
      ),
      _waterRoles = ColorScheme.fromSeed(
        seedColor: _waterSeed,
        brightness: _base.brightness,
      );

  const SpiritualNotebookColors._({
    required this._base,
    required this._successRoles,
    required this._warningRoles,
    required this._waterRoles,
  });

  factory SpiritualNotebookColors.forBrightness(Brightness brightness) =>
      SpiritualNotebookColors.from(
        ThemeData(brightness: brightness).colorScheme,
      );

  factory SpiritualNotebookColors.of(BuildContext context) =>
      Theme.of(context).extension<SpiritualNotebookColors>() ??
      SpiritualNotebookColors.from(ColorScheme.of(context));

  Color statusDotColor(CohortMemberSummary member) =>
      member.linked ? thirstColor(member.treeThirstState) : neutral;

  Color thirstColor(TreeThirstState state) => switch (state) {
    TreeThirstState.watered => success,
    TreeThirstState.thirsty => warning,
    TreeThirstState.wilting ||
    TreeThirstState.lastDay ||
    TreeThirstState.dead => danger,
    TreeThirstState.none => neutral,
  };

  Color thirstContainerColor(TreeThirstState state) => switch (state) {
    TreeThirstState.watered => successContainer,
    TreeThirstState.thirsty => warningContainer,
    TreeThirstState.wilting ||
    TreeThirstState.lastDay ||
    TreeThirstState.dead => dangerContainer,
    TreeThirstState.none => neutralContainer,
  };

  Color onThirstContainerColor(TreeThirstState state) => switch (state) {
    TreeThirstState.watered => onSuccessContainer,
    TreeThirstState.thirsty => onWarningContainer,
    TreeThirstState.wilting ||
    TreeThirstState.lastDay ||
    TreeThirstState.dead => onDangerContainer,
    TreeThirstState.none => onNeutralContainer,
  };

  /// An earned medal's art in [grade]'s colours; a grade this app does not
  /// know draws neutral.
  MedalArtColors medalColorsOf(MedalGrade? grade) {
    final dark = _base.brightness == Brightness.dark;

    return switch (grade) {
      MedalGrade.bronze => dark ? _bronzeDark : _bronzeLight,
      MedalGrade.silver => dark ? _silverDark : _silverLight,
      MedalGrade.gold => dark ? _goldDark : _goldLight,
      MedalGrade.diamond => dark ? _diamondDark : _diamondLight,
      null => MedalArtColors(disc: neutral, ribbon: onNeutralContainer),
    };
  }

  @override
  SpiritualNotebookColors copyWith({ColorScheme? base}) =>
      base == null ? this : SpiritualNotebookColors.from(base);

  @override
  SpiritualNotebookColors lerp(SpiritualNotebookColors? other, double t) {
    if (other == null) return this;

    return SpiritualNotebookColors._(
      base: ColorScheme.lerp(_base, other._base, t),
      successRoles: ColorScheme.lerp(_successRoles, other._successRoles, t),
      warningRoles: ColorScheme.lerp(_warningRoles, other._warningRoles, t),
      waterRoles: ColorScheme.lerp(_waterRoles, other._waterRoles, t),
    );
  }
}
