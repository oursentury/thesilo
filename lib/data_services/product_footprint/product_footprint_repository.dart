import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/product_footprint/product_footprint_model.dart';

class FootprintRepository {
  final SupabaseClient supabase;
  FootprintRepository({required this.supabase});

  /// Fetch history for a specific product
  Future<List<ProductFootprint>> getProductHistory(String productId) async {
    final List<dynamic> data = await supabase
        .schema('api')
        .from('product_footprints')
        .select()
        .eq('product_id', productId)
        .order('created_at', ascending: false);
    return data.map((e) => ProductFootprint.fromJson(e)).toList();
  }

  /// Fetch history for a specific location
  Future<List<ProductFootprint>> getLocationHistory(String locationId) async {
    final List<dynamic> data = await supabase
        .schema('api')
        .from('product_footprints')
        .select()
        .eq('location_id', locationId)
        .order('created_at', ascending: false);
    return data.map((e) => ProductFootprint.fromJson(e)).toList();
  }

  /// Fetch history for a specific location
  Future<List<ProductFootprint>> getCompanyHistory(String companyId) async {
    final List<dynamic> data = await supabase
        .schema('api')
        .from('product_footprints')
        .select()
        .eq('company_id', companyId)
        .order('created_at', ascending: false);
    return data.map((e) => ProductFootprint.fromJson(e)).toList();
  }

  Future<void> adjustStock(ProductFootprint newFootprint) async {
    try {
      // Logic: Send the header and the list of items in one go
      final _ = await supabase.schema('api').rpc(
        'adjust_inventory_and_record_product_footprint_json',
        params: {
          'p_payload': newFootprint.toJson(),
        },
      ); // Returns the UUID of the created sale
    } catch (e) {
      throw Exception('Failed to adjust stock: $e');
    }
  }
}
