class AccountNotFoundException implements Exception {
  const AccountNotFoundException();

  @override
  String toString() => 'Akun tidak ditemukan';
}

class EmailExistsException implements Exception {
  const EmailExistsException();

  @override
  String toString() => 'Email telah terdaftar';
}
