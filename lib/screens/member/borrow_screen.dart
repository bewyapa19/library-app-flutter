import 'package:material_ui/material_ui.dart';

import '../../models/book.dart';
import '../../services/library_service.dart';
import '../../services/session.dart';
import '../../theme.dart';
import '../../utils/app_exception.dart';
import '../../utils/dates.dart';
import '../../widgets/common.dart';

/// หน้าการยืมหนังสือ (ข้อ 2.2.8)
class BorrowScreen extends StatefulWidget {
  const BorrowScreen({super.key, required this.book});
  final Book book;

  @override
  State<BorrowScreen> createState() => _BorrowScreenState();
}

class _BorrowScreenState extends State<BorrowScreen> {
  bool _loading = false;

  Future<void> _borrow() async {
    final user = Session.current;
    if (user == null) return;
    setState(() => _loading = true);
    try {
      await LibraryService().borrowBook(userId: user.id, bookId: widget.book.id);
      if (!mounted) return;
      final due = DateTime.now().add(const Duration(days: LibraryService.loanDays));
      showSuccess(context, 'ยืม "${widget.book.title}" สำเร็จ กำหนดคืน ${thaiDateOf(due)}');
      Navigator.pop(context, true);
    } on AppException catch (e) {
      if (!mounted) return;
      showError(context, e.message);
      setState(() => _loading = false);
    }
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 96, child: Text(label, style: const TextStyle(color: muteColor))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final b = widget.book;
    final today = DateTime.now();
    final due = today.add(const Duration(days: LibraryService.loanDays));
    return Scaffold(
      appBar: AppBar(title: const Text('ยืมหนังสือ')),
      body: ListView(children: [
        Container(
          color: maroon,
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Row(children: [
            BookCover(book: b, width: 88, height: 120),
            const SizedBox(width: 18),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(b.title,
                    style: const TextStyle(
                        fontSize: 22, height: 1.25, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 6),
                Text(b.author, style: const TextStyle(color: maroonTint, fontSize: 15)),
              ]),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              const SizedBox(width: 96, child: Text('สถานะ', style: TextStyle(color: muteColor))),
              BookStatusChip(available: b.isAvailable),
            ]),
            _row('หมวดหมู่', b.category),
            _row('ISBN', b.isbn),
            const Divider(height: 28),
            if (b.isAvailable) ...[
              Card(
                color: maroonSoft,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    _row('วันที่ยืม', thaiDateOf(today)),
                    _row('กำหนดคืน', '${thaiDateOf(due)} (${LibraryService.loanDays} วัน)'),
                  ]),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                key: const Key('btn-confirm-borrow'),
                onPressed: _loading ? null : _borrow,
                icon: const Icon(Icons.bookmark_add),
                label: const Text('ยืนยันการยืม'),
              ),
            ] else ...[
              const ErrorBox('หนังสือเล่มนี้ถูกยืมไปแล้ว ยังยืมไม่ได้จนกว่าผู้ยืมจะนำมาคืน'),
              const SizedBox(height: 20),
              const FilledButton(onPressed: null, child: Text('ยืมไม่ได้')),
            ],
          ]),
        ),
      ]),
    );
  }
}
