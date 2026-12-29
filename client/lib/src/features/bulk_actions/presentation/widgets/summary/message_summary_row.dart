import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:material_ui/material_ui.dart';

class MessageSummaryRow extends StatelessWidget {
  final Person person;
  final Widget? subtitle;
  final Widget? trailing;

  const MessageSummaryRow({
    required this.person,
    this.subtitle,
    this.trailing,
    super.key,
  });

  @override
  Widget build(BuildContext context) => ListTile(
    leading: ImageObjectWidget(person, size: 40),
    title: Text(person.name, key: MessageSummaryRowKeys.nameFor(person)),
    subtitle: subtitle,
    trailing: trailing,
  );
}

abstract final class MessageSummaryRowKeys extends WidgetKeys {
  static Key nameFor(Person person) =>
      ValueKey((MessageSummaryRowKeys, #nameFor, person.id));
}
