import 'package:material_ui/material_ui.dart';

import '../../models/borrow_record.dart';
import '../../services/library_service.dart';
import '../../services/session.dart';
import '../../theme.dart';
import '../../utils/app_exception.dart';
import '../../utils/dates.dart';
import '../../widgets/common.dart';

/// หน้าการคืนหนังสือ (ข้อ 2.2.9)
class ReturnScreen extends StatefulWidget {
  const ReturnScreen({super.key});

  @override
  State<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends State<ReturnScreen> {
  late Future<List<BorrowRecord>> _future = _load();

  Future<List<BorrowRecord>> _load() => LibraryService().activeLoans(Session.current!.id);

  Future<void> _return(BorrowRecord r) async {
    final ok = await confirmDialog(context,
        title: 'คืนหนังสือ',
        message: 'ยืนยันการคืน "${r.bookTitle}" ใช่ไหม?',
        confirmLabel: 'คืนหนังสือ');
    if (!ok || !mounted) return;
    try {
      await LibraryService().returnBook(userId: Session.current!.id, borrowId: r.id);
      if (!mounted) return;
      showSuccess(context, 'คืน "${r.bookTitle}" เรียบร้อย');
    } on AppException catch (e) {
      if (mounted) showError(context, e.message);
    }
    setState(() { _future = _load(); });
  }

  @override
  Widget build(BuildContext context) => AsyncBody<List<BorrowRecord>>(
        future: _future,
        builder: (loans) {
          if (loans.isEmpty) {
            return const EmptyState(
                icon: Icons.task_alt, message: 'ไม่มีหนังสือที่ต้องคืน\nไปเลือกยืมเล่มใหม่ได้ที่แท็บหนังสือ');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: loans.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              if (i == 0) {
                return Text(
                    'กำลังยืมอยู่ ${loans.length} เล่ม (ยืมได้สูงสุด ${LibraryService.maxActiveLoans} เล่ม)',
                    style: const TextStyle(color: muteColor));
              }
              final r = loans[i - 1];
              final late = r.isOverdue();
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Text(r.bookTitle,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                      LoanStatusChip(record: r),
                    ]),
                    Text(r.bookAuthor, style: const TextStyle(color: muteColor)),
                    const SizedBox(height: 8),
                    Text('ยืมเมื่อ ${thaiDate(r.borrowDate)}'),
                    Text('กำหนดคืน ${thaiDate(r.dueDate)}',
                        style: TextStyle(
                            color: late ? maroon : inkColor,
                            fontWeight: late ? FontWeight.w700 : FontWeight.w400)),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: Key('btn-return-${r.id}'),
                      onPressed: () => _return(r),
                      icon: const Icon(Icons.assignment_return),
                      label: const Text('คืนหนังสือ'),
                    ),
                  ]),
                ),
              );
            },
          );
        },
      );
}
