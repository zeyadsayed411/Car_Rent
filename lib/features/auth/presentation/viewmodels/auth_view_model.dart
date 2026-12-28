import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/demo_auth_repository.dart';

class AuthViewModel {
  static AuthRepository repository = DemoAuthRepository();

  AuthViewModel({AuthRepository? overrideRepository})
    : _repository = overrideRepository ?? repository;
  final AuthRepository _repository;

  Future<void> signOut() => _repository.signOut();

  Future<AppUser> signIn({
    required String email,
    required String password,
    required AppRole role,
  }) => _repository.signIn(email: email, password: password, role: role);

  Future<AppUser> signUpCustomer({
    required String name,
    required String email,
    required String password,
  }) =>
      _repository.signUpCustomer(name: name, email: email, password: password);

  Future<AppUser> verifyCustomerEmail({
    required String email,
    required String token,
  }) => _repository.verifyCustomerEmail(email: email, token: token);

  Future<void> resendCustomerConfirmation({required String email}) =>
      _repository.resendCustomerConfirmation(email: email);
}
