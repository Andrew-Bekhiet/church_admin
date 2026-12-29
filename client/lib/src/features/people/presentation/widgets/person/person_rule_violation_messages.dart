import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_rule_violation.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_rule_violation_section.dart';
import 'package:church_admin/src/features/people/presentation/utils/person_rule_violation_message.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class PersonRuleViolationMessages extends StatelessWidget {
  final ValueListenable<Set<PersonRuleViolation>> violations;
  final PersonRuleViolationSection section;

  const PersonRuleViolationMessages({
    required this.violations,
    required this.section,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final errorStyle = TextTheme.of(
      context,
    ).bodySmall?.copyWith(color: ColorScheme.of(context).error);

    return ValueListenableBuilder<Set<PersonRuleViolation>>(
      valueListenable: violations,
      builder: (context, shown, _) {
        final messages = shown.where((v) => v.section == section);
        if (messages.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              for (final violation in messages)
                Text(
                  violation.messageIn(Translations.of(context)),
                  key: PersonRuleViolationMessagesKeys.messageFor(violation),
                  style: errorStyle,
                ),
            ],
          ),
        );
      },
    );
  }
}

abstract final class PersonRuleViolationMessagesKeys extends WidgetKeys {
  static Key messageFor(PersonRuleViolation violation) => ValueKey((
    PersonRuleViolationMessagesKeys,
    #messageFor,
    violation.runtimeType,
  ));
}
