import '../entities/app_user.dart';

abstract interface class AuthRepository {
  Future<AppUser> signIn({
    required String email,
    required String password,
    required AppRole role,
  });
  Future<AppUser> signUpCustomer({
    required String name,
    required String email,
    required String password,
  });
  Future<AppUser> verifyCustomerEmail({
    required String email,
    required String token,
  });
  Future<void> resendCustomerConfirmation({required String email});
  Future<void> signOut();
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
}

class EmailConfirmationRequired extends AuthFailure {
  const EmailConfirmationRequired(this.email)
    : super('Enter the verification code sent to your email.');

  final String email;
}
