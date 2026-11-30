import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String status;
  final bool isPhoneVerified;
  final List<String> roles;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.status,
    required this.isPhoneVerified,
    required this.roles,
  });

  bool get isAdmin => roles.contains('admin');
  bool get isCustomer => roles.contains('customer');

  @override
  List<Object?> get props => [id, name, email, phone, status, isPhoneVerified, roles];
}
