import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ServantThemeColors {
  static const Color primary = Color(0xFF2563EB);
  static const Color primarySoftLight = Color(0xFFDBEAFE);
  static const Color primarySoftDark = Color(0xFF0B1A3D);
  static const Color primaryInkLight = Color(0xFF1E40AF);
  static const Color primaryInkDark = Color(0xFF93C5FD);
  static const Color success = Color(0xFF17C964);
  static const Color warning = Color(0xFFF5A524);
  static const Color danger = Color(0xFFF31260);
  static const Color neutral = Color(0xFF9CA3AF);

  static Color statusDotColor(CohortMemberSummary member) {
    if (!member.linked) return neutral;

    return thirstColor(member.treeThirstState);
  }

  static Color thirstColor(TreeThirstState state) => switch (state) {
    TreeThirstState.watered => success,
    TreeThirstState.thirsty => warning,
    TreeThirstState.wilting ||
    TreeThirstState.lastDay ||
    TreeThirstState.dead => danger,
    TreeThirstState.none => neutral,
  };
}
