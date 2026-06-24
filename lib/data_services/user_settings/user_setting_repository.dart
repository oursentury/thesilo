import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/user_settings/user_setting_model.dart';

class UserSettingsRepository {
  final SupabaseClient _supabase;

  UserSettingsRepository({required SupabaseClient supabase}) : _supabase = supabase;

  /// Fetches settings for a specific user.
  /// If no settings exist yet, it returns null so the Notifier can provide defaults.
  Future<UserSettings?> getUserSettings(String userId) async {
    try {
      final data = await _supabase
          .schema('api')
          .from('user_settings')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (data == null) return null;
      return UserSettings.fromJson(data);
    } catch (e) {
      throw Exception('Failed to fetch user settings: $e');
    }
  }

  /// Saves or Updates user settings using 'upsert'.
  /// This ensures we don't get 'duplicate key' errors on the user_id PRIMARY KEY.
  Future<void> saveSettings(UserSettings settings) async {
    try {
      await _supabase
          .schema('api')
          .from('user_settings')
          .upsert(settings.toJson());
    } on PostgrestException catch (e) {
      throw Exception('Failed to save settings: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred while saving settings: $e');
    }
  }

  /// Specific method to update just the default location (used when switching branches)
  Future<void> updateDefaultLocation(String userId, String locationId) async {
    try {
      await _supabase
          .schema('api')
          .from('user_settings')
          .update({'default_location_id': locationId})
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to update default location: $e');
    }
  }
}
