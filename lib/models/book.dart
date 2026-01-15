class Book {
  final int id;
  final String title;
  final String author;
  final int year;
  final String description;
  final String image;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.year,
    required this.description,
    required this.image,
  });

  factory Book.fromJson(Map<String, dynamic> j) => Book(
    id: int.parse(j['id'].toString()),
    title: j['title'] ?? '',
    author: j['author'] ?? '',
    year: int.parse(j['year'].toString()),
    description: j['description'] ?? '',
    image: j['image'] ?? '',
  );
}
