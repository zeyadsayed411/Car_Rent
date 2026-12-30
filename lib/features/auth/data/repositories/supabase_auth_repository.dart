import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);
  final SupabaseClient _client;

  Timer? _heartbeat;
  String? _sessionId;

  @override
  Future<AppUser> signInAdmin({
    required String login,
    required String branchCode,
    required String password,
  }) async {
    final normalizedLogin = login.trim();
    if (normalizedLogin.contains('@')) {
      try {
        final response = await _client.auth.signInWithPassword(
          email: normalizedLogin,
          password: password,
        );
        final authUser = response.user;
        if (authUser == null) {
          throw const AuthFailure('The sign-in service returned no user.');
        }
        final membership = await _membershipFor(authUser.id, 'admin');
        final branch = await _branchForCode(
          branchCode,
          companyId: membership['company_id'] as String,
        );
        return await _startSession(
          userId: authUser.id,
          membership: membership,
          branchId: branch['id'] as String,
        );
      } on AuthFailure {
        await _client.auth.signOut();
        rethrow;
      } on AuthException catch (error) {
        await _client.auth.signOut();
        throw AuthFailure(error.message);
      } on PostgrestException catch (error) {
        await _client.auth.signOut();
        throw AuthFailure(error.message);
      }
    }

    return await _signInWithUsername(
      username: normalizedLogin,
      password: password,
      role: 'admin',
      branchCode: branchCode,
    );
  }

  @override
  Future<AppUser> signInEmployee({
    required String username,
    required String password,
  }) async => await _signInWithUsername(
    username: username.trim(),
    password: password,
    role: 'employee',
  );

  Future<AppUser> _signInWithUsername({
    required String username,
    required String password,
    required String role,
    String? branchCode,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'username-login',
        body: {
          'username': username,
          'password': password,
          'role': role,
          if (branchCode != null) 'branch_code': branchCode.trim(),
        },
      );
      final data = response.data;
      if (response.status < 200 ||
          response.status >= 300 ||
          data is! Map<String, dynamic>) {
        final message = data is Map ? data['error']?.toString() : null;
        throw AuthFailure(message ?? 'Could not sign in with those details.');
      }
      final refreshToken = data['refresh_token'] as String?;
      if (refreshToken == null || refreshToken.isEmpty) {
        throw const AuthFailure(
          'The sign-in service returned an invalid session.',
        );
      }
      await _client.auth.setSession(refreshToken);
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw const AuthFailure('The sign-in service returned no user.');
      }
      return await _startSession(
        userId: userId,
        membership: {
          'username': data['username'],
          'display_name': data['display_name'],
          'company_id': data['company_id'],
          'role': data['role'],
          'must_change_password': data['must_change_password'],
        },
        branchId: data['branch_id'] as String,
      );
    } on AuthFailure {
      await _client.auth.signOut();
      rethrow;
    } on FunctionException catch (error) {
      await _client.auth.signOut();
      final details = error.details;
      final message = details is Map ? details['error']?.toString() : null;
      throw AuthFailure(message ?? 'Could not sign in with those details.');
    } on AuthException catch (error) {
      await _client.auth.signOut();
      throw AuthFailure(error.message);
    } on PostgrestException catch (error) {
      await _client.auth.signOut();
      throw AuthFailure(error.message);
    }
  }

  Future<Map<String, dynamic>> _membershipFor(
    String userId,
    String role,
  ) async {
    final membership = await _client
        .from('company_memberships')
        .select(
          'username, display_name, company_id, role, must_change_password, is_active',
        )
        .eq('user_id', userId)
        .eq('role', role)
        .eq('is_active', true)
        .maybeSingle();
    if (membership == null) {
      throw const AuthFailure(
        'This account is not active for the selected role.',
      );
    }
    return membership;
  }

  Future<Map<String, dynamic>> _branchForCode(
    String branchCode, {
    required String companyId,
  }) async {
    final normalizedCode = branchCode.trim().toUpperCase();
    if (normalizedCode.isEmpty) {
      throw const AuthFailure('Enter your branch code.');
    }
    final branch = await _client
        .from('branches')
        .select('id')
        .eq('company_id', companyId)
        .eq('branch_code', normalizedCode)
        .maybeSingle();
    if (branch == null) {
      await _client.auth.signOut();
      throw const AuthFailure(
        'The branch code does not match this admin account.',
      );
    }
    return branch;
  }

  Future<AppUser> _startSession({
    required String userId,
    required Map<String, dynamic> membership,
    required String branchId,
  }) async {
    final companyId = membership['company_id'] as String;
    final inserted = await _client
        .from('employee_sessions')
        .insert({
          'user_id': userId,
          'company_id': companyId,
          'branch_id': branchId,
          'device_label': 'Flutter app',
        })
        .select('id')
        .single();
    _sessionId = inserted['id'] as String;
    _startHeartbeat();
    final currentAuthUser = _client.auth.currentUser;
    return AppUser(
      name: membership['display_name'] as String? ?? '',
      email: currentAuthUser?.email ?? '',
      username: membership['username'] as String? ?? '',
      companyId: companyId,
      branchId: branchId,
      role: membership['role'] == 'admin' ? AppRole.admin : AppRole.employee,
      mustChangePassword: membership['must_change_password'] == true,
      sessionId: _sessionId!,
    );
  }

  void _startHeartbeat() {
    _heartbeat?.cancel();
    _heartbeat = Timer.periodic(const Duration(minutes: 1), (_) async {
      final id = _sessionId;
      if (id == null || _client.auth.currentUser == null) return;
      try {
        await _client
            .from('employee_sessions')
            .update({'last_seen_at': DateTime.now().toUtc().toIso8601String()})
            .eq('id', id)
            .isFilter('logout_at', null);
      } catch (_) {
        // A lost connection must not interrupt the signed-in workspace.
      }
    });
  }

  @override
  Future<void> changePassword(String password) async {
    if (password.length < 10) {
      throw const AuthFailure('Choose a password with at least 10 characters.');
    }
    try {
      await _client.auth.updateUser(UserAttributes(password: password));
      await _client.functions.invoke('complete-password-change');
    } on AuthException catch (error) {
      throw AuthFailure(error.message);
    } on FunctionException catch (error) {
      final details = error.details;
      final message = details is Map ? details['error']?.toString() : null;
      throw AuthFailure(
        message ?? 'Password changed, but account setup did not finish. Sign in again.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    _heartbeat?.cancel();
    final id = _sessionId;
    final user = _client.auth.currentUser;
    if (id != null && user != null) {
      await _client
          .from('employee_sessions')
          .update({
            'last_seen_at': DateTime.now().toUtc().toIso8601String(),
            'logout_at': DateTime.now().toUtc().toIso8601String(),
            'end_reason': 'logout',
          })
          .eq('id', id)
          .eq('user_id', user.id);
    }
    _sessionId = null;
    await _client.auth.signOut();
  }
}
