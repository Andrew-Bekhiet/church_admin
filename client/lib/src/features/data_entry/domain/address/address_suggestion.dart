import 'package:church_admin/src/features/data_entry/domain/models/address.dart';

sealed class AddressSuggestion {
  const AddressSuggestion();
}

final class AddressSuggested extends AddressSuggestion {
  final Address address;

  const AddressSuggested(this.address);
}

final class NoAddressSuggestion extends AddressSuggestion {
  const NoAddressSuggestion();
}
