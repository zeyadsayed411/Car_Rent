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

  Future<AppUser> signInAdmin({
    required String login,
    required String branchCode,
    required String password,
  }) async {
    final user = await _repository.signInAdmin(
      login: login,
      branchCode: branchCode,
      password: password,
    );
    currentUser = user;
    return user;
  }

  Future<AppUser> signInEmployee({
    required String username,
    required String password,
  }) async {
    final user = await _repository.signInEmployee(
      username: username,
      password: password,
    );
    currentUser = user;
    return user;
  }

  Future<void> changePassword(String password) =>
      _repository.changePassword(password);
}
