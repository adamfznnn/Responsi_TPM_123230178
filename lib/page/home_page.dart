import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'detail_page.dart';
import 'favorite_page.dart';
import 'login_page.dart';
import '../service/api_service.dart';
import '../model/meal_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  String _username = "";
  int _currentIndex = 0;
  late TabController _tabController;
  final Box<MealModel> _favoriteBox = Hive.box<MealModel>('favorites');

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _tabController = TabController(length: 3, vsync: this);
  }

  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? "User";
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('username');
    await prefs.setBool('isLoggedIn', false);

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildFoodTabBody(),
      const FavoritePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Food App"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () async {
              final confirm = await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Logout"),
                  content: const Text(
                    "yakin ingin logout?",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text("ga yakin"),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text("yakin"),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                _logout();
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: pages[_currentIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.fastfood),
            label: 'Food',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorite',
          ),
        ],
      ),
    );
  }

  Widget _buildFoodTabBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.blueAccent,
                  Colors.lightBlue.shade300,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Halo $_username",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Makan Wak!",
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        TabBar(
          controller: _tabController,
          labelColor: Colors.blueAccent,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blueAccent,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: "Beef"),
            Tab(text: "Chicken"),
            Tab(text: "Pork"),
          ],
        ),

        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildMealList("Beef"),
              _buildMealList("Chicken"),
              _buildMealList("Pork"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMealList(String category) {
    return FutureBuilder<List<dynamic>>(
      future: ApiService.getMealsByCategory(category),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text("Terjadi kesalahan: ${snapshot.error}"),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text("Tidak ada makanan tersedia."),
          );
        }

        final meals = snapshot.data!;

        return ListView.builder(
          itemCount: meals.length,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemBuilder: (context, index) {
            final meal = meals[index];

            return MealItemTile(
              idMeal: meal['idMeal'],
              strMeal: meal['strMeal'],
              strMealThumb: meal['strMealThumb'],
              favoriteBox: _favoriteBox,
            );
          },
        );
      },
    );
  }
}

class MealItemTile extends StatelessWidget {
  final String idMeal;
  final String strMeal;
  final String strMealThumb;
  final Box<MealModel> favoriteBox;

  const MealItemTile({
    super.key,
    required this.idMeal,
    required this.strMeal,
    required this.strMealThumb,
    required this.favoriteBox,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: ApiService.getMealDetail(idMeal),
      builder: (context, snapshot) {
        String country = "Loading...";

        if (snapshot.hasData) {
          country = snapshot.data!['strArea'] ?? "Unknown";
        }

        return ValueListenableBuilder(
          valueListenable: favoriteBox.listenable(),
          builder: (context, Box<MealModel> box, _) {
            final isFavorited = box.containsKey(idMeal);

            return Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    strMealThumb,
                    width: 65,
                    height: 65,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image, size: 60),
                  ),
                ),
                title: Text(
                  strMeal,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(country),
                ),
                trailing: IconButton(
                  icon: Icon(
                    isFavorited
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color:
                        isFavorited ? Colors.red : Colors.grey,
                  ),
                  onPressed: () {
                    if (isFavorited) {
                      box.delete(idMeal);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "$strMeal dihapus dari favorit",
                          ),
                        ),
                      );
                    } else {
                      final favMeal = MealModel(
                        idMeal: idMeal,
                        strMeal: strMeal,
                        strMealThumb: strMealThumb,
                        strArea: country,
                      );

                      box.put(idMeal, favMeal);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "$strMeal ditambahkan ke favorit",
                          ),
                        ),
                      );
                    }
                  },
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          DetailPage(idMeal: idMeal),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}