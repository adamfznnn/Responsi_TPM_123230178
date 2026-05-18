import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'model/meal_model.dart';
import 'page/login_page.dart';
import 'page/home_page.dart';

void main() async {
  // 1. Memastikan seluruh binding widget Flutter telah siap sebelum menjalankan kode async
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Inisialisasi Hive untuk penyimpanan lokal data di device
  await Hive.initFlutter();
  
  // 3. Registrasi Adapter yang telah digenerate (dari file meal_model.g.dart)
  Hive.registerAdapter(MealModelAdapter());
  
  // 4. Membuka Box Hive khusus untuk menampung data makanan favorit
  await Hive.openBox<MealModel>('favorites');

  // 5. Cek status session login user dari SharedPreferences
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  // 6. Jalankan aplikasi dengan membawa status login
  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Responsi Mobile IF-A',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 2,
        ),
      ),
      // LOGIKA NAVIGASI AWAL: 
      // Jika status 'isLoggedIn' bernilai true, user otomatis langsung ke HomePage.
      // Jika false, user diwajibkan melewati LoginPage terlebih dahulu.
      home: isLoggedIn ? const HomePage() : const LoginPage(),
    );
  }
}