import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class RecipientAvatar extends StatelessWidget {
  final Person person;
  final double radius;

  const RecipientAvatar({required this.person, this.radius = 20, super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return CircleAvatar(
      radius: radius,
      backgroundColor: colorScheme.primaryContainer,
      child: Text(
        key: RecipientAvatarKeys.initial,
        person.name.trim().characters.firstOrNull ?? '',
        style: TextTheme.of(
          context,
        ).titleLarge?.copyWith(color: colorScheme.onPrimaryContainer),
      ),
    );
  }
}

abstract final class RecipientAvatarKeys extends WidgetKeys {
  static const Key initial = ValueKey((RecipientAvatarKeys, #initial));
}
