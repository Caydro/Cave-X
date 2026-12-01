import 'package:equatable/equatable.dart';

class HardwareTypeEntity extends Equatable {
  final int id;
  final String code;
  final String name;
  final String slug;
  final int count;

  const HardwareTypeEntity({
    required this.id,
    required this.code,
    required this.name,
    required this.slug,
    required this.count,
  });

  @override
  List<Object?> get props => [id, code, name, slug, count];
}
