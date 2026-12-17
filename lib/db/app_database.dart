import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../utils/dates.dart';
import '../utils/password.dart';

/// ฐานข้อมูล SQLite ในเครื่อง: 3 ตาราง users / books / borrows (ข้อ 2.1.3)
class AppDatabase {
  AppDatabase({this.factory, this.path});

  static AppDatabase instance = AppDatabase();

  static const fileName = 'library.db';
  static const version = 1;

  /// ใส่ได้ตอนเทสต์ (เช่น ฐานข้อมูลในหน่วยความจำ)
  final DatabaseFactory? factory;
  final String? path;
  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final f = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await f.getDatabasesPath(), fileName);
    return f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: version,
        // SQLite ปิด foreign key ไว้เป็นค่าเริ่มต้น ต้องเปิดเองทุกครั้งที่เชื่อมต่อ
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          await createSchema(db);
          await seed(db, DateTime.now());
        },
      ),
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  static Future<void> createSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE users (
        user_id       INTEGER PRIMARY KEY AUTOINCREMENT,
        username      TEXT    NOT NULL UNIQUE,
        password_hash TEXT    NOT NULL,
        full_name     TEXT    NOT NULL,
        phone         TEXT,
        role          TEXT    NOT NULL DEFAULT 'member'
                              CHECK (role IN ('member', 'admin')),
        created_at    TEXT    NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE books (
        book_id  INTEGER PRIMARY KEY AUTOINCREMENT,
        isbn     TEXT    NOT NULL UNIQUE,
        title    TEXT    NOT NULL,
        author   TEXT    NOT NULL,
        category TEXT,
        status   TEXT    NOT NULL DEFAULT 'available'
                         CHECK (status IN ('available', 'borrowed'))
      )''');
    await db.execute('''
      CREATE TABLE borrows (
        borrow_id   INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id     INTEGER NOT NULL REFERENCES users (user_id),
        book_id     INTEGER NOT NULL REFERENCES books (book_id),
        borrow_date TEXT    NOT NULL,
        due_date    TEXT    NOT NULL,
        return_date TEXT,
        status      TEXT    NOT NULL DEFAULT 'borrowing'
                            CHECK (status IN ('borrowing', 'returned'))
      )''');
    // กันหนังสือเล่มเดียวถูกยืมซ้อนกันตั้งแต่ระดับฐานข้อมูล
    await db.execute(
        "CREATE UNIQUE INDEX ux_borrows_active_book ON borrows (book_id) WHERE status = 'borrowing'");
    await db.execute('CREATE INDEX ix_borrows_user ON borrows (user_id)');
  }

  /// ข้อมูลตัวอย่างอย่างน้อย 3 แถวต่อตาราง (ข้อ 2.1.4)
  static Future<void> seed(DatabaseExecutor db, DateTime now) async {
    final today = dateOnly(now);
    String day(int offset) => ymd(today.add(Duration(days: offset)));

    final users = [
      ('admin', 'admin1234', 'ผู้ดูแลระบบ ห้องสมุด', '0800000000', 'admin'),
      ('member1', 'pass1234', 'สมชาย ใจดี', '0811111111', 'member'),
      ('member2', 'pass1234', 'สมหญิง รักอ่าน', '0822222222', 'member'),
    ];
    for (final u in users) {
      await db.insert('users', {
        'username': u.$1,
        'password_hash': hashPassword(u.$2),
        'full_name': u.$3,
        'phone': u.$4,
        'role': u.$5,
        'created_at': timestamp(now),
      });
    }

    final books = [
      ('9786160000011', 'Harry Potter กับศิลาอาถรรพ์', 'J.K. Rowling', 'นิยาย', 'available'),
      ('9786160000028', 'ไดโนเสาร์ครองโลก', 'ภูผา ศิลาจารึก', 'วิทยาศาสตร์', 'borrowed'),
      ('9786160000035', 'Python เบื้องต้น', 'กิตติ โค้ดดี', 'คอมพิวเตอร์', 'available'),
      ('9786160000042', 'ประวัติศาสตร์โลกฉบับย่อ', 'อรุณ ย้อนอดีต', 'ประวัติศาสตร์', 'available'),
      ('9786160000059', 'Flutter สำหรับมือใหม่', 'นภา แอปเก่ง', 'คอมพิวเตอร์', 'available'),
    ];
    for (final b in books) {
      await db.insert('books', {
        'isbn': b.$1,
        'title': b.$2,
        'author': b.$3,
        'category': b.$4,
        'status': b.$5,
      });
    }

    // member1 ยืม Harry Potter (คืนแล้ว), member2 ยืมไดโนเสาร์ (ยังไม่คืน),
    // member1 ยืม Python (คืนแล้ว)
    final borrows = [
      (2, 1, day(-20), day(-13), day(-15), 'returned'),
      (3, 2, day(-3), day(4), null, 'borrowing'),
      (2, 3, day(-10), day(-3), day(-4), 'returned'),
    ];
    for (final r in borrows) {
      await db.insert('borrows', {
        'user_id': r.$1,
        'book_id': r.$2,
        'borrow_date': r.$3,
        'due_date': r.$4,
        'return_date': r.$5,
        'status': r.$6,
      });
    }
  }
}
