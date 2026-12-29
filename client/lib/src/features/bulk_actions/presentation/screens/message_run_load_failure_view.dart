import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/message_run_app_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MessageRunLoadFailureView extends StatelessWidget {
  final String title;
  final int selectedCount;

  const MessageRunLoadFailureView({
    required this.title,
    required this.selectedCount,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).bulkActions;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: MessageRunAppBar(
        title: title,
        selectedCount: selectedCount,
        onCancel: () => Navigator.of(context).pop(),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: colorScheme.errorContainer,
                child: Icon(
                  Symbols.phone_disabled,
                  size: 34,
                  color: colorScheme.onErrorContainer,
                ),
              ),
              Text(
                texts.loadFailure.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              Text(
                texts.loadFailure.description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              FilledButton.icon(
                key: MessageRunLoadFailureViewKeys.retryButton,
                style: theme.primaryContainerFilledButtonStyle,
                icon: const Icon(Symbols.refresh),
                label: Text(texts.loadFailure.retry),
                onPressed: () =>
                    unawaited(context.read<MessageRunCubit>().load()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class MessageRunLoadFailureViewKeys extends WidgetKeys {
  static const Key retryButton = ValueKey((
    MessageRunLoadFailureViewKeys,
    #retryButton,
  ));
}
