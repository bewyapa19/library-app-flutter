import '../models/user.dart';

/// ผู้ใช้ที่ล็อกอินอยู่ตอนนี้ (เก็บในหน่วยความจำ ปิดแอปแล้วต้องล็อกอินใหม่)
class Session {
  static User? current;
}
