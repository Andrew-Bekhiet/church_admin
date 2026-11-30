import 'package:church_admin/church_admin.dart';

extension RecipientsWithPhones on Iterable<Recipient> {
  List<Recipient> withPhonesFrom(Iterable<Person> fetched) {
    final fetchedById = {for (final person in fetched) person.id: person};

    return [
      for (final recipient in this)
        if (fetchedById[recipient.person.id] case final fetchedPerson?)
          recipient.withPhonesOf(fetchedPerson)
        else
          recipient,
    ];
  }
}
