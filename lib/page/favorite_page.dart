import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../model/meal_model.dart';
import 'detail_page.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  late Box<MealModel> _favoriteBox;

  @override
  void initState() {
    super.initState();
    // Membuka box 'favorites' yang sudah diinisialisasi di main.dart
    _favoriteBox = Hive.box<MealModel>('favorites');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Makanan Favorit"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, // Menghilangkan tombol back karena ini bagian dari BottomNavBar
      ),
      body: ValueListenableBuilder(
        valueListenable: _favoriteBox.listenable(),
        builder: (context, Box<MealModel> box, _) {
          // Menangani kondisi jika database favorit masih kosong
          if (box.values.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 72, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "Belum ada makanan favorit.",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Mengonversi data dari Box Hive menjadi List biasa
          final favoriteMeals = box.values.toList();

          return ListView.builder(
            itemCount: favoriteMeals.length,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemBuilder: (context, index) {
              final meal = favoriteMeals[index];

              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    meal.strMealThumb,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image, size: 60),
                  ),
                ),
                title: Text(
                  meal.strMeal,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(meal.strArea ?? "Unknown Country"),
                // Fitur hapus favorit (Soal No. 4)
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    // Menghapus item dari Hive berdasarkan unique key-nya (idMeal)
                    box.delete(meal.idMeal);
                    
                    // Menampilkan feedback snackbar
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${meal.strMeal} dihapus dari favorit"),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
                onTap: () {
                  // Berpindah ke Halaman Detail resep ketika item ditekan
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailPage(idMeal: meal.idMeal),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}