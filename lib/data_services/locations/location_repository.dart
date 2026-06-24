import 'package:flutter/rendering.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'location_model.dart';

class LocationRepository {
  final SupabaseClient _supabase;

  LocationRepository(this._supabase);

  /// Fetch all locations for a specific company
  /// In 2026, we use a single query to get the location and the manager's name
  Future<List<Location>> getCompanyLocations(String companyId) async {
    try {
      final List<dynamic> data = await _supabase
          .schema('api')
          .from('locations')
          .select()
          .eq('company_id', companyId)
          .order('name', ascending: true);

      return data.map((json) => Location.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error fetching locations: $e');
      return [];
    }
  }

  /// Create a new location
  Future<Location?> createLocation(Location location) async {
    try {
      final data = await _supabase
          .schema('api')
          .from('locations')
          .insert(location.toJson())
          .select()
          .single();

      return Location.fromJson(data);
    } catch (e) {
      debugPrint('Error creating location: $e');
      return null;
    }
  }

  /// Update an existing location (including assigning a manager)
  Future<void> updateLocation(Location location) async {
    try {
      await _supabase
          .schema('api')
          .from('locations')
          .update(location.toJson())
          .eq('id', location.id);
    } catch (e) {
      debugPrint('Error updating location: $e');
      rethrow;
    }
  }

  /// Assign a specific user to a location
  /// This is a convenience method for the copyWith workflow
  Future<void> assignManager(String locationId, String? userId) async {
    try {
      await _supabase
          .schema('api')
          .from('locations')
          .update({'manager_id': userId})
          .eq('id', locationId);
    } catch (e) {
      debugPrint('Error assigning manager: $e');
      rethrow;
    }
  }

  /// Delete a location
  Future<void> deleteLocation(String locationId) async {
    try {
      await _supabase
          .schema('api')
          .from('locations')
          .delete()
          .eq('id', locationId);
    } catch (e) {
      debugPrint('Error deleting location: $e');
      rethrow;
    }
  }

  /// Real-time stream of locations for a specific company
  /// Useful for dashboards that need to reflect user assignments immediately
  Stream<List<Location>> watchLocations(String companyId) {
    return _supabase
        .schema('api')
        .from('locations')
        .stream(primaryKey: ['id'])
        .eq('company_id', companyId)
        .map((data) => data.map((json) => Location.fromJson(json)).toList());
  }

  Future<Location> getManagerLocation(String userId) async {
    try {
      final data = await _supabase
          .schema('api')
          .from('locations')
          .select()
          .eq('manager_id', userId)
          .single();

      return Location.fromJson(data);
    } catch (e) {
      debugPrint('Error getting manager location: $e');
      rethrow;
    }
  }

}
