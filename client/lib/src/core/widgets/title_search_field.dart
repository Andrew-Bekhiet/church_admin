import 'dart:async';

import 'package:church_admin/src/core/widgets/search_field.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class TitleSearchField extends StatelessWidget {
  final StreamController<String?> searchStream;
  final Widget title;

  const TitleSearchField({
    required this.searchStream,
    required this.title,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: searchStream.stream,
      builder: (_, searchData) {
        if (searchData.hasData) {
          return SearchField(
            searchSink: searchStream.sink,
            canHide: true,
          );
        }

        return Row(
          children: [
            Expanded(child: title),
            IconButton(
              onPressed: () => searchStream.add(''),
              icon: const Icon(Symbols.search),
            ),
          ],
        );
      },
    );
  }
}
