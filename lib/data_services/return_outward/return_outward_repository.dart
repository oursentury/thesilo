import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/return_outward/return_outward_model.dart';

class ReturnOutwardRepository {
  final SupabaseClient _supabase;

  ReturnOutwardRepository({required SupabaseClient supabase}) : _supabase = supabase;

  /// Fetches all supplier returns (Return Outwards) for a specific company
  /// Uses resource embedding to pull nested outward items
  Future<List<ReturnOutward>> getCompanyReturnsOutward(String companyId) async {
    try {
      final List<dynamic> data = await _supabase
          .schema('api')
          .from('returns_outward')
          .select('*, items:returned_outward_items(*)')
          .eq('company_id', companyId)
          .order('created_at', ascending: false);

      return data.map((e) => ReturnOutward.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to fetch company return outwards: $e');
    }
  }

  /// Saves a complete ReturnOutward (Debit Note) via RPC.
  /// This should trigger the inventory reduction at the specified location.
  Future<String> createReturnOutward(ReturnOutward returnData) async {
    try {
      // The RPC should handle:
      // 1. Inserting the parent 'returns_outward'
      // 2. Inserting children 'returned_outward_items'
      // 3. Decrementing stock from 'inventory_items'
      final String returnId = await _supabase.schema('api').rpc(
        'create_return_outward',
        params: {
          'p_return_json': returnData.toJson(),
        },
      );
      return returnId;
    } on PostgrestException catch (e) {
      throw Exception('Supplier return failed: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Fetches returns specifically for a Supplier (useful for supplier statements)
  Future<List<ReturnOutward>> getReturnsBySupplier(String supplierId) async {
    try {
      final List<dynamic> data = await _supabase
          .schema('api')
          .from('returns_outward')
          .select('*, items:returned_outward_items(*)')
          .eq('supplier_id', supplierId)
          .order('created_at', ascending: false);

      return data.map((e) => ReturnOutward.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to fetch supplier returns: $e');
    }
  }

  /// Fetches a specific return by its Debit Note number (e.g., DBN-2026-001)
  Future<ReturnOutward?> getReturnByNumber(String returnNumber) async {
    final data = await _supabase
        .schema('api')
        .from('returns_outward')
        .select('*, items:returned_outward_items(*)')
        .eq('return_number', returnNumber)
        .maybeSingle();

    if (data == null) return null;
    return ReturnOutward.fromJson(data);
  }

  /// Fetches outward returns by location (to see what's leaving a specific branch)
  Future<List<ReturnOutward>> getReturnsByLocation(String locationId) async {
    try {
      final List<dynamic> data = await _supabase
          .schema('api')
          .from('returns_outward')
          .select('*, items:returned_outward_items(*)')
          .eq('location_id', locationId)
          .order('created_at', ascending: false);

      return data.map((e) => ReturnOutward.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to fetch location returns: $e');
    }
  }
}
