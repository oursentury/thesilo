import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'company_model.dart'; // The model created previously

class CompanyRepository {
  final SupabaseClient _supabase;

  CompanyRepository(this._supabase);

  /// Fetch the company details for the current user
  /// Uses the company_id stored in the user's profile/metadata
  Future<Company?> getMyCompany(String companyId) async {
    try {
      final data = await _supabase
          .schema('api')
          .from('companies')
          .select()
          .eq('id', companyId)
          .single();

      return Company.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching company: $e');
      return null;
    }
  }

  /// Create a new company
  /// This will trigger the SQL function 'set_company_owner_as_admin'
  Future<Company?> createCompany(Company company) async {
    final data = await _supabase
        .schema('api')
        .from('companies')
        .insert(company.toJson())
        .select()
        .single();

    // Important: Refresh session so the new 'admin' role is added to the JWT
    await _supabase.auth.refreshSession();

    return Company.fromJson(data);
  }

  /// Update company branding or business info
  Future<void> updateCompany(Company company) async {
    try {
      await _supabase
          .schema('api')
          .from('companies')
          .update(company.toJson())
          .eq('id', company.id);
    } catch (e) {
      debugPrint('Error updating company: $e');
      rethrow;
    }
  }

  /// Upload company logo to Supabase Storage and return the public URL
  Future<String?> uploadLogo(String companyId, dynamic fileBytes) async {
    try {
      final String path = 'logos/$companyId.png';

      // Upload to 'company-assets' bucket
      await _supabase.storage
          .from('company-assets')
          .uploadBinary(
            path,
            fileBytes,
            fileOptions: const FileOptions(upsert: true),
          );

      // Get Public URL
      final String publicUrl = _supabase.storage
          .from('company-assets')
          .getPublicUrl(path);

      return publicUrl;
    } catch (e) {
      debugPrint('Logo upload failed: $e');
      return null;
    }
  }

  /// Check if a slug (URL-friendly name) is already taken
  Future<bool> isSlugAvailable(String slug) async {
    final data = await _supabase
        .schema('api')
        .from('companies')
        .select('slug')
        .eq('slug', slug)
        .maybeSingle();

    return data == null;
  }
}
