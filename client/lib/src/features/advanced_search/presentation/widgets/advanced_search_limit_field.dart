import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AdvancedSearchLimitField extends StatelessWidget {
  final void Function(int?) onChangeLimit;
  final VoidCallback onClearLimit;
  final Stream<int?> limitStream;
  const AdvancedSearchLimitField({
    required this.onChangeLimit,
    required this.onClearLimit,
    required this.limitStream,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).advancedSearch;

    return StreamBuilder<int?>(
      stream: limitStream,
      builder: (_, limitData) {
        if (limitData.hasData) {
          return TextFormField(
            initialValue: limitData.data?.toString(),
            decoration: InputDecoration(
              labelText: texts.limit.label,
              suffixIcon: IconButton(
                onPressed: onClearLimit,
                icon: const Icon(Symbols.clear),
              ),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) => onChangeLimit(int.tryParse(v)),
          );
        }

        return ElevatedButton.icon(
          onPressed: () => onChangeLimit(100),
          icon: const Icon(Symbols.maximize),
          label: Text(texts.limit.add),
        );
      },
    );
  }
}
