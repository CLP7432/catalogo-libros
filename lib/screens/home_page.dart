import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/book.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Book>> futureBooks;

  @override
  void initState() {
    super.initState();
    futureBooks = ApiService.listBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Catálogo de Libros"),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () => Navigator.pushNamed(context, '/search')),
          IconButton(icon: const Icon(Icons.add), onPressed: () => Navigator.pushNamed(context, '/new')),
        ],
      ),
      body: FutureBuilder<List<Book>>(
        future: futureBooks,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text("Error: ${snap.error}"));
          }
          final books = snap.data ?? [];
          if (books.isEmpty) return const Center(child: Text("Sin libros aún"));

          return ListView.builder(
            itemCount: books.length,
            itemBuilder: (_, i) {
              final b = books[i];
              final imgUrl = "http://192.168.100.74/uploads/${b.image}";
              return Card(
                child: ListTile(
                  leading: Image.network(imgUrl, width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.book)),
                  title: Text(b.title),
                  subtitle: Text("${b.author} • ${b.year}"),
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(b.title),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.network(imgUrl, height: 160, fit: BoxFit.cover),
                          const SizedBox(height: 12),
                          Text(b.description),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
