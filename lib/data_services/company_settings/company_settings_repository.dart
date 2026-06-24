import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/company_settings/company_setting_model.dart';

class SettingsRepository {
  final SupabaseClient _supabase;
  SettingsRepository(this._supabase);

  /// Fetch settings for a specific company
  Future<CompanySetting?> getCompanySettings(String companyId) async {
    try {
      final data = await _supabase
          .schema('api')
          .from('company_settings')
          .select()
          .eq('company_id', companyId)
          .maybeSingle();

      if (data == null) {
        print('REPO: No row found for company_id: $companyId');
        return null;
      }

      print('REPO: Raw Data Received: $data');

      // This is likely where it crashes
      return CompanySetting.fromJson(data);

    } catch (e, stack) {
      print('REPO ERROR: $e');
      print('STACKTRACE: $stack');
      rethrow; // <--- DO NOT return null here. Let the UI see the error.
    }
  }

  /// Update company settings
  /// We use .upsert() so it creates the row if it's the first time
  Future<void> updateSettings(CompanySetting settings) async {
    await _supabase
        .schema('api')
        .from('company_settings')
        .upsert(settings.toJson(), onConflict: 'company_id');
  }

  /// Watch settings for real-time UI updates
  /// Useful for showing the company logo or currency throughout the app
  Stream<CompanySetting?> watchSettings(String companyId) {
    return _supabase
        .schema('api')
        .from('company_settings')
        .stream(primaryKey: ['id'])
        .eq('company_id', companyId)
        .map((data) {
          if (data.isEmpty) return null;
          return CompanySetting.fromJson(data.first);
        });
  }

  /// Specifically update the tax rate
  /// (Useful for the calculation logic we discussed earlier)
  Future<void> updateTaxRate(String companyId, double newRate) async {
    await _supabase
        .schema('api')
        .from('company_settings')
        .update({'tax_rate': newRate})
        .eq('company_id', companyId);
  }
}
