class Book {
  const Book({
    required this.id,
    required this.isbn,
    required this.title,
    required this.author,
    required this.category,
    required this.status,
  });

  final int id;
  final String isbn;
  final String title;
  final String author;
  final String category;
  final String status; // available | borrowed

  bool get isAvailable => status == 'available';

  factory Book.fromMap(Map<String, Object?> m) => Book(
        id: m['book_id'] as int,
        isbn: m['isbn'] as String,
        title: m['title'] as String,
        author: m['author'] as String,
        category: (m['category'] as String?) ?? 'อื่นๆ',
        status: m['status'] as String,
      );
}
