import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class SpiritualNotebookColors extends ThemeExtension<SpiritualNotebookColors> {
  static const Color _successSeed = Color(0xFF15803D);
  static const Color _warningSeed = Color(0xFFB45309);

  /// The blue of the tree's water (`Notebook.dc.html`).
  static const Color _waterSeed = Color(0xFF2F72B3);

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
