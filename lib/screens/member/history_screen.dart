import 'package:material_ui/material_ui.dart';

import '../../models/borrow_record.dart';
import '../../services/library_service.dart';
import '../../services/session.dart';
import '../../theme.dart';
import '../../utils/dates.dart';
import '../../widgets/common.dart';

enum _Filter { all, borrowing, returned }

/// ประวัติการยืม-คืนหนังสือ (ข้อ 2.2.10)
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _future = LibraryService().history(Session.current!.id);
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) => AsyncBody<List<BorrowRecord>>(
        future: _future,
        builder: (all) {
          final list = switch (_filter) {
            _Filter.all => all,
            _Filter.borrowing => all.where((r) => !r.isReturned).toList(),
            _Filter.returned => all.where((r) => r.isReturned).toList(),
          };
          return ListView(padding: const EdgeInsets.all(16), children: [
            SegmentedButton<_Filter>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: maroon,
                selectedForegroundColor: Colors.white,
                foregroundColor: maroon,
                side: const BorderSide(color: maroon),
              ),
              segments: [
                ButtonSegment(value: _Filter.all, label: Text('ทั้งหมด (${all.length})')),
                const ButtonSegment(value: _Filter.borrowing, label: Text('กำลังยืม')),
                const ButtonSegment(value: _Filter.returned, label: Text('คืนแล้ว')),
              ],
              selected: {_filter},
              onSelectionChanged: (s) => setState(() => _filter = s.first),
            ),
            const SizedBox(height: 14),
            if (list.isEmpty)
              const EmptyState(icon: Icons.history_toggle_off, message: 'ยังไม่มีประวัติในหมวดนี้'),
            for (final r in list) ...[
              _HistoryTile(record: r),
              const SizedBox(height: 10),
            ],
          ]);
        },
      );
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.record});
  final BorrowRecord record;

  @override
  Widget build(BuildContext context) {
    final r = record;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
            backgroundColor: r.isReturned ? maroonSoft : maroonTint,
            child: Icon(r.isReturned ? Icons.assignment_turned_in : Icons.menu_book, color: maroon),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.bookTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('ยืม ${thaiDate(r.borrowDate)} · กำหนดคืน ${thaiDate(r.dueDate)}',
                  style: const TextStyle(color: muteColor, fontSize: 13)),
              if (r.isReturned)
                Text('คืนเมื่อ ${thaiDate(r.returnDate)}',
                    style: const TextStyle(color: muteColor, fontSize: 13)),
              const SizedBox(height: 8),
              LoanStatusChip(record: r),
            ]),
          ),
        ]),
      ),
    );
  }
}
