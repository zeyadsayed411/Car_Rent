import 'package:supabase_flutter/supabase_flutter.dart';

class EmployeeSummary {
  const EmployeeSummary({
    required this.userId,
    required this.username,
    required this.name,
    required this.branchName,
    required this.branchCode,
    this.lastLoginAt,
    this.lastLogoutAt,
    this.lastSeenAt,
    this.lastEndReason,
  });

  final String userId;
  final String username;
  final String name;
  final String branchName;
  final String branchCode;
  final DateTime? lastLoginAt;
  final DateTime? lastLogoutAt;
  final DateTime? lastSeenAt;
  final String? lastEndReason;
}

class CreatedEmployee {
  const CreatedEmployee({
    required this.username,
    required this.temporaryPassword,
  });
  final String username;
  final String temporaryPassword;
}

class EmployeeAdminRepository {
  EmployeeAdminRepository(this._client);
  final SupabaseClient _client;

  Future<List<EmployeeSummary>> getEmployees() async {
    final members = await _client
        .from('company_memberships')
        .select(
          'user_id, username, display_name, branch:branches(name, branch_code)',
        )
        .eq('role', 'employee')
        .eq('is_active', true)
        .order('display_name');
    final sessions = await _client
        .from('employee_sessions')
        .select('user_id, login_at, logout_at, last_seen_at, end_reason')
        .order('login_at', ascending: false);

    final latestByUser = <String, Map<String, dynamic>>{};
    for (final session in sessions) {
      final userId = session['user_id'] as String;
      latestByUser.putIfAbsent(userId, () => session);
    }

    return members.map((member) {
      final branch = member['branch'] as Map<String, dynamic>? ?? const {};
      final last = latestByUser[member['user_id'] as String];
      return EmployeeSummary(
        userId: member['user_id'] as String,
        username: member['username'] as String,
        name: member['display_name'] as String,
        branchName: branch['name'] as String? ?? 'Branch',
        branchCode: branch['branch_code'] as String? ?? '',
        lastLoginAt: _date(last?['login_at']),
        lastLogoutAt: _date(last?['logout_at']),
        lastSeenAt: _date(last?['last_seen_at']),
        lastEndReason: last?['end_reason'] as String?,
      );
    }).toList();
  }

  Future<CreatedEmployee> createEmployee({
    required String name,
    required String username,
    required String branchCode,
  }) async {
    final response = await _client.functions.invoke(
      'create-employee',
      body: {
        'display_name': name.trim(),
        'username': username.trim().toLowerCase(),
        'branch_code': branchCode.trim().toUpperCase(),
      },
    );
    final data = response.data;
    if (response.status < 200 ||
        response.status >= 300 ||
        data is! Map<String, dynamic>) {
      final message = data is Map ? data['error']?.toString() : null;
      throw Exception(message ?? 'Could not create employee account.');
    }
    return CreatedEmployee(
      username: data['username'] as String,
      temporaryPassword: data['temporary_password'] as String,
    );
  }
}

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;
