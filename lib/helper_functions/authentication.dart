import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/shared_resources.dart';

class Authentication {
  final Ref _ref;

  // 1. Pass the Ref in the constructor
  Authentication(this._ref);

  // 2. Access the client by reading the provider through the ref
  SupabaseClient get _supabaseClient =>
      _ref.read(SharedResources.supabaseClientProvider);

  Future<void> beginPasswordlessAuth(String email) async {
    // 3. Methods are now callable on the actual client instance
    await _supabaseClient.auth.signInWithOtp(email: email);
  }

  Future<AuthResponse> validateAuthentication({
    required String email,
    required String token,
  }) async {
    return await _supabaseClient.auth.verifyOTP(
      // Ensure 'type' matches your Supabase 2026 settings (e.g., email or signup)
      type: OtpType.email,
      email: email,
      token: token,
    );
  }

  static Future<void> signOut(WidgetRef ref, SupabaseClient client) async {
    SharedResources.invalidateRiverpodProviders(ref);
    await client.auth.signOut();
  }

  Future<Role> checkAuthorizationLevel() async {
    final user = _supabaseClient.auth.currentUser;
    switch (user?.appMetadata['role']) {
      case 'CLERK':
        return Role.clerk;
      case 'ADMIN':
        return Role.admin;
      case 'GUEST':
        return Role.guest;
      case 'SUPER_ADMIN':
        return Role.superAdmin;
      default:
        return Role.unauthorized;
    }
  }

  /*
  Future<void> updateAuthorizationLevel(AuthorizationLevel level) async {
    await _supabaseClient.auth.updateUserAttributes({
      'authorization_level': level.toString(),
    });
  }
   */
}

enum Role {
  clerk('CLERK'),
  admin('ADMIN'),
  guest('GUEST'),
  superAdmin('SUPER_ADMIN'),
  unauthorized('UNAUTHORIZED');

  const Role(this.value);
  final String value;
}
