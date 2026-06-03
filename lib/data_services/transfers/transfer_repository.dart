import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/transfers/transfer_models/pending_transfer_model.dart';
import 'package:thesilo/data_services/transfers/transfer_models/stock_transfer_model.dart';

class TransferRepository {
  final SupabaseClient _supabase;

  TransferRepository(this._supabase);

  // 1. Start a transfer (Triggers SQL logic automatically)
  /// Sends the transfer and its items as two JSON objects to the DB RPC.
  Future<void> createTransfer(PendingTransfer transfer) async {
    try {
      await _supabase
          .schema('api')
          .rpc(
            'create_pending_transfer',
            params: {
              'p_payload': transfer.toJson(),
            },
          );
    } catch (e) {
      // Handles RLS violations or Postgres exceptions
      throw Exception('Failed to process atomic transfer: $e');
    }
  }

  // 2. Respond to a transfer
  Future<void> respondToTransfer(String transferId, bool approve) async {
    await _supabase
        .schema('api')
        .rpc(
          'process_transfer_response',
          params: {
            'p_transfer_id': transferId,
            'p_action': approve ? 'APPROVE' : 'REJECT',
          },
        );
  }

  // 3. Stream for real-time UI
  Stream<List<PendingTransfer>> watchPendingTransfers() {
    return _supabase
        .schema('api')
        .from('pending_transfers')
        .stream(primaryKey: ['id'])
        .map(
          (data) => data.map((json) => PendingTransfer.fromJson(json)).toList(),
        );
  }

  Future<List<StockTransfer>> getAllStockTransfers(String companyId) async {
    final response = await _supabase
        .schema('api')
        .from('stock_transfers')
        .select('*')
        .eq('company_id', companyId);
    return response.map((json) => StockTransfer.fromJson(json)).toList();
  }

  Stream<int> watchBadgeCount() {
    return _supabase
        .schema('api')
        .from('pending_transfers')
        .stream(primaryKey: ['id'])
        .map((data) {
          // Client-side filter to count only those where I am the manager of 'to_branch'
          // In a real app, combine this with your local 'managedBranchId' variable
          return data.length;
        });
  }

  Future<List<PendingTransfer>> getPendingTransfers(String companyId) async {
    final response = await _supabase
        .schema('api')
        .from('pending_transfers')
        .select('*, items:transferred_items(*)')
        .eq('company_id', companyId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => PendingTransfer.fromJson(json))
        .toList();
  }

  // RPC call for accurate badge count (on refresh)
  Future<int> getActionRequiredCount() async {
    final res = await _supabase.schema('api').rpc('get_unread_transfer_count');
    return res as int;
  }
}
