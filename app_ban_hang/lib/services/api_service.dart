import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

class ApiService {
  final _client = SupabaseClient(
    'https://uteuvyuevfnpqxfhfnrq.supabase.co', // URL của bạn
    'sb_publishable_sNOUpUIFT53TGbgp0eNV-w_rwZaKUlk' // Key của bạn
  );

  Future<List<Product>> getProducts() async {
    try {
      final response = await _client.from('product1').select();
      final List<dynamic> data = response as List<dynamic>;
      return data.map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Lỗi kết nối Supabase: $e');
    }
  }
}