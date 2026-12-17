const _thaiMonths = [
  'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
  'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
];

/// วันที่แบบ yyyy-MM-dd สำหรับเก็บลงฐานข้อมูล (เรียงลำดับได้ถูกต้อง)
String ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// วันเวลาปัจจุบันสำหรับ created_at
String timestamp(DateTime d) =>
    '${ymd(d)} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}:${d.second.toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// แสดงผลแบบไทย เช่น 17 ธ.ค. 2569
String thaiDate(String? value) {
  if (value == null || value.isEmpty) return '-';
  final d = DateTime.parse(value);
  return '${d.day} ${_thaiMonths[d.month - 1]} ${d.year + 543}';
}

String thaiDateOf(DateTime d) => thaiDate(ymd(d));
