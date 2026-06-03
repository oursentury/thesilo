import 'package:flutter/rendering.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/purchases/purchase_model.dart';

class PurchaseRepository {
  final SupabaseClient _supabase;

  PurchaseRepository(this._supabase);

  // 1. Create a Purchase Order (Atomic)
  /// Sends the PO and its items to an RPC function to ensure
  /// both are saved or both fail.
  Future<void> createPurchaseOrder(PurchaseOrder order) async {
    try {
      debugPrint(order.toJson().toString());
      await _supabase
          .schema('api')
          .rpc('create_purchase_order', params: {'p_payload': order.toJson()});
    } catch (e) {
      throw Exception('Failed to create purchase order: $e');
    }
  }

  // 2. Update PO Status (Receive, Finalize, Cancel)
  Future<void> receiveAndFinalize(FinalizedPurchaseOrder order) async {
    // Client-side guard: ensuring the model is actually ready
    if (order.invoiceNumber.isEmpty) {
      throw Exception('Invoice number is required to finalize.');
    }

    try {
      await _supabase
          .schema('api')
          .rpc(
            'receive_and_finalize_po',
            params: {
              'p_payload': order.toJson(),
              // Note: Ensure your toJson() includes the 'items' list
              // as the SQL loop expects 'p_payload->items'
            },
          );
    } catch (e) {
      throw Exception('Finalization failed: $e');
    }
  }

  Future<void> cancelPurchaseOrder(String poId) async {
    try {
      await _supabase
          .schema('api')
          .from('purchase_orders')
          .update({'status': POStatus.cancelled.value})
          .eq('id', poId);
    } catch (e) {
      throw Exception('Cancellation failed: $e');
    }
  }

  // 3. Real-time stream of Purchase Orders
  Stream<List<PurchaseOrder>> watchPurchaseOrders(String companyId) {
    return _supabase
        .schema('api')
        .from('purchase_orders')
        .stream(primaryKey: ['id'])
        .eq('company_id', companyId)
        .order('ordered_at', ascending: false)
        .map(
          (data) => data.map((json) => PurchaseOrder.fromJson(json)).toList(),
        );
  }

  // 4. Fetch a single order with its items
  Future<PurchaseOrder> getPurchaseOrderDetails(String poId) async {
    final response = await _supabase
        .schema('api')
        .from('purchase_orders')
        .select('*, po_items:purchase_order_items(*)')
        .eq('id', poId)
        .single();

    return PurchaseOrder.fromJson(response);
  }

  // 5. Fetch all orders for a company
  Future<List<PurchaseOrder>> getCompanyPurchaseOrders(String companyId) async {
    final response = await _supabase
        .schema('api')
        .from('purchase_orders')
        .select('*, po_items:purchase_order_items(*)')
        .eq('company_id', companyId)
        .order('ordered_at', ascending: false);

    return (response as List)
        .map((json) => PurchaseOrder.fromJson(json))
        .toList();
  }

  // 6. Badge Count for Pending Orders
  Stream<int> watchPendingPOCount(String companyId) {
    return _supabase
        .schema('api')
        .from('purchase_orders')
        .stream(primaryKey: ['id'])
        .eq('company_id', companyId)
        .map(
          (data) => data.where((json) => json['status'] == 'pending').length,
        );
  }
}
