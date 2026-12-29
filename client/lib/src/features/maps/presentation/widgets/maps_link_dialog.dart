import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/maps/domain/models/location_link_input_kind.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class MapsLinkDialog extends ConsumerStatefulWidget {
  final ValueChanged<LocationLinkInputKind>? onClipboardLinkShow;

  const MapsLinkDialog({this.onClipboardLinkShow, super.key});

  @override
  ConsumerState<MapsLinkDialog> createState() => _MapsLinkDialogState();
}

class MapsLinkDialogResult {
  final String link;
  final bool isPrefilledFromClipboard;

  const MapsLinkDialogResult({
    required this.link,
    required this.isPrefilledFromClipboard,
  });
}

class _MapsLinkDialogState extends ConsumerState<MapsLinkDialog> {
  final _controller = TextEditingController();
  bool _pastedFromClipboard = false;

  @override
  void initState() {
    super.initState();
    unawaited(_maybePasteLinkFromClipboard());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).maps;

    return AlertDialog(
      title: Text(texts.linkDialog.title),
      content: TextField(
        key: MapsLinkDialogKeys.linkField,
        autofocus: true,
        autofillHints: const [AutofillHints.url],
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.done,
        controller: _controller,
        onChanged: (_) {
          if (!_pastedFromClipboard) return;

          setState(() => _pastedFromClipboard = false);
        },
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          hintText: texts.linkDialog.hint,
          helperText: _pastedFromClipboard
              ? texts.linkDialog.pastedFromClipboard
              : null,
          helperMaxLines: 2,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.linkDialog.cancel),
        ),
        FilledButton(
          key: MapsLinkDialogKeys.submit,
          onPressed: _submit,
          child: Text(texts.linkDialog.submit),
        ),
      ],
    );
  }

  void _submit() => Navigator.of(context).pop(
    MapsLinkDialogResult(
      link: _controller.text,
      isPrefilledFromClipboard: _pastedFromClipboard,
    ),
  );

  Future<void> _maybePasteLinkFromClipboard() async {
    final locationParsingService = ref.read(locationParsingServiceProvider);

    if (!await Clipboard.hasStrings()) return;

    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim();

    if (!mounted || _controller.text.isNotEmpty || text == null) return;
    final uri = Uri.tryParse(text);
    if (uri == null || !locationParsingService.isSupportedLocationUri(uri)) {
      return;
    }

    widget.onClipboardLinkShow?.call(LocationLinkInputKind.of(text));
    setState(() {
      _pastedFromClipboard = true;
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection(baseOffset: 0, extentOffset: text.length),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

abstract final class MapsLinkDialogKeys extends WidgetKeys {
  static const linkField = ValueKey((MapsLinkDialogKeys, #linkField));
  static const submit = ValueKey((MapsLinkDialogKeys, #submit));
}
