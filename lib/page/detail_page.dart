import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../service/api_service.dart';

class DetailPage extends StatelessWidget {
  final String idMeal;

  const DetailPage({super.key, required this.idMeal});

  // Fungsi untuk membuka URL website sumber resep asli luar aplikasi
  Future<void> _launchURL(String? urlString) async {
    if (urlString == null || urlString.isEmpty) {
      return;
    }
    
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Tidak dapat membuka tautan: $urlString';
      }
    } catch (e) {
      debugPrint("Error launching URL: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Makanan"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: ApiService.getMealDetail(idMeal),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Terjadi kesalahan: ${snapshot.error}"));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text("Detail makanan tidak ditemukan."));
          }

          final meal = snapshot.data!;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Foto Makanan
                Image.network(
                  meal['strMealThumb'] ?? '',
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      Container(
                        height: 250,
                        color: Colors.grey,
                        child: Icon(Icons.broken_image, size: 50),
                      ),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. Nama Makanan
                      Text(
                        meal['strMeal'] ?? 'Nama Tidak Tersedia',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      // 3. Kategori & 4. Negara/Asal (Area)
                      Row(
                        children: [
                          Chip(
                            label: Text("Category: ${meal['strCategory'] ?? '-'}"),
                            backgroundColor: Colors.blue.withValues(alpha: 0.1),
                          ),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text("Area: ${meal['strArea'] ?? '-'}"),
                            backgroundColor: Colors.orange.withValues(alpha: 0.1),
                          ),
                        ],
                      ),
                      const Divider(height: 32),
                      
                      // 5. Instruksi Memasak
                      const Text(
                        "Instructions",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        meal['strInstructions'] ?? 'Instruksi tidak tersedia.',
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.justify,
                      ),
                      const SizedBox(height: 24),
                      
                      // 6. Tombol Source Link (Jika link tersedia di API)
                      if (meal['strSource'] != null && (meal['strSource'] as String).isNotEmpty)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            icon: const Icon(Icons.language),
                            label: const Text(
                              "Lihat Resep Asli (Web Source)",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () => _launchURL(meal['strSource']),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}