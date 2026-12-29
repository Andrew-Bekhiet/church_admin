import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

class TappableFormField<T> extends StatefulWidget {
  final T initialValue;
  final String? labelText;
  final Widget? Function(BuildContext, FormFieldState<T>) builder;
  final AutovalidateMode? autovalidateMode;
  final FocusNode? focusNode;
  final Future<void>? Function(FormFieldState<T>)? onTap;
  final String? Function(T?)? validator;
  final void Function(T?)? onSaved;
  final InputDecoration Function(BuildContext, FormFieldState<T>)? decoration;

  const TappableFormField({
    required this.onTap,
    required this.initialValue,
    required this.builder,
    this.labelText,
    this.decoration,
    this.onSaved,
    this.validator,
    this.autovalidateMode,
    this.focusNode,
    super.key,
  }) : assert(labelText != null || decoration != null);

  @override
  State<TappableFormField<T>> createState() => _TappableFormFieldState<T>();
}

class _TappableFormFieldState<T> extends State<TappableFormField<T>> {
  late final FocusNode _effectiveFocusNode =
      widget.focusNode ??
      FocusNode(debugLabel: 'TappableFormField<$T>:${widget.labelText}');

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).entityKit;
    final onTap = widget.onTap;
    final decoration = widget.decoration;
    final enabled = onTap != null;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: FormField<T>(
        autovalidateMode: widget.autovalidateMode,
        initialValue: widget.initialValue,
        enabled: enabled,
        builder: (state) => InkWell(
          focusNode: _effectiveFocusNode,
          onTap: onTap != null
              ? () async {
                  _effectiveFocusNode.requestFocus();

                  final previousValue = state.value;

                  await onTap(state);

                  if (state.value != previousValue &&
                      (_effectiveFocusNode.context?.mounted ?? false)) {
                    _effectiveFocusNode.nextFocus();
                  }
                }
              : null,
          child: AnimatedBuilder(
            animation: _effectiveFocusNode,
            child: widget.builder(context, state),

            builder: (context, child) => InputDecorator(
              isFocused: _effectiveFocusNode.hasFocus,
              decoration: decoration != null
                  ? decoration(context, state)
                  : InputDecoration(
                      errorText: state.errorText,
                      labelText: widget.labelText,
                      enabled: enabled,
                    ),
              isEmpty: state.value == null,
              child: child != null
                  ? Opacity(
                      opacity: enabled ? 1 : 0.38,
                      child: child,
                    )
                  : null,
            ),
          ),
        ),
        onSaved: widget.onSaved,
        validator:
            widget.validator ??
            (value) => value == null ? texts.requiredField.message : null,
      ),
    );
  }

  @override
  void dispose() {
    if (widget.focusNode == null) _effectiveFocusNode.dispose();
    super.dispose();
  }
}
