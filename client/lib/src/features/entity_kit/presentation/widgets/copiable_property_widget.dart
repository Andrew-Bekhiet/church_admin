import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class CopiablePropertyWidget extends StatelessWidget {
  final String propName;
  final String? value;
  final bool showErrorIfEmpty;
  final List<Widget>? additionalOptions;
  final VoidCallback? onCopied;
  const CopiablePropertyWidget(
    this.propName,
    this.value, {
    this.showErrorIfEmpty = true,
    this.additionalOptions,
    this.onCopied,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).entityKit;
    final value = this.value;
    final additionalOptions = this.additionalOptions;
    final Widget? copyOrError;
    if (value != null && value.isNotEmpty) {
      copyOrError = IconButton(
        icon: const Icon(Symbols.content_copy),
        tooltip: texts.copiableProperty.copyTooltip,
        onPressed: () {
          onCopied?.call();
          unawaited(Clipboard.setData(ClipboardData(text: value)));
        },
      );
    } else if (showErrorIfEmpty) {
      copyOrError = Tooltip(
        message: texts.copiableProperty.incompleteData,
        child: const Icon(Symbols.warning),
      );
    } else {
      copyOrError = null;
    }

    final Widget? trailing = additionalOptions != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...additionalOptions,
              ?copyOrError,
            ],
          )
        : copyOrError;

    return ListTile(
      title: Text(propName),
      subtitle: value != null ? Text(value) : null,
      trailing: trailing,
    );
  }
}
