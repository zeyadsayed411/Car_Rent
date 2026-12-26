enum AppRole { admin, customer }

class AppUser {
  const AppUser({required this.name, required this.email, required this.role});
  final String name;
  final String email;
  final AppRole role;
}
