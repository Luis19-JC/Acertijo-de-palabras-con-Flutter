import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient client = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getCategories() async {
    final response = await client.from('categories').select('*');
    final List data = response;
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<String>> getWordsForCategory(String categoryName) async {
    final response = await client
        .from('words')
        .select('name') // Select the 'name' column
        .eq('category_type', categoryName);
    final List data = response;
    return data.map((e) => e['name'] as String).toList(); // Map to 'name'
  }
}
