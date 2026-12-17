import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/book.dart';
import '../models/borrow_record.dart';
import '../models/user.dart';
import '../utils/app_exception.dart';
import '../utils/dates.dart';

class LibraryStats {
  const LibraryStats({
    required this.books,
    required this.available,
    required this.borrowed,
    required this.members,
    required this.overdue,
  });
  final int books, available, borrowed, members, overdue;
}

class LibraryService {
  LibraryService([AppDatabase? db]) : _db = db ?? AppDatabase.instance;
  final AppDatabase _db;

  static const loanDays = 7;
  static const maxActiveLoans = 3;
  static const categories = ['นิยาย', 'วิทยาศาสตร์', 'คอมพิวเตอร์', 'ประวัติศาสตร์', 'อื่นๆ'];

  static const _loanSql = '''
    SELECT br.*, b.title, b.author, u.full_name, u.username
    FROM borrows br
    JOIN books b ON b.book_id = br.book_id
    JOIN users u ON u.user_id = br.user_id''';

  // ---------- หนังสือ ----------

  /// รายการหนังสือทั้งหมด พร้อมค้นหา (ข้อ 2.2.6, 2.2.7)
  Future<List<Book>> books({String query = ''}) async {
    final db = await _db.database;
    final q = query.trim();
    final rows = await db.query(
      'books',
      where: q.isEmpty ? null : 'title LIKE ? OR author LIKE ? OR isbn LIKE ?',
      whereArgs: q.isEmpty ? null : ['%$q%', '%$q%', '%$q%'],
      orderBy: 'title COLLATE NOCASE',
    );
    return rows.map(Book.fromMap).toList();
  }

  Future<Book?> book(int id) async {
    final db = await _db.database;
    final rows = await db.query('books', where: 'book_id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Book.fromMap(rows.first);
  }

  static String? validateIsbn(String? v) {
    if (v == null || v.trim().isEmpty) return 'กรุณากรอก ISBN';
    final digits = v.replaceAll(RegExp(r'[-\s]'), '');
    if (!RegExp(r'^\d{10}(\d{3})?$').hasMatch(digits)) {
      return 'ISBN ต้องเป็นตัวเลข 10 หรือ 13 หลัก';
    }
    return null;
  }

  static String? validateRequired(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? 'กรุณากรอก$label' : null;

  /// เพิ่มรายการหนังสือ (ข้อ 2.2.13)
  Future<int> addBook({
    required String isbn,
    required String title,
    required String author,
    required String category,
  }) async {
    final error = validateIsbn(isbn) ??
        validateRequired(title, 'ชื่อหนังสือ') ??
        validateRequired(author, 'ชื่อผู้แต่ง');
    if (error != null) throw AppException(error);

    final db = await _db.database;
    final normalized = isbn.replaceAll(RegExp(r'[-\s]'), '');
    final dup = await db.query('books',
        columns: ['book_id'], where: 'isbn = ?', whereArgs: [normalized], limit: 1);
    if (dup.isNotEmpty) throw const AppException('ISBN นี้มีอยู่ในระบบแล้ว');

    return db.insert('books', {
      'isbn': normalized,
      'title': title.trim(),
      'author': author.trim(),
      'category': category,
      'status': 'available',
    });
  }

  // ---------- ยืม / คืน ----------

  /// ยืมหนังสือ (ข้อ 2.2.8) บันทึก borrows + เปลี่ยนสถานะหนังสือใน transaction เดียว
  Future<int> borrowBook({required int userId, required int bookId, DateTime? now}) async {
    final db = await _db.database;
    final today = dateOnly(now ?? DateTime.now());
    return db.transaction((txn) async {
      final rows = await txn.query('books',
          columns: ['status'], where: 'book_id = ?', whereArgs: [bookId], limit: 1);
      if (rows.isEmpty) throw const AppException('ไม่พบหนังสือเล่มนี้');
      if (rows.first['status'] != 'available') {
        throw const AppException('หนังสือเล่มนี้ถูกยืมไปแล้ว');
      }
      final active = Sqflite.firstIntValue(await txn.rawQuery(
              "SELECT COUNT(*) FROM borrows WHERE user_id = ? AND status = 'borrowing'",
              [userId])) ??
          0;
      if (active >= maxActiveLoans) {
        throw const AppException(
            'ยืมได้สูงสุดคนละ $maxActiveLoans เล่ม กรุณาคืนเล่มเดิมก่อน');
      }
      final id = await txn.insert('borrows', {
        'user_id': userId,
        'book_id': bookId,
        'borrow_date': ymd(today),
        'due_date': ymd(today.add(const Duration(days: loanDays))),
        'return_date': null,
        'status': 'borrowing',
      });
      await txn.update('books', {'status': 'borrowed'},
          where: 'book_id = ?', whereArgs: [bookId]);
      return id;
    });
  }

  /// คืนหนังสือ (ข้อ 2.2.9) คืนได้เฉพาะรายการของตัวเองที่ยังไม่คืน
  Future<void> returnBook({required int userId, required int borrowId, DateTime? now}) async {
    final db = await _db.database;
    final today = dateOnly(now ?? DateTime.now());
    await db.transaction((txn) async {
      final rows = await txn.query('borrows',
          where: 'borrow_id = ? AND user_id = ?', whereArgs: [borrowId, userId], limit: 1);
      if (rows.isEmpty) throw const AppException('ไม่พบรายการยืมนี้');
      if (rows.first['status'] == 'returned') {
        throw const AppException('รายการนี้คืนหนังสือไปแล้ว');
      }
      await txn.update('borrows', {'return_date': ymd(today), 'status': 'returned'},
          where: 'borrow_id = ?', whereArgs: [borrowId]);
      // ถ้าลืมบรรทัดนี้ หนังสือจะค้างสถานะ "ถูกยืม" ตลอดไป (Logic Error)
      await txn.update('books', {'status': 'available'},
          where: 'book_id = ?', whereArgs: [rows.first['book_id']]);
    });
  }

  Future<List<BorrowRecord>> _loans(String where, List<Object?> args, String orderBy) async {
    final db = await _db.database;
    final rows = await db.rawQuery('$_loanSql WHERE $where ORDER BY $orderBy', args);
    return rows.map(BorrowRecord.fromMap).toList();
  }

  /// หนังสือที่สมาชิกยังไม่คืน (หน้าคืนหนังสือ)
  Future<List<BorrowRecord>> activeLoans(int userId) => _loans(
      "br.user_id = ? AND br.status = 'borrowing'", [userId], 'br.due_date, br.borrow_id');

  /// ประวัติการยืม-คืนของสมาชิก (ข้อ 2.2.10) ใหม่สุดอยู่บน
  Future<List<BorrowRecord>> history(int userId) =>
      _loans('br.user_id = ?', [userId], 'br.borrow_date DESC, br.borrow_id DESC');

  /// หนังสือที่ถูกยืมอยู่ทั้งหมด (ข้อ 2.2.14)
  Future<List<BorrowRecord>> allActiveLoans() =>
      _loans("br.status = 'borrowing'", [], 'br.due_date, br.borrow_id');

  // ---------- ผู้ดูแลระบบ ----------

  /// ข้อมูลสมาชิก (ข้อ 2.2.12)
  Future<List<MemberSummary>> members() async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT u.*,
        (SELECT COUNT(*) FROM borrows br WHERE br.user_id = u.user_id AND br.status = 'borrowing') AS active_loans,
        (SELECT COUNT(*) FROM borrows br WHERE br.user_id = u.user_id) AS total_loans
      FROM users u
      WHERE u.role = 'member'
      ORDER BY u.user_id''');
    return rows.map(MemberSummary.fromMap).toList();
  }

  Future<LibraryStats> stats({DateTime? now}) async {
    final db = await _db.database;
    final today = ymd(dateOnly(now ?? DateTime.now()));
    Future<int> count(String sql, [List<Object?> args = const []]) async =>
        Sqflite.firstIntValue(await db.rawQuery(sql, args)) ?? 0;
    return LibraryStats(
      books: await count('SELECT COUNT(*) FROM books'),
      available: await count("SELECT COUNT(*) FROM books WHERE status = 'available'"),
      borrowed: await count("SELECT COUNT(*) FROM books WHERE status = 'borrowed'"),
      members: await count("SELECT COUNT(*) FROM users WHERE role = 'member'"),
      overdue: await count(
          "SELECT COUNT(*) FROM borrows WHERE status = 'borrowing' AND due_date < ?", [today]),
    );
  }
}
