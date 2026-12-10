import 'package:equatable/equatable.dart';

class PersonContact extends Equatable {
  final String? birthDate;
  final String? phone;
  final String? fatherPhone;
  final String? motherPhone;

  @override
  List<Object?> get props => [birthDate, phone, fatherPhone, motherPhone];

  const PersonContact({
    this.birthDate,
    this.phone,
    this.fatherPhone,
    this.motherPhone,
  });

  factory PersonContact.fromJson(Map<String, dynamic> json) => PersonContact(
    birthDate: json['birth_date']?.toString(),
    phone: json['phone']?.toString(),
    fatherPhone: json['father_phone']?.toString(),
    motherPhone: json['mother_phone']?.toString(),
  );
}
