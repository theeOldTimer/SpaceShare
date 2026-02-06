import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Ensure this package exports Property in its main entry point
import 'package:user_repository/user_repository.dart';

class SupabasePropertyRepo {
  final _supabase = Supabase.instance.client;

  /// 1. Fetch all available spaces
  Future<List<Property>> getProperties() async {
    try {
      final data = await _supabase
          .from('spaces')
          .select()
          .order('created_at', ascending: false);

      return (data as List).map((json) => Property.fromDocument(json)).toList();
    } catch (e) {
      debugPrint("Error fetching properties: $e");
      return [];
    }
  }

  /// 2. Create a new Listing (Space)
  Future<void> createProperty(Property property) async {
    try {
      // Ensure the host_id/owner_id is set to the current user before saving
      final userId = _supabase.auth.currentUser?.id;
      final propertyData = property.toDocument();

      if (userId != null) {
        // We set both to ensure compatibility with your table structure
        propertyData['host_id'] = userId;
        propertyData['owner_id'] = userId;
      } else {
        throw Exception("Authentication required to create a property.");
      }

      await _supabase.from('spaces').insert(propertyData);
    } catch (e) {
      debugPrint("Error creating property: $e");
      rethrow;
    }
  }

  /// 3. Upload Property Images to Supabase Storage
  /// Note: Since your DB uses a single 'image_url', we return the first uploaded URL
  Future<List<String>> uploadPropertyImages(List<XFile> images) async {
    List<String> uploadedUrls = [];
    final userId = _supabase.auth.currentUser?.id;

    if (userId == null) {
      throw Exception("User must be logged in to upload images");
    }

    for (var image in images) {
      // Create a unique path: userId/timestamp_name.jpg
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${image.name}';
      final path = '$userId/$fileName';
      final file = File(image.path);

      try {
        // 1. Upload file
        await _supabase.storage
            .from('space-images')
            .upload(
              path,
              file,
              fileOptions: const FileOptions(
                cacheControl: '3600',
                upsert: false,
              ),
            );

        // 2. Get Public URL
        final String publicUrl = _supabase.storage
            .from('space-images')
            .getPublicUrl(path);

        uploadedUrls.add(publicUrl);
      } catch (e) {
        debugPrint("Upload failed for ${image.name}: $e");
      }
    }
    return uploadedUrls;
  }

  /// 4. Fetch properties owned by a specific Host
  Future<List<Property>> getPropertiesByHost(String hostId) async {
    try {
      final data = await _supabase
          .from('spaces')
          .select()
          // Your JSON showed both host_id and owner_id; eq('owner_id') is usually safer
          .eq('owner_id', hostId);

      return (data as List).map((json) => Property.fromDocument(json)).toList();
    } catch (e) {
      debugPrint("Error fetching host properties: $e");
      return [];
    }
  }

  /// 5. Update an existing Property
  Future<void> updateProperty(Property property) async {
    try {
      await _supabase
          .from('spaces')
          .update(property.toDocument())
          .eq('id', property.propertyId); // Matches 'id' in your JSON
    } catch (e) {
      debugPrint("Error updating property: $e");
      rethrow;
    }
  }

  /// 6. Delete a Property
  Future<void> deleteProperty(String propertyId) async {
    try {
      await _supabase.from('spaces').delete().eq('id', propertyId);
    } catch (e) {
      debugPrint("Error deleting property: $e");
      rethrow;
    }
  }
}