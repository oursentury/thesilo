import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/return_inward/return_inward_model.dart';

class ReturnInwardRepository {
  final SupabaseClient supabase;

  ReturnInwardRepository({required this.supabase});

  /// Fetches all returns for a specific company
  /// Includes nested items via the aliased join we set up earlier
  Future<List<ReturnInward>> getCompanyReturns(String companyId) async {
    final List<dynamic> data = await supabase
        .schema('api')
        .from('returns_inward')
        .select('*, items:returned_items(*)')
        .eq('company_id', companyId)
        .order('created_at', ascending: false);

    return data.map((e) => ReturnInward.fromJson(e)).toList();
  }

  /// Saves a complete ReturnInward via the PostgreSQL RPC function.
  /// This handles parent/children and inventory updates in a single transaction.
  Future<String> createReturn(ReturnInward returnData) async {
    try {
      // We call the custom function we created in the database
      final String returnId = await supabase.schema('api').rpc(
        'create_return_inward',
        params: {
          'p_return_json': returnData.toJson(),
        },
      );
      return returnId;
    } on PostgrestException catch (e) {
      // This catches 'RAISE EXCEPTION' messages from your SQL function
      throw Exception('Return processing failed: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Fetches a specific return by its unique return number (e.g., RET-1001)
  Future<ReturnInward?> getReturnByNumber(String returnNumber) async {
    final data = await supabase
        .schema('api')
        .from('returns_inward')
        .select('*, items:returned_items(*)')
        .eq('return_number', returnNumber)
        .maybeSingle();

    if (data == null) return null;
    return ReturnInward.fromJson(data);
  }

  /// Fetches all returns for a specific location/branch
    Future<List<ReturnInward>> getReturnsByLocation(String locationId) async {
      final List<dynamic> data = await supabase
          .schema('api')
          .from('returns_inward')
          .select('*, items:returned_items(*)')
          .eq('location_id', locationId)
          .order('created_at', ascending: false);

      return data.map((e) => ReturnInward.fromJson(e)).toList();
    }
}
