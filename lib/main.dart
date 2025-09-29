import 'package:flutter/material.dart';

import 'editor/pages/editor_page.dart';
import 'home/models/image_gallery.dart';
import 'home/pages/home_page.dart';

// Fungsi utama untuk menjalankan aplikasi
void main() {
  runApp(const MyApp()); // Memulai aplikasi dengan widget MyApp
}

// Membuat kelas MyApp sebagai widget utama aplikasi (StatelessWidget)
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    // Mengembalikan MaterialApp sebagai struktur utama aplikasi
    return MaterialApp(
      title: 'Gallery App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // Halaman awal saat aplikasi dibuka
      initialRoute: HomePage.routeName,
      // Fungsi untuk menghasilkan rute berdasarkan nama
      onGenerateRoute: (settings) {
        switch (settings.name) {
          // Jika rute adalah HomePage
          case HomePage.routeName:
            return MaterialPageRoute(builder: (_) => HomePage());
          // Jika rute adalah EditorPage
          case EditorPage.routeName:
            final args = settings.arguments as ImageGallery;
            // Buat halaman EditorPage dengan data gambar
            return MaterialPageRoute(
              builder: (_) => EditorPage(
                image: args,
              ),
            );
           // Jika rute tidak dikenali, kembali ke HomePage
          default:
            return MaterialPageRoute(builder: (_) => HomePage());
        }
      },
    );
  }
}
