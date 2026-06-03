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
    await _supabase.rpc(
      'adjust_inventory_with_footprint',
      params: {
        'p_inventory_id': inventory.id,
        'p_new_qty': newQuantity,
        'p_footprint': footprint.toJson(),
      },
    );
  }

  /// Real-time stream: Fixed URL limit issue using Array Collections
  Stream<List<InventoryItem>> watchInventory({
    required String companyId,
    String? locationId,
  }) {
    // 1. Stream the raw inventory rows
    return _supabase
        .schema('api')
        .from('inventories')
        .stream(primaryKey: ['id'])
        .eq('company_id', companyId)
        .asyncMap((data) async {
          // 2. Filter by location first (reduces unnecessary lookups)
          var itemsJson = data;
          if (locationId != null && locationId.isNotEmpty) {
            itemsJson = data
                .where((json) => json['location_id'] == locationId)
                .toList();
          }

          // 3. Hydrate product names manually for sorting
          final productIds = itemsJson
              .map((json) => json['product_id'] as String)
              .toSet()
              .toList();

          // Early out if there are no products to hydrate
          if (productIds.isEmpty) {
            return <InventoryItem>[];
          }

          // Convert Dart list collection to a Postgres array literal format string: '{uuid,uuid,uuid}'
          final postgresArrayString = '{${productIds.join(',')}}';

          // Use the filter method with the 'any' operator instead of inFilter
          final List<dynamic> productsData = await _supabase
              .schema('api')
              .from('products')
              .select('id, name')
              .filter('id', 'any', postgresArrayString);

          // Create a lookup map: { "prod_id": "Product Name" }
          final nameLookup = {
            for (var p in productsData) p['id'] as String: p['name'] as String,
          };

          // 4. Map to objects and inject the name (if your model supports it)
          // or just sort based on the lookup map
          final items = itemsJson
              .map((json) => InventoryItem.fromJson(json))
              .toList();

          items.sort((a, b) {
            final nameA = nameLookup[a.productId] ?? '';
            final nameB = nameLookup[b.productId] ?? '';
            return nameA.toLowerCase().compareTo(nameB.toLowerCase());
          });

          return items;
        });
  }
}
