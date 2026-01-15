import 'package:flutter/material.dart';
import 'screens/home_page.dart';
import 'screens/new_book_page.dart';
import 'screens/search_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catálogo de Libros',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: const HomePage(),
      routes: {
        '/new': (_) => const NewBookPage(),
        '/search': (_) => const SearchPage(),
      },
    );
  }
}
