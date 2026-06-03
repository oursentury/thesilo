import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/suppliers/supplier_model.dart';

class SupplierRepository {
  final SupabaseClient _supabase;

  SupplierRepository(this._supabase);

  // 1. Create or Update Supplier
  /// Uses upsert to handle both new entries and edits
  Future<void> saveSupplier(Supplier supplier) async {
    try {
      await _supabase.schema('api').from('suppliers').upsert(supplier.toJson());
    } catch (e) {
      throw Exception('Failed to save supplier: $e');
    }
  }

  // 2. Real-time Stream of all Suppliers
  Stream<List<Supplier>> watchSuppliers(String companyId) {
    return _supabase
        .schema('api')
        .from('suppliers')
        .stream(primaryKey: ['id'])
        .eq('company_id', companyId)
        .order('name', ascending: true)
        .map((data) => data.map((json) => Supplier.fromJson(json)).toList());
  }

  // 3. Search Suppliers
  /// Useful for populating a dropdown or search bar when creating a Purchase Order
  Future<List<Supplier>> searchSuppliers(String companyId, String query) async {
    final response = await _supabase
        .schema('api')
        .from('suppliers')
        .select()
        .eq('company_id', companyId)
        .ilike('name', '%$query%');

    return (response as List).map((json) => Supplier.fromJson(json)).toList();
  }

  // 4. Fetch Single Supplier by ID
  Future<Supplier?> getSupplierById(String id) async {
    final response = await _supabase
        .schema('api')
        .from('suppliers')
        .select()
        .eq('id', id)
        .maybeSingle();

    return response != null ? Supplier.fromJson(response) : null;
  }

  Future<List<Supplier>> getSuppliersByCategory(
    String companyId,
    String category,
  ) async {
    final response = await _supabase
        .schema('api')
        .from('suppliers')
        .select()
        .eq('company_id', companyId)
        .eq('category', category);

    return (response as List).map((json) => Supplier.fromJson(json)).toList();
  }

  // 5. Delete Supplier
  Future<void> deleteSupplier(String id) async {
    try {
      await _supabase.schema('api').from('suppliers').delete().eq('id', id);
    } catch (e) {
      // Typically fails if restricted by foreign keys (e.g., existing POs)
      throw Exception(
        'Could not delete supplier. They may have active orders.',
      );
    }
  }
}
