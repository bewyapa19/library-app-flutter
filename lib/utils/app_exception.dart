/// ข้อผิดพลาดที่ตั้งใจโยนให้ผู้ใช้เห็น (ข้อความภาษาไทย)
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}
