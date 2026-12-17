import 'package:flutter_test/flutter_test.dart';
import 'package:library_app/db/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// ฐานข้อมูลใหม่ในหน่วยความจำ (สร้างตาราง + ข้อมูลตัวอย่างทุกครั้ง)
AppDatabase freshDatabase() {
  sqfliteFfiInit();
  return AppDatabase(factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath);
}

/// รอให้งานฐานข้อมูล (async จริง) เสร็จ แล้ววาดหน้าจอใหม่
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

Future<void> tapAndSettle(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await settle(tester);
}
