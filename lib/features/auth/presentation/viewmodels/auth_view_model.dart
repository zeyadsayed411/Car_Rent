import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthViewModel {
  static AuthRepository? repository;
  static AppUser? currentUser;

  AuthViewModel({AuthRepository? overrideRepository})
    : _repository = overrideRepository ?? _requiredRepository;
  final AuthRepository _repository;

  static AuthRepository get _requiredRepository =>
      repository ??
      (throw StateError('Supabase authentication was not initialized.'));

  Future<void> signOut() async {
    await _repository.signOut();
    currentUser = null;
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
    required AppRole role,
  }) async {
    final user = await _repository.signIn(
      email: email,
      password: password,
      role: role,
    );
    currentUser = user;
    return user;
  }

  Future<AppUser> signUpCustomer({
    required String name,
    required String email,
    required String password,
  }) async {
    final user = await _repository.signUpCustomer(
      name: name,
      email: email,
      password: password,
    );
    currentUser = user;
    return user;
  }

  Future<AppUser> verifyCustomerEmail({
    required String email,
    required String token,
  }) async {
    final user = await _repository.verifyCustomerEmail(
      email: email,
      token: token,
    );
    currentUser = user;
    return user;
  }

  Future<void> resendCustomerConfirmation({required String email}) =>
      _repository.resendCustomerConfirmation(email: email);
}
