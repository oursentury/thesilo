import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/customers/customer_model.dart';

class CustomerRepository {
  final SupabaseClient _supabase;

  CustomerRepository(this._supabase);

  /// 1. Fetch All Customers with Stats
  /// We query the 'customer_stats' VIEW created in SQL for performance
  Future<List<Customer>> getAllCustomers(String companyId) async {
    try {
      final List<dynamic> response = await _supabase
          .schema('api')
          .from('customer_stats') // <--- Use the name of your SQL View here
          .select()
          .eq('company_id', companyId)
          .order('name', ascending: true);

      return response.map((data) => Customer.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Failed to load customers: $e');
    }
  }

  /// 2. Get Single CustomerStats
  Future<Customer> getCustomerByPhone(String phone) async {
    try {
      final data = await _supabase
          .schema('api')
          .from('customer_stats')
          .select()
          .eq('phone', phone)
          .single();

      return Customer.fromJson(data);
    } catch (e) {
      throw Exception('Customer not found: $e');
    }
  }

  /// 3. Create or Update Customer
  /// This targets the 'customers' TABLE (Views are usually read-only)
  Future<Customer> saveCustomer(Customer customer) async {
    try {
      final response = await _supabase
          .schema('api')
          .from('customers')
          .upsert(customer.toJson())
          .select()
          .single();

      return Customer.fromJson(response);
    } catch (e) {
      throw Exception('Failed to save customer: $e');
    }
  }

  /// 4. Search Customers (Desktop Optimization)
  Future<List<Customer>> searchCustomers(String query) async {
    final response = await _supabase
        .schema('api')
        .from('customer_stats')
        .select()
        .or('name.ilike.%$query%,phone.ilike.%$query%')
        .limit(10);

    return (response as List).map((data) => Customer.fromJson(data)).toList();
  }
}
