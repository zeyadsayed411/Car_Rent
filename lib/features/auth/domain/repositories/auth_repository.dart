import '../entities/app_user.dart';

abstract interface class AuthRepository {
  Future<AppUser> signIn({required String email, required String password, required AppRole role});
  Future<AppUser> signUpCustomer({required String name, required String email, required String password});
  Future<void> signOut();
}
