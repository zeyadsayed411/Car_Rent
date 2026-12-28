import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Temporary in-memory auth for UI development. Replace with a secure backend.
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository();

  static const _adminEmail = 'admin@fleetops.demo';
  static const _adminPassword = 'Admin123!';
  final Map<String, ({String name, String password})> _customers = {};

  @override
  Future<void> signOut() async {}

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
    required AppRole role,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (role == AppRole.admin) {
      if (normalizedEmail == _adminEmail && password == _adminPassword) {
        return AppUser(
          name: 'Fleet Administrator',
          email: normalizedEmail,
          role: AppRole.admin,
        );
      }
      throw const AuthFailure('Admin email or password is incorrect.');
    }
    final account = _customers[normalizedEmail];
    if (account == null || account.password != password) {
      throw const AuthFailure(
        'Customer account was not found or the password is incorrect.',
      );
    }
    return AppUser(
      name: account.name,
      email: normalizedEmail,
      role: AppRole.customer,
    );
  }

  @override
  Future<AppUser> signUpCustomer({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_customers.containsKey(normalizedEmail)) {
      throw const AuthFailure('An account with this email already exists.');
    }
    final cleanName = name.trim();
    _customers[normalizedEmail] = (name: cleanName, password: password);
    return AppUser(
      name: cleanName,
      email: normalizedEmail,
      role: AppRole.customer,
    );
  }

  @override
  Future<AppUser> verifyCustomerEmail({
    required String email,
    required String token,
  }) async {
    throw const AuthFailure(
      'Email verification is available when connected to Supabase.',
    );
  }

  @override
  Future<void> resendCustomerConfirmation({required String email}) async {
    throw const AuthFailure(
      'Email verification is available when connected to Supabase.',
    );
  }
}
