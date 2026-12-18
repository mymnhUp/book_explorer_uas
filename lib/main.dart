import 'package:flutter/material.dart';
import 'pages/main_page.dart';
import 'services/favorites_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Muat daftar favorit yang tersimpan sebelum aplikasi tampil.
  await FavoritesService.instance.load();

  runApp(const BookExplorerApp());
}

class BookExplorerApp extends StatelessWidget {
  const BookExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Book Explorer',

      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
        ),

        scaffoldBackgroundColor:
        const Color(0xFFF7F9FC),
      ),

      home: const MainPage(),
    );
  }
}
