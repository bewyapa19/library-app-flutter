import 'package:material_ui/material_ui.dart';

import '../../models/borrow_record.dart';
import '../../services/library_service.dart';
import '../../theme.dart';
import '../../utils/dates.dart';
import '../../widgets/common.dart';

/// แสดงรายการหนังสือที่ถูกยืม (ข้อ 2.2.14)
class BorrowedBooksScreen extends StatelessWidget {
  const BorrowedBooksScreen({super.key});

  @override
  Widget build(BuildContext context) => AsyncBody<List<BorrowRecord>>(
        future: LibraryService().allActiveLoans(),
        builder: (loans) {
          if (loans.isEmpty) {
            return const EmptyState(icon: Icons.bookmark_border, message: 'ตอนนี้ไม่มีหนังสือที่ถูกยืม');
          }
          final late = loans.where((r) => r.isOverdue()).length;
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: loans.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              if (i == 0) {
                return Text('ถูกยืมอยู่ ${loans.length} เล่ม · เกินกำหนด $late รายการ',
                    style: const TextStyle(color: muteColor));
              }
              final r = loans[i - 1];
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
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.person, size: 18, color: maroon),
                      const SizedBox(width: 6),
                      Expanded(child: Text('${r.borrowerName} (@${r.borrowerUsername})')),
                    ]),
                    const SizedBox(height: 4),
                    Text('ยืม ${thaiDate(r.borrowDate)} · กำหนดคืน ${thaiDate(r.dueDate)}',
                        style: const TextStyle(color: muteColor, fontSize: 13)),
                  ]),
                ),
              );
            },
          );
        },
      );
}
