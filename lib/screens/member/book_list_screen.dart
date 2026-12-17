import 'package:material_ui/material_ui.dart';

import '../../models/book.dart';
import '../../services/library_service.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'borrow_screen.dart';

/// แสดงรายการหนังสือทั้งหมด + สถานะ (ข้อ 2.2.6, 2.2.7)
class BookListScreen extends StatefulWidget {
  const BookListScreen({super.key});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  final _search = TextEditingController();
  late Future<List<Book>> _future = _load();

  Future<List<Book>> _load() => LibraryService().books(query: _search.text);

  void _reload() => setState(() { _future = _load(); });

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(Book book) async {
    final changed = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => BorrowScreen(book: book)));
    if (changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            key: const Key('field-search'),
            controller: _search,
            onChanged: (_) => _reload(),
            decoration: InputDecoration(
              hintText: 'ค้นหาชื่อหนังสือ ผู้แต่ง หรือ ISBN',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'ล้างคำค้น',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _search.clear();
                        _reload();
                      }),
            ),
          ),
        ),
        Expanded(
          child: AsyncBody<List<Book>>(
            future: _future,
            builder: (books) {
              if (books.isEmpty) {
                return const EmptyState(icon: Icons.search_off, message: 'ไม่พบหนังสือที่ค้นหา');
              }
              final free = books.where((b) => b.isAvailable).length;
              return RefreshIndicator(
                color: maroon,
                onRefresh: () async => _reload(),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: books.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => i == 0
                      ? Text('ทั้งหมด ${books.length} เล่ม · ว่าง $free เล่ม',
                          style: const TextStyle(color: muteColor))
                      : BookCard(book: books[i - 1], onTap: () => _open(books[i - 1])),
                ),
              );
            },
          ),
        ),
      ]);
}
