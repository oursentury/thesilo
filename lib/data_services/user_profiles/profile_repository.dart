import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/user_profiles/profile_model.dart';

class ProfileRepository {
  final SupabaseClient _supabase;

  ProfileRepository(this._supabase);

  /// Get the currently logged-in user's profile
  Future<UserProfile?>? getCurrentProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    final data = await _supabase
        .schema('api')
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return data == null ? null : UserProfile.fromJson(data);
  }

  /// Get all users belonging to a specific company
  Future<List<UserProfile>> getCompanyEmployees({
    required String companyId,
  }) async {
    final List<dynamic> response = await _supabase
        .schema('api')
        .from('profiles')
        .select()
        .eq('company_id', companyId)
        .order('full_name', ascending: true);

    return response.map((json) => UserProfile.fromJson(json)).toList();
  }

  /// Update a profile (e.g., changing names or avatars)
  Future<void> updateProfile({
    required UserProfile profile,
  }) async {
    await _supabase
        .schema('api')
        .from('profiles')
        .update(profile.toJson())
        .eq('id', profile.id);
  }

  /// Admin Action: Promote a user to a new role via Edge Function
  /// We call the function we built earlier to update the secure app_metadata
  Future<void> changeUserRole({
    required String targetUserId,
    required String newRole,
  }) async {
    await _supabase.schema('api').rpc(
      'update_user_role',
      params: {'target_user_id': targetUserId, 'new_role': newRole},
    );
  }

  /// Stream current user changes (Realtime)
  /// Useful if an admin changes a user's role while they are using the app
  Stream<UserProfile?> watchProfile(String userId) {
    return _supabase
        .schema('api')
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('id', userId)
        .map((data) => data.isEmpty ? null : UserProfile.fromJson(data.first));
  }
}
