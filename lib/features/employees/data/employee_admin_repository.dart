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

class EmployeeSessionEntry {
  const EmployeeSessionEntry({
    required this.loginAt,
    required this.lastSeenAt,
    this.logoutAt,
    this.endReason,
  });

  final DateTime loginAt;
  final DateTime lastSeenAt;
  final DateTime? logoutAt;
  final String? endReason;
}

class EmployeeRentalEntry {
  const EmployeeRentalEntry({
    required this.customerName,
    required this.carName,
    required this.carCategory,
    required this.carPlate,
    required this.pickupAt,
    required this.rentalDays,
    required this.isWeddingBooking,
    required this.rentalType,
    required this.status,
  });

  final String customerName;
  final String carName;
  final String carCategory;
  final String carPlate;
  final DateTime pickupAt;
  final int rentalDays;
  final bool isWeddingBooking;
  final String rentalType;
  final String status;
}

class EmployeeActivity {
  const EmployeeActivity({required this.sessions, required this.rentals});

  final List<EmployeeSessionEntry> sessions;
  final List<EmployeeRentalEntry> rentals;
}

class EmployeeAdminRepository {
  EmployeeAdminRepository(this._client, {required this.companyId});
  final SupabaseClient _client;
  final String companyId;

  Future<List<EmployeeSummary>> getEmployees() async {
    final members = await _client
        .from('company_memberships')
        .select(
          'user_id, username, display_name, branch:branches!company_memberships_branch_id_company_id_fkey(name, branch_code)',
        )
        .eq('company_id', companyId)
        .eq('role', 'employee')
        .eq('is_active', true)
        .order('display_name');
    final sessions = await _client
        .from('employee_sessions')
        .select('user_id, login_at, logout_at, last_seen_at, end_reason')
        .eq('company_id', companyId)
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

  Future<EmployeeActivity> getActivity(String userId) async {
    final sessionRows = await _client
        .from('employee_sessions')
        .select('login_at, last_seen_at, logout_at, end_reason')
        .eq('company_id', companyId)
        .eq('user_id', userId)
        .order('login_at', ascending: false);
    final rentalRows = await _client
        .from('bookings')
        .select(
          'customer_name, pickup_at, rental_days, is_wedding_booking, rental_type, status, cars(name, category, plate)',
        )
        .eq('company_id', companyId)
        .eq('created_by', userId)
        .order('created_at', ascending: false);

    return EmployeeActivity(
      sessions: sessionRows
          .map(
            (row) => EmployeeSessionEntry(
              loginAt: _date(row['login_at'])!,
              lastSeenAt: _date(row['last_seen_at']) ?? _date(row['login_at'])!,
              logoutAt: _date(row['logout_at']),
              endReason: row['end_reason'] as String?,
            ),
          )
          .toList(growable: false),
      rentals: rentalRows
          .map((row) {
            final car = row['cars'] as Map<String, dynamic>? ?? const {};
            return EmployeeRentalEntry(
              customerName: row['customer_name'] as String,
              carName: car['name'] as String? ?? 'Car',
              carCategory: car['category'] as String? ?? '',
              carPlate: car['plate'] as String? ?? '',
              pickupAt: _date(row['pickup_at'])!,
              rentalDays: (row['rental_days'] as num).toInt(),
              isWeddingBooking: row['is_wedding_booking'] as bool? ?? false,
              rentalType: row['rental_type'] as String,
              status: row['status'] as String,
            );
          })
          .toList(growable: false),
    );
  }

  Future<CreatedEmployee> createEmployee({
    required String name,
    required String username,
    required String branchCode,
    required String temporaryPassword,
  }) async {
    final response = await _client.functions.invoke(
      'create-employee',
      body: {
        'display_name': name.trim(),
        'username': username.trim().toLowerCase(),
        'branch_code': branchCode.trim().toUpperCase(),
        'temporary_password': temporaryPassword,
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

  Future<void> resetEmployeePassword({
    required String userId,
    required String temporaryPassword,
  }) async {
    final response = await _client.functions.invoke(
      'reset-employee-password',
      body: {'user_id': userId, 'temporary_password': temporaryPassword},
    );
    final data = response.data;
    if (response.status < 200 ||
        response.status >= 300 ||
        data is! Map<String, dynamic>) {
      final message = data is Map ? data['error']?.toString() : null;
      throw Exception(message ?? 'Could not reset employee password.');
    }
  }
}

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;
