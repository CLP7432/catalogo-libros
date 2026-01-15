import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

const baseUrl = "http://192.168.100.74"; // tu servidor local

class ApiService {
  static Future<List<Book>> listBooks() async {
    final url = Uri.parse("$baseUrl/list_books.php");
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = json.decode(res.body) as List;
      return data.map((e) => Book.fromJson(e)).toList();
    }
    throw Exception("Error listBooks: ${res.statusCode}");
  }

  static Future<bool> createBook({
    required String title,
    required String author,
    required int year,
    required String description,
    required String imagePath,
  }) async {
    final url = Uri.parse("$baseUrl/create_book.php");
    final req = http.MultipartRequest('POST', url)
      ..fields['title'] = title
      ..fields['author'] = author
      ..fields['year'] = year.toString()
      ..fields['description'] = description
      ..files.add(await http.MultipartFile.fromPath('image', imagePath));
    final res = await req.send();
    return res.statusCode == 200;
  }

  static Future<List<Book>> searchByTitle(String title) async {
    final url = Uri.parse("$baseUrl/search_books.php");
    final res = await http.post(url, body: {'title': title});
    if (res.statusCode == 200) {
      final data = json.decode(res.body) as List;
      return data.map((e) => Book.fromJson(e)).toList();
    }
    throw Exception("Error searchByTitle: ${res.statusCode}");
  }
}
