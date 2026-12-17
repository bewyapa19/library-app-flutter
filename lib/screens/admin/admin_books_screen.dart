import 'package:material_ui/material_ui.dart';

import '../../models/book.dart';
import '../../services/library_service.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'add_book_screen.dart';

class AdminBooksScreen extends StatefulWidget {
  const AdminBooksScreen({super.key});

  @override
  State<AdminBooksScreen> createState() => _AdminBooksScreenState();
}

class _AdminBooksScreenState extends State<AdminBooksScreen> {
  late Future<List<Book>> _future = LibraryService().books();

  Future<void> _add() async {
    final added = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => const AddBookScreen()));
    if (added == true) setState(() { _future = LibraryService().books(); });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: AsyncBody<List<Book>>(
          future: _future,
          builder: (books) => ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: books.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) => i == 0
                ? Text('หนังสือในระบบ ${books.length} เล่ม', style: const TextStyle(color: muteColor))
                : BookCard(book: books[i - 1]),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          key: const Key('btn-add-book'),
          onPressed: _add,
          icon: const Icon(Icons.add),
          label: const Text('เพิ่มหนังสือ'),
        ),
      );
}
