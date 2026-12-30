import '../entities/app_user.dart';

abstract interface class AuthRepository {
  Future<AppUser> signInAdmin({
    required String login,
    required String branchCode,
    required String password,
  });

  Future<AppUser> signInEmployee({
    required String username,
    required String password,
  });

  Future<void> changePassword(String password);
  Future<void> signOut();
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
}
