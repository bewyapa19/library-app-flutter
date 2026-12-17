import '../db/app_database.dart';
import '../models/user.dart';
import '../utils/app_exception.dart';
import '../utils/dates.dart';
import '../utils/password.dart';
import 'session.dart';

class AuthService {
  AuthService([AppDatabase? db]) : _db = db ?? AppDatabase.instance;
  final AppDatabase _db;

  static final _usernameRe = RegExp(r'^[a-zA-Z0-9_]{4,20}$');
  static final _phoneRe = RegExp(r'^0\d{8,9}$');

  static String? validateUsername(String? v) {
    if (v == null || v.trim().isEmpty) return 'กรุณากรอกชื่อผู้ใช้';
    if (!_usernameRe.hasMatch(v.trim())) {
      return 'ใช้ได้เฉพาะ a-z, 0-9 และ _ ยาว 4–20 ตัว';
    }
    return null;
  }

  static String? validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'กรุณากรอกรหัสผ่าน';
    if (v.length < 6) return 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร';
    return null;
  }

  static String? validateFullName(String? v) {
    if (v == null || v.trim().isEmpty) return 'กรุณากรอกชื่อ-นามสกุล';
    if (v.trim().length < 3) return 'ชื่อ-นามสกุลสั้นเกินไป';
    return null;
  }

  static String? validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return 'กรุณากรอกเบอร์โทรศัพท์';
    if (!_phoneRe.hasMatch(v.trim())) {
      return 'เบอร์โทรต้องขึ้นต้นด้วย 0 และเป็นตัวเลข 9–10 หลัก';
    }
    return null;
  }

  /// สมัครสมาชิก (ข้อ 2.2.4) สมัครได้เฉพาะ role = member
  Future<User> register({
    required String username,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    final error = validateFullName(fullName) ??
        validateUsername(username) ??
        validatePhone(phone) ??
        validatePassword(password);
    if (error != null) throw AppException(error);

    final db = await _db.database;
    final name = username.trim().toLowerCase();
    final exists = await db.query('users',
        columns: ['user_id'], where: 'username = ?', whereArgs: [name], limit: 1);
    if (exists.isNotEmpty) throw const AppException('ชื่อผู้ใช้นี้ถูกใช้แล้ว');

    final id = await db.insert('users', {
      'username': name,
      'password_hash': hashPassword(password),
      'full_name': fullName.trim(),
      'phone': phone.trim(),
      'role': 'member',
      'created_at': timestamp(DateTime.now()),
    });
    final rows = await db.query('users', where: 'user_id = ?', whereArgs: [id]);
    return User.fromMap(rows.first);
  }

  /// เข้าสู่ระบบ (ข้อ 2.2.5 สมาชิก / 2.2.11 ผู้ดูแลระบบ)
  Future<User> login(String username, String password, {bool asAdmin = false}) async {
    if (username.trim().isEmpty || password.isEmpty) {
      throw const AppException('กรุณากรอกชื่อผู้ใช้และรหัสผ่าน');
    }
    final db = await _db.database;
    final rows = await db.query('users',
        where: 'username = ?', whereArgs: [username.trim().toLowerCase()], limit: 1);
    if (rows.isEmpty || !verifyPassword(password, rows.first['password_hash'] as String)) {
      throw const AppException('ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง');
    }
    final user = User.fromMap(rows.first);
    if (asAdmin && !user.isAdmin) {
      throw const AppException('บัญชีนี้ไม่มีสิทธิ์ผู้ดูแลระบบ');
    }
    if (!asAdmin && user.isAdmin) {
      throw const AppException('บัญชีผู้ดูแลระบบ กรุณาเข้าสู่ระบบที่หน้าผู้ดูแลระบบ');
    }
    Session.current = user;
    return user;
  }

  void logout() => Session.current = null;
}
