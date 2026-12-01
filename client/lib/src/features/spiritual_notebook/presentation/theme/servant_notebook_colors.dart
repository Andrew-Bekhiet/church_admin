import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ServantNotebookColors extends ThemeExtension<ServantNotebookColors> {
  static const ServantNotebookColors light = ServantNotebookColors(
    success: Color(0xFF15803D),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFDCFCE7),
    onSuccessContainer: Color(0xFF14532D),
    warning: Color(0xFFB45309),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFEF3C7),
    onWarningContainer: Color(0xFF78350F),
    danger: Color(0xFFBE123C),
    onDanger: Color(0xFFFFFFFF),
    dangerContainer: Color(0xFFFFE4E6),
    onDangerContainer: Color(0xFF881337),
    neutral: Color(0xFF6B7280),
    onNeutral: Color(0xFFFFFFFF),
    neutralContainer: Color(0xFFF3F4F6),
    onNeutralContainer: Color(0xFF374151),
  );

  static const ServantNotebookColors dark = ServantNotebookColors(
    success: Color(0xFF4ADE80),
    onSuccess: Color(0xFF052E16),
    successContainer: Color(0xFF14532D),
    onSuccessContainer: Color(0xFFDCFCE7),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFF451A03),
    warningContainer: Color(0xFF78350F),
    onWarningContainer: Color(0xFFFEF3C7),
    danger: Color(0xFFFB7185),
    onDanger: Color(0xFF4C0519),
    dangerContainer: Color(0xFF881337),
    onDangerContainer: Color(0xFFFFE4E6),
    neutral: Color(0xFF9CA3AF),
    onNeutral: Color(0xFF111827),
    neutralContainer: Color(0xFF374151),
    onNeutralContainer: Color(0xFFE5E7EB),
  );

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color danger;
  final Color onDanger;
  final Color dangerContainer;
  final Color onDangerContainer;
  final Color neutral;
  final Color onNeutral;
  final Color neutralContainer;
  final Color onNeutralContainer;

  const ServantNotebookColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.danger,
    required this.onDanger,
    required this.dangerContainer,
    required this.onDangerContainer,
    required this.neutral,
    required this.onNeutral,
    required this.neutralContainer,
    required this.onNeutralContainer,
  });

  factory ServantNotebookColors.of(BuildContext context) {
    final extension = Theme.of(context).extension<ServantNotebookColors>();
    if (extension != null) return extension;

    return ServantNotebookColors.forBrightness(
      ColorScheme.of(context).brightness,
    );
  }

  factory ServantNotebookColors.forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  Color statusDotColor(CohortMemberSummary member) {
    if (!member.linked) return neutral;

    return thirstColor(member.treeThirstState);
  }

  Color thirstColor(TreeThirstState state) => switch (state) {
    TreeThirstState.watered => success,
    TreeThirstState.thirsty => warning,
    TreeThirstState.wilting ||
    TreeThirstState.lastDay ||
    TreeThirstState.dead => danger,
    TreeThirstState.none => neutral,
  };

  Color onThirstColor(TreeThirstState state) => switch (state) {
    TreeThirstState.watered => onSuccess,
    TreeThirstState.thirsty => onWarning,
    TreeThirstState.wilting ||
    TreeThirstState.lastDay ||
    TreeThirstState.dead => onDanger,
    TreeThirstState.none => onNeutral,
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
  ServantNotebookColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? danger,
    Color? onDanger,
    Color? dangerContainer,
    Color? onDangerContainer,
    Color? neutral,
    Color? onNeutral,
    Color? neutralContainer,
    Color? onNeutralContainer,
  }) => ServantNotebookColors(
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    successContainer: successContainer ?? this.successContainer,
    onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
    warningContainer: warningContainer ?? this.warningContainer,
    onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    dangerContainer: dangerContainer ?? this.dangerContainer,
    onDangerContainer: onDangerContainer ?? this.onDangerContainer,
    neutral: neutral ?? this.neutral,
    onNeutral: onNeutral ?? this.onNeutral,
    neutralContainer: neutralContainer ?? this.neutralContainer,
    onNeutralContainer: onNeutralContainer ?? this.onNeutralContainer,
  );

  @override
  ServantNotebookColors lerp(ServantNotebookColors? other, double t) {
    if (other == null) return this;

    return ServantNotebookColors(
      success: Color.lerp(success, other.success, t) ?? success,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t) ?? onSuccess,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t) ??
          successContainer,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t) ??
          onSuccessContainer,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      onWarning: Color.lerp(onWarning, other.onWarning, t) ?? onWarning,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t) ??
          warningContainer,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t) ??
          onWarningContainer,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      onDanger: Color.lerp(onDanger, other.onDanger, t) ?? onDanger,
      dangerContainer:
          Color.lerp(dangerContainer, other.dangerContainer, t) ??
          dangerContainer,
      onDangerContainer:
          Color.lerp(onDangerContainer, other.onDangerContainer, t) ??
          onDangerContainer,
      neutral: Color.lerp(neutral, other.neutral, t) ?? neutral,
      onNeutral: Color.lerp(onNeutral, other.onNeutral, t) ?? onNeutral,
      neutralContainer:
          Color.lerp(neutralContainer, other.neutralContainer, t) ??
          neutralContainer,
      onNeutralContainer:
          Color.lerp(onNeutralContainer, other.onNeutralContainer, t) ??
          onNeutralContainer,
    );
  }
}
