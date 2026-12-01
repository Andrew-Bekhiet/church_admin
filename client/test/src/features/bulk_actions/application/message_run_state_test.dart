import 'package:church_admin/church_admin.dart';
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
