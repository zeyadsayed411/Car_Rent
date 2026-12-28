import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
    required AppRole role,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Supabase did not return a user.');
      }
      final profile = await _client
          .from('profiles')
          .select('display_name, role')
          .eq('id', user.id)
          .maybeSingle();
      if (profile == null) {
        await _client.auth.signOut();
        throw const AuthFailure(
          'Your account profile is not configured. Contact the workspace administrator.',
        );
      }
      final actualRole = profile['role'] == 'admin'
          ? AppRole.admin
          : AppRole.customer;
      if (actualRole != role) {
        await _client.auth.signOut();
        throw const AuthFailure(
          'This account does not have the selected role.',
        );
      }
      return AppUser(
        name: (profile['display_name'] as String?) ?? user.email ?? '',
        email: user.email ?? email,
        role: actualRole,
      );
    } on AuthFailure {
      rethrow;
    } on AuthException catch (error) {
      throw AuthFailure(error.message);
    } on PostgrestException catch (error) {
      throw AuthFailure(error.message);
    }
  }

  @override
  Future<AppUser> signUpCustomer({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'display_name': name.trim(), 'role': 'customer'},
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Account creation did not return a user.');
      }
      if (response.session == null) {
        throw EmailConfirmationRequired(email.trim());
      }
      return AppUser(
        name: name.trim(),
        email: user.email ?? email,
        role: AppRole.customer,
      );
    } on AuthFailure {
      rethrow;
    } on AuthException catch (error) {
      throw AuthFailure(error.message);
    }
  }

  @override
  Future<AppUser> verifyCustomerEmail({
    required String email,
    required String token,
  }) async {
    try {
      final response = await _client.auth.verifyOTP(
        email: email.trim(),
        token: token.trim(),
        type: OtpType.signup,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Email verification did not return a user.');
      }
      final profile = await _client
          .from('profiles')
          .select('display_name, role')
          .eq('id', user.id)
          .maybeSingle();
      if (profile == null || profile['role'] != 'customer') {
        await _client.auth.signOut();
        throw const AuthFailure(
          'The customer profile was not found. Please contact support.',
        );
      }
      return AppUser(
        name: (profile['display_name'] as String?) ?? user.email ?? email,
        email: user.email ?? email,
        role: AppRole.customer,
      );
    } on AuthFailure {
      rethrow;
    } on AuthException catch (error) {
      throw AuthFailure(error.message);
    } on PostgrestException catch (error) {
      throw AuthFailure(error.message);
    }
  }

  @override
  Future<void> resendCustomerConfirmation({required String email}) async {
    try {
      await _client.auth.resend(type: OtpType.signup, email: email.trim());
    } on AuthException catch (error) {
      throw AuthFailure(error.message);
    }
  }
}
