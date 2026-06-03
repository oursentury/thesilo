import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thesilo/data_services/categories/category_model.dart';

class CategoryRepository {
  final SupabaseClient _supabase;

  CategoryRepository(this._supabase);

  /// Fetch all categories for the current user's company
  Future<List<ProductCategory>> getCompanyCategories(String companyId) async {
    try {
      final response = await _supabase
          .schema('api')
          .from('categories')
          .select()
          .eq('company_id', companyId)
          .order('sort_order', ascending: true);

      return (response as List)
          .map((json) => ProductCategory.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch categories: $e');
    }
  }

  /// Fetch only root categories (those without a parent_id)
  Future<List<ProductCategory>> getRootCategories() async {
    try {
      final response = await _supabase
          .schema('api')
          .from('categories')
          .select()
          .isFilter('parent_id', null)
          .order('sort_order', ascending: true);

      return (response as List)
          .map((json) => ProductCategory.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch root categories: $e');
    }
  }

  /// Fetch subcategories for a specific parent
  Future<List<ProductCategory>> getSubCategories(String parentId) async {
    try {
      final response = await _supabase
          .schema('api')
          .from('categories')
          .select()
          .eq('parent_id', parentId)
          .order('sort_order', ascending: true);

      return (response as List)
          .map((json) => ProductCategory.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch subcategories: $e');
    }
  }

  /// Create a new category
  Future<ProductCategory> createCategory(ProductCategory category) async {
    try {
      final response = await _supabase
          .schema('api')
          .from('categories')
          .insert(category.toJson())
          .select()
          .single();

      return ProductCategory.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create category: $e');
    }
  }

  /// Update an existing category
  Future<ProductCategory> updateCategory(ProductCategory category) async {
    try {
      final response = await _supabase
          .schema('api')
          .from('categories')
          .update(category.toJson())
          .eq('id', category.id)
          .select()
          .single();

      return ProductCategory.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update category: $e');
    }
  }

  /// Delete a category
  Future<void> deleteCategory(String id) async {
    try {
      await _supabase.schema('api').from('categories').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete category: $e');
    }
  }

  /// Search categories using 2026 Semantic Tags
  /// This checks if the query exists within the semantic_tags array
  Future<List<ProductCategory>> searchBySemanticTag(String query) async {
    try {
      final response = await _supabase
          .schema('api')
          .from('categories')
          .select()
          .contains('semantic_tags', [query.toLowerCase()]);

      return (response as List)
          .map((json) => ProductCategory.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Search failed: $e');
    }
  }
}
