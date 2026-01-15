import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/book.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _q = TextEditingController();
  List<Book> _results = [];
  bool _loading = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final term = _q.text.trim();
    if (term.isEmpty) {
      setState(() => _results = []);
      return;
    }
    setState(() => _loading = true);
    try {
      final data = await ApiService.searchByTitle(term);
      setState(() => _results = data);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Buscar libros")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _q,
              decoration: InputDecoration(
                labelText: "Título",
                suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _search),
              ),
              onSubmitted: (_) => _search(),
            ),
            const SizedBox(height: 12),
            if (_loading) const LinearProgressIndicator(),
            Expanded(
              child: _results.isEmpty
                  ? const Center(child: Text("Sin resultados"))
                  : ListView.builder(
                itemCount: _results.length,
                itemBuilder: (_, i) {
                  final b = _results[i];
                  final imgUrl = "http://192.168.100.74/uploads/${b.image}";
                  return Card(
                    child: ListTile(
                      leading: Image.network(imgUrl, width: 60, height: 60, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.book)),
                      title: Text(b.title),
                      subtitle: Text("${b.author} • ${b.year}"),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
