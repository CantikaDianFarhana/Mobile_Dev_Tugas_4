import 'package:flutter/material.dart';

import 'editor/pages/editor_page.dart';
import 'home/models/image_gallery.dart';
import 'home/pages/home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gallery App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: HomePage.routeName,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case HomePage.routeName:
            return MaterialPageRoute(builder: (_) => HomePage());
          case EditorPage.routeName:
            final args = settings.arguments as ImageGallery;
            return MaterialPageRoute(
              builder: (_) => EditorPage(
                image: args,
              ),
            );
          default:
            return MaterialPageRoute(builder: (_) => HomePage());
        }
      },
    );
  }
}
