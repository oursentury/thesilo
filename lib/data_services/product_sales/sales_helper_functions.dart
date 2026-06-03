import 'package:supabase_flutter/supabase_flutter.dart';

class SalesHelperFunctions {
  final SupabaseClient _supabase;
  SalesHelperFunctions(this._supabase);

  Future<List<Map<String, dynamic>>> getTopSellingProducts() async {
    // Queries the items table directly for analytics
    final response = await _supabase
        .schema('api')
        .from('sale_items')
        .select('product_id, description, quantity.sum()')
        .order('sum', ascending: false)
        .limit(10);
    return List<Map<String, dynamic>>.from(response);
  }
}
