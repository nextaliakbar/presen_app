import 'package:presen_app/core/enums/gender.dart';

class RegisterUser {
  final String name;
  final String email;
  final String password;
  final Gender gender;

  const RegisterUser({
    required this.name,
    required this.email,
    required this.password,
    required this.gender,
  });
}
