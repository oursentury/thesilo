import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/inventory/inventory_model.dart';
import 'package:thesilo/data_services/product_footprint/product_footprint_model.dart';

class InventoryRepository {
  final SupabaseClient _supabase;
  InventoryRepository(this._supabase);

  /// Get inventory levels for a specific location (Static Fetch)
  Future<List<InventoryItem>> getLocationInventory(String locationId) async {
    try {
      // Future select supports relational ordering perfectly
      final data = await _supabase
          .schema('api')
          .from('inventories')
          .select('''
            *,
            products!inner (
              name
            )
          ''')
          .eq('location_id', locationId)
          .order('name', referencedTable: 'products', ascending: true);

      return (data as List).map((e) => InventoryItem.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load inventory: $e');
    }
  }

  Future<void> trackInventoryItem(InventoryItem item) async {
    await _supabase.schema('api').from('inventories').insert(item.toJson());
  }

  /// Strategic Method: Adjusts Inventory and logs the Footprint
  Future<void> adjustStock({
    required InventoryItem inventory,
    required double change,
    required String actorId,
    required String type,
    String? notes,
  }) async {
    final double newQuantity = inventory.quantityOnHand + change;

    final footprint = ProductFootprint.empty().copyWith(
      companyId: inventory.companyId,
      productId: inventory.productId,
      locationId: inventory.locationId,
      actorId: actorId,
      operationType: type,
      quantityBefore: inventory.quantityOnHand.toDouble(),
      quantityChange: change,
      quantityAfter: newQuantity.toDouble(),
      notes: notes,
    );

    // Ensure your Postgres RPC 'adjust_inventory_with_footprint' exists
    await _supabase.schema('api').rpc(
      'adjust_inventory_with_footprint',
      params: {
        'p_inventory_id': inventory.id,
        'p_new_qty': newQuantity,
        'p_footprint': footprint.toJson(),
      },
    );
  }

  /// Fetch all inventory for a company (optionally filtered by location).
  Future<List<InventoryItem>> getCompanyInventory({
    required String companyId,
    String? locationId,
  }) async {
    try {
      var query = _supabase
          .schema('api')
          .from('inventories')
          .select('''
            *,
            products!inner (
              name
            )
          ''')
          .eq('company_id', companyId);

      if (locationId != null && locationId.isNotEmpty) {
        query = query.eq('location_id', locationId);
      }

      final data = await query.order(
        'name',
        referencedTable: 'products',
        ascending: true,
      );

      return (data as List).map((e) => InventoryItem.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load company inventory: $e');
    }
  }
}
