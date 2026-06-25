import 'package:presen_app/core/enums/gender.dart';

class Profile {
  final String? imagePath;
  final String name;
  final String position;
  final String email;
  final String password;
  final Gender gender;

  const Profile({
    this.imagePath,
    required this.name,
    required this.position,
    required this.email,
    required this.password,
    required this.gender,
  });
}

class UpsertProfile extends Profile {
  final int id;
  const UpsertProfile({
    required this.id,
    super.imagePath,
    required super.name,
    required super.position,
    required super.email,
    required super.password,
    required super.gender,
  });
}
