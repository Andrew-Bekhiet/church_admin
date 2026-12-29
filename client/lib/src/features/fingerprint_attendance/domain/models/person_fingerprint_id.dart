import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:equatable/equatable.dart';

class PersonFingerprintId extends Equatable {
  final String id;
  final String employeeCode;
  final DateTime addedAt;
  final User addedBy;

  @override
  List<Object?> get props => [id, employeeCode, addedAt, addedBy];

  const PersonFingerprintId({
    required this.id,
    required this.employeeCode,
    required this.addedAt,
    required this.addedBy,
  });
}
