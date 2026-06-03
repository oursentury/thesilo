import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/product_sales/sale_header/sale_model.dart';

class SalesRepository {
  final SupabaseClient _supabase;

  SalesRepository(this._supabase);

  /// 1. Create Sale (Using the Optimized RPC)
  Future<String> createSale(Sale sale) async {
    try {
      // Logic: Send the header and the list of items in one go
      final result = await _supabase.schema('api').rpc(
        'create_sale_with_items',
        params: {
          'sale_data': sale.toJson(),
          'items_data': sale.items.map((i) => i.toJson()).toList(),
        },
      );
      return result as String; // Returns the UUID of the created sale
    } catch (e) {
      throw Exception('Failed to create sale: $e');
    }
  }

  /// 2. Fetch All Sales (With Nested Items)
  Future<List<Sale>> getAllSales(String companyId) async {
    try {
      final List<dynamic> response = await _supabase
          .schema('api')
          .from('sales')
          .select('*, sold_items(*)') // Embedded join
          .eq('company_id', companyId)
          .order('invoice_date', ascending: false);

      return response.map((data) => Sale.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Error fetching sales: $e');
    }
  }

  Future<List<Sale>> getSalesByLocation(String locationId) async {
    try {
      final List<dynamic> response = await _supabase
          .schema('api')
          .from('sales')
          .select('*, sold_items(*)') // Embedded join
          .eq('location_id', locationId)
          .order('invoice_date', ascending: false);

      return response.map((data) => Sale.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Error fetching sales: $e');
    }
  }

  /// 3. Fetch Single Sale by ID
  Future<Sale> getSaleById(String id) async {
    try {
      final data = await _supabase
          .from('sales')
          .select('*, sold_items(*)')
          .eq('id', id)
          .single();

      return Sale.fromJson(data);
    } catch (e) {
      throw Exception('Sale not found: $e');
    }
  }
}
