import '../utils/dates.dart';

/// แถวในตาราง borrows พร้อมข้อมูลหนังสือและผู้ยืม (JOIN)
class BorrowRecord {
  const BorrowRecord({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.borrowDate,
    required this.dueDate,
    required this.returnDate,
    required this.status,
    required this.bookTitle,
    required this.bookAuthor,
    required this.borrowerName,
    required this.borrowerUsername,
  });

  final int id;
  final int userId;
  final int bookId;
  final String borrowDate;
  final String dueDate;
  final String? returnDate;
  final String status; // borrowing | returned
  final String bookTitle;
  final String bookAuthor;
  final String borrowerName;
  final String borrowerUsername;

  bool get isReturned => status == 'returned';

  /// จำนวนวันที่เลยกำหนดคืน (0 = ยังไม่เลย)
  int daysOverdue([DateTime? today]) {
    if (isReturned) return 0;
    final t = dateOnly(today ?? DateTime.now());
    final diff = t.difference(DateTime.parse(dueDate)).inDays;
    return diff > 0 ? diff : 0;
  }

  bool isOverdue([DateTime? today]) => daysOverdue(today) > 0;

  factory BorrowRecord.fromMap(Map<String, Object?> m) => BorrowRecord(
        id: m['borrow_id'] as int,
        userId: m['user_id'] as int,
        bookId: m['book_id'] as int,
        borrowDate: m['borrow_date'] as String,
        dueDate: m['due_date'] as String,
        returnDate: m['return_date'] as String?,
        status: m['status'] as String,
        bookTitle: m['title'] as String,
        bookAuthor: m['author'] as String,
        borrowerName: m['full_name'] as String,
        borrowerUsername: m['username'] as String,
      );
}
