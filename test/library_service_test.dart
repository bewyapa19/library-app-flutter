import 'package:flutter_test/flutter_test.dart';
import 'package:library_app/db/app_database.dart';
import 'package:library_app/services/auth_service.dart';
import 'package:library_app/services/library_service.dart';
import 'package:library_app/services/session.dart';
import 'package:library_app/utils/app_exception.dart';
import 'package:library_app/utils/dates.dart';
import 'package:library_app/utils/password.dart';

import 'helpers.dart';

Matcher throwsApp(String message) =>
    throwsA(isA<AppException>().having((e) => e.message, 'message', contains(message)));

void main() {
  late AppDatabase db;
  late AuthService auth;
  late LibraryService lib;

  setUp(() {
    db = freshDatabase();
    auth = AuthService(db);
    lib = LibraryService(db);
    Session.current = null;
  });
  tearDown(() => db.close());

  group('2.1 ฐานข้อมูลและข้อมูลตัวอย่าง', () {
    test('มี 3 ตาราง และข้อมูลตัวอย่างอย่างน้อยตารางละ 3 แถว', () async {
      final d = await db.database;
      for (final t in ['users', 'books', 'borrows']) {
        final n = (await d.rawQuery('SELECT COUNT(*) AS n FROM $t')).first['n'] as int;
        expect(n, greaterThanOrEqualTo(3), reason: t);
      }
    });

    test('foreign key ทำงาน: ยืมด้วย user_id ที่ไม่มีอยู่จริงไม่ได้', () async {
      final d = await db.database;
      expect(
        () => d.insert('borrows', {
          'user_id': 999, 'book_id': 1, 'borrow_date': '2026-01-01',
          'due_date': '2026-01-08', 'status': 'returned',
        }),
        throwsA(anything),
      );
    });

    test('unique index กันหนังสือเล่มเดียวมีรายการ "กำลังยืม" ซ้อนกัน', () async {
      final d = await db.database;
      // เล่ม 2 ถูก member2 ยืมอยู่แล้วในข้อมูลตัวอย่าง
      expect(
        () => d.insert('borrows', {
          'user_id': 2, 'book_id': 2, 'borrow_date': '2026-01-01',
          'due_date': '2026-01-08', 'status': 'borrowing',
        }),
        throwsA(anything),
      );
    });

    test('รหัสผ่านไม่ถูกเก็บเป็นข้อความธรรมดา', () async {
      final d = await db.database;
      final hash = (await d.query('users', where: "username = 'member1'")).first['password_hash'] as String;
      expect(hash, isNot(contains('pass1234')));
      expect(verifyPassword('pass1234', hash), isTrue);
      expect(verifyPassword('wrong', hash), isFalse);
    });
  });

  group('สมัครสมาชิกและเข้าสู่ระบบ', () {
    test('สมาชิกล็อกอินได้ และ Session ถูกตั้งค่า', () async {
      final u = await auth.login('member1', 'pass1234');
      expect(u.fullName, 'สมชาย ใจดี');
      expect(Session.current?.id, u.id);
    });

    test('รหัสผ่านผิด', () async {
      await expectLater(auth.login('member1', 'nope'), throwsApp('ไม่ถูกต้อง'));
      expect(Session.current, isNull);
    });

    test('ช่องว่าง', () async {
      await expectLater(auth.login('', ''), throwsApp('กรุณากรอก'));
    });

    test('แอดมินล็อกอินผ่านหน้าแอดมินได้ แต่ผ่านหน้าสมาชิกไม่ได้', () async {
      expect((await auth.login('admin', 'admin1234', asAdmin: true)).isAdmin, isTrue);
      await expectLater(auth.login('admin', 'admin1234'), throwsApp('ผู้ดูแลระบบ'));
    });

    test('สมาชิกเข้าหน้าแอดมินไม่ได้', () async {
      await expectLater(auth.login('member1', 'pass1234', asAdmin: true), throwsApp('ไม่มีสิทธิ์'));
    });

    test('สมัครสมาชิกแล้วล็อกอินได้ทันที', () async {
      final u = await auth.register(
          username: 'Newbie_01', password: 'secret99', fullName: 'มานะ ตั้งใจ', phone: '0899999999');
      expect(u.username, 'newbie_01');
      expect(u.isAdmin, isFalse);
      expect((await auth.login('newbie_01', 'secret99')).id, u.id);
    });

    test('ชื่อผู้ใช้ซ้ำ', () async {
      await expectLater(
          auth.register(username: 'MEMBER1', password: 'secret99', fullName: 'ซ้ำ ซ้ำ', phone: '0899999999'),
          throwsApp('ถูกใช้แล้ว'));
    });

    test('ข้อมูลไม่ครบ/ไม่ถูกรูปแบบ', () async {
      await expectLater(
          auth.register(username: 'ab', password: 'secret99', fullName: 'มานะ ตั้งใจ', phone: '0899999999'),
          throwsApp('4–20'));
      await expectLater(
          auth.register(username: 'abcd', password: '123', fullName: 'มานะ ตั้งใจ', phone: '0899999999'),
          throwsApp('6 ตัว'));
      await expectLater(
          auth.register(username: 'abcd', password: 'secret99', fullName: '', phone: '0899999999'),
          throwsApp('ชื่อ-นามสกุล'));
      await expectLater(
          auth.register(username: 'abcd', password: 'secret99', fullName: 'มานะ ตั้งใจ', phone: '12345'),
          throwsApp('เบอร์โทร'));
    });
  });

  group('หนังสือ', () {
    test('แสดงรายการทั้งหมดพร้อมสถานะ', () async {
      final books = await lib.books();
      expect(books, hasLength(5));
      expect(books.firstWhere((b) => b.title == 'ไดโนเสาร์ครองโลก').isAvailable, isFalse);
      expect(books.firstWhere((b) => b.title == 'Python เบื้องต้น').isAvailable, isTrue);
    });

    test('ค้นหาจากชื่อ ผู้แต่ง และ ISBN', () async {
      expect((await lib.books(query: 'python')).single.title, 'Python เบื้องต้น');
      expect((await lib.books(query: 'Rowling')).single.title, contains('Harry Potter'));
      expect((await lib.books(query: '0000028')).single.title, 'ไดโนเสาร์ครองโลก');
      expect(await lib.books(query: 'ไม่มีแน่นอน'), isEmpty);
    });

    test('แอดมินเพิ่มหนังสือ ISBN มีขีดได้ และหนังสือใหม่สถานะว่าง', () async {
      final id = await lib.addBook(
          isbn: '978-616-000-006-6', title: 'มีมทั่วโลก', author: 'ขำ ขัน', category: 'อื่นๆ');
      final b = await lib.book(id);
      expect(b!.isbn, '9786160000066');
      expect(b.isAvailable, isTrue);
    });

    test('เพิ่มหนังสือ: ISBN ซ้ำ / ผิดรูปแบบ / ช่องว่าง', () async {
      await expectLater(
          lib.addBook(isbn: '9786160000011', title: 'x', author: 'y', category: 'อื่นๆ'),
          throwsApp('มีอยู่ในระบบแล้ว'));
      await expectLater(
          lib.addBook(isbn: '12AB', title: 'x', author: 'y', category: 'อื่นๆ'), throwsApp('10 หรือ 13'));
      await expectLater(
          lib.addBook(isbn: '1234567890', title: ' ', author: 'y', category: 'อื่นๆ'), throwsApp('ชื่อหนังสือ'));
    });
  });

  group('ยืม-คืน', () {
    final day = DateTime(2026, 12, 17);

    test('ยืมหนังสือว่าง: สร้างรายการ กำหนดคืน 7 วัน และหนังสือเปลี่ยนเป็นถูกยืม', () async {
      final id = await lib.borrowBook(userId: 2, bookId: 3, now: day);
      final loans = await lib.activeLoans(2);
      final r = loans.singleWhere((x) => x.id == id);
      expect(r.borrowDate, '2026-12-17');
      expect(r.dueDate, '2026-12-24');
      expect((await lib.book(3))!.isAvailable, isFalse);
    });

    test('ยืมหนังสือที่ถูกยืมไปแล้วไม่ได้ (เคสทดสอบ 2.3.2)', () async {
      await expectLater(lib.borrowBook(userId: 2, bookId: 2), throwsApp('ถูกยืมไปแล้ว'));
    });

    test('ยืมหนังสือที่ไม่มีอยู่จริงไม่ได้', () async {
      await expectLater(lib.borrowBook(userId: 2, bookId: 999), throwsApp('ไม่พบ'));
    });

    test('ยืมได้ไม่เกิน 3 เล่มพร้อมกัน', () async {
      final extra = await lib.addBook(isbn: '1111111111', title: 'เล่มที่ 4', author: 'a', category: 'อื่นๆ');
      for (final id in [1, 3, 4]) {
        await lib.borrowBook(userId: 2, bookId: id);
      }
      await expectLater(lib.borrowBook(userId: 2, bookId: extra), throwsApp('สูงสุด'));
      expect((await lib.book(extra))!.isAvailable, isTrue, reason: 'transaction ต้อง rollback');
    });

    test('คืนหนังสือ: บันทึกวันคืน และหนังสือกลับมาว่าง', () async {
      final id = await lib.borrowBook(userId: 2, bookId: 3, now: day);
      await lib.returnBook(userId: 2, borrowId: id, now: day.add(const Duration(days: 2)));
      final h = (await lib.history(2)).firstWhere((x) => x.id == id);
      expect(h.isReturned, isTrue);
      expect(h.returnDate, '2026-12-19');
      expect((await lib.book(3))!.isAvailable, isTrue);
      expect(await lib.activeLoans(2), isEmpty);
    });

    test('คืนรายการของคนอื่น หรือคืนซ้ำ ไม่ได้', () async {
      // borrow_id 2 คือ member2 (user 3) ยืมไดโนเสาร์
      await expectLater(lib.returnBook(userId: 2, borrowId: 2), throwsApp('ไม่พบรายการ'));
      await lib.returnBook(userId: 3, borrowId: 2);
      await expectLater(lib.returnBook(userId: 3, borrowId: 2), throwsApp('คืนหนังสือไปแล้ว'));
    });

    test('ประวัติเรียงจากใหม่ไปเก่า และเห็นเฉพาะของตัวเอง', () async {
      final h = await lib.history(2);
      expect(h, hasLength(2));
      expect(h.every((r) => r.userId == 2), isTrue);
      expect(h.first.borrowDate.compareTo(h.last.borrowDate), greaterThan(0));
    });

    test('คำนวณวันเกินกำหนด', () async {
      final id = await lib.borrowBook(userId: 2, bookId: 3, now: day);
      final r = (await lib.activeLoans(2)).singleWhere((x) => x.id == id);
      expect(r.daysOverdue(DateTime(2026, 12, 24)), 0);
      expect(r.daysOverdue(DateTime(2026, 12, 27)), 3);
    });
  });

  group('ผู้ดูแลระบบ', () {
    test('ข้อมูลสมาชิก (ไม่รวมแอดมิน) พร้อมจำนวนการยืม', () async {
      final m = await lib.members();
      expect(m.map((x) => x.user.username), ['member1', 'member2']);
      expect(m[0].totalLoans, 2);
      expect(m[0].activeLoans, 0);
      expect(m[1].activeLoans, 1);
    });

    test('หนังสือที่ถูกยืมอยู่พร้อมชื่อผู้ยืม', () async {
      final loans = await lib.allActiveLoans();
      expect(loans.single.bookTitle, 'ไดโนเสาร์ครองโลก');
      expect(loans.single.borrowerName, 'สมหญิง รักอ่าน');
    });

    test('สถิติภาพรวม', () async {
      final s = await lib.stats();
      expect([s.books, s.available, s.borrowed, s.members, s.overdue], [5, 4, 1, 2, 0]);
      final later = await lib.stats(now: dateOnly(DateTime.now()).add(const Duration(days: 30)));
      expect(later.overdue, 1);
    });
  });
}
