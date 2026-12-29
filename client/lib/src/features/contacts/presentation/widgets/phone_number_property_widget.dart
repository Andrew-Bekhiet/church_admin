import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_number_menu_action.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PhoneNumberPropertyWidget extends ConsumerWidget {
  final bool showErrorIfEmpty;
  final String propName;
  final String value;
  final void Function(String) phoneCall;
  final ViewableWithID owner;
  final bool isFamilyNumber;

  final void Function(String)? addToContacts;

  const PhoneNumberPropertyWidget(
    this.propName,
    this.value,
    this.phoneCall, {
    required this.owner,
    required this.isFamilyNumber,
    this.showErrorIfEmpty = true,
    this.addToContacts,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).contacts;
    final Widget? trailing;

    if (value.isNotEmpty) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: PhoneNumberPropertyWidgetKeys.callButton,
            icon: const Icon(Symbols.phone),
            tooltip: texts.propertyWidget.call,
            onPressed: () => phoneCall(value),
          ),
          if (addToContacts case final addToContacts?)
            IconButton(
              key: PhoneNumberPropertyWidgetKeys.addToContactsButton,
              icon: const Icon(Symbols.person_add_alt),
              tooltip: texts.propertyWidget.addToContacts,
              onPressed: () => addToContacts(value),
            ),
          IconButton(
            icon: const ImageIcon(
              AssetImage('assets/whatsapp.png'),
            ),
            tooltip: texts.propertyWidget.whatsapp,
            onPressed: () {
              AnalyticsService.I.track(
                WhatsappChatOpen(owner, isFamilyNumber: isFamilyNumber),
              );
              unawaited(
                ref
                    .read(launcherServiceProvider)
                    .launchWhatsappChat(
                      ref
                          .read(phoneNumberServiceProvider)
                          .formatInternational(value),
                    ),
              );
            },
          ),
          PopupMenuButton<PhoneNumberMenuAction>(
            itemBuilder: (_) => [
              for (final action in PhoneNumberMenuAction.values)
                PopupMenuItem(
                  value: action,
                  child: Text(texts.menuAction(action: action)),
                ),
            ],
            onSelected: (action) {
              switch (action) {
                case PhoneNumberMenuAction.sms:
                  AnalyticsService.I.track(
                    SmsChatOpen(owner, isFamilyNumber: isFamilyNumber),
                  );
                  unawaited(
                    ref
                        .read(launcherServiceProvider)
                        .launchSMSChat(
                          ref
                              .read(phoneNumberServiceProvider)
                              .formatInternational(value),
                        ),
                  );

                case PhoneNumberMenuAction.copy:
                  AnalyticsService.I.track(
                    NumberCopy(owner, isFamilyNumber: isFamilyNumber),
                  );
                  unawaited(Clipboard.setData(ClipboardData(text: value)));
              }
            },
          ),
        ],
      );
    } else if (showErrorIfEmpty) {
      trailing = Tooltip(
        message: texts.propertyWidget.incompleteData,
        child: const Icon(Symbols.warning),
      );
    } else {
      trailing = null;
    }

    return ListTile(
      title: Text(propName, key: PhoneNumberPropertyWidgetKeys.title),
      subtitle: Text(value, key: PhoneNumberPropertyWidgetKeys.value),
      trailing: trailing,
    );
  }
}

abstract final class PhoneNumberPropertyWidgetKeys extends WidgetKeys {
  static const Key callButton = ValueKey((
    PhoneNumberPropertyWidgetKeys,
    #callButton,
  ));
  static const Key addToContactsButton = ValueKey((
    PhoneNumberPropertyWidgetKeys,
    #addToContactsButton,
  ));
  static const Key title = ValueKey((PhoneNumberPropertyWidgetKeys, #title));
  static const Key value = ValueKey((PhoneNumberPropertyWidgetKeys, #value));
}
