import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the position in a pass counts only the people in that pass', () {
    const phone = PhoneContact(id: 'c1', phone: '01000000001');
    Recipient recipientOf(String id, List<PhoneContact> contacts) =>
        Recipient.of(Person(id: id, name: id, contacts: contacts));

    final firstInPass = MessageRunComposing(
      recipients: [
        recipientOf('mark', [phone]).asSent(),
        recipientOf('peter', []),
        recipientOf('mina', [phone]),
        recipientOf('john', [phone]),
      ],
      opensNextChatOnReturn: false,
      canUseFallbackChannel: false,
    ).firstRemainingOrPassEnded(isResumedPass: true) as MessageRunSending;
    final secondInPass =
        firstInPass
                .withCurrent(firstInPass.current.asSent())
                .nextRemainingOrPassEnded()
            as MessageRunSending;

    expect(secondInPass.currentIndexInPass, 1);
  });
}
