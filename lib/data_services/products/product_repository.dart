import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/products/product_model.dart';

class ProductRepository {
  final SupabaseClient supabase;
  ProductRepository({required this.supabase});

  Future<List<Product>> getCompanyProducts(String companyId) async {
    final List<dynamic> data = await supabase
        .schema('api')
        .from('products')
        .select('*, categories!inner(sort_order)')
        .eq('company_id', companyId)
        .order('sort_order', referencedTable: 'categories');
    return data.map((e) => Product.fromJson(e)).toList();
  }

  Future<Product> upsertProduct(Product product) async {
    final data = await supabase
        .schema('api')
        .from('products')
        .upsert(product.toJson())
        .select()
        .single();
    return Product.fromJson(data);
  }
}
