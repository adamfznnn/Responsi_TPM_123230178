import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = "https://www.themealdb.com/api/json/v1/1";

  static Future<List<dynamic>> getMealsByCategory(String category) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/filter.php?c=$category'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['meals'] ?? [];
      } else {
        throw Exception('Gagal memuat data. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan saat mengambil data: $e');
    }
  }

  static Future<Map<String, dynamic>> getMealDetail(String idMeal) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/lookup.php?i=$idMeal'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['meals'] != null && data['meals'].isNotEmpty) {
          return data['meals'][0];
        } else {
          throw Exception('Detail makanan tidak ditemukan.');
        }
      } else {
        throw Exception('Gagal memuat detail makanan. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan saat mengambil detail makanan: $e');
    }
  }
}