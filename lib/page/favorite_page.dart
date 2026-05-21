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
    _favoriteBox = Hive.box<MealModel>('favorites');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Makanan Favorit"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: ValueListenableBuilder(
        valueListenable: _favoriteBox.listenable(),
        builder: (context, Box<MealModel> box, _) {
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
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    box.delete(meal.idMeal);
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${meal.strMeal} dihapus dari favorit"),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
                onTap: () {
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