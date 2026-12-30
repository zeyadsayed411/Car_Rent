enum AppRole { admin, employee }

class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.role,
    required this.username,
    required this.companyId,
    required this.branchId,
    required this.sessionId,
    this.mustChangePassword = false,
  });

  final String name;
  final String email;
  final String username;
  final String companyId;
  final String branchId;
  final String sessionId;
  final AppRole role;
  final bool mustChangePassword;
}
