import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class SavedMessage extends StatelessWidget {
  final String message;

  const SavedMessage(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(message)),
        Icon(Symbols.done, color: Theme.of(context).primaryIconTheme.color),
      ],
    );
  }
}
