import 'package:flutter_test/flutter_test.dart';
import 'package:library_app/db/app_database.dart';
import 'package:library_app/main.dart';
import 'package:library_app/services/session.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUp(() {
    AppDatabase.instance = freshDatabase();
    Session.current = null;
  });
  tearDown(() => AppDatabase.instance.close());

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const LibraryApp());
    await settle(t);
  }

  Finder tab(String label) =>
      find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

  Future<void> login(WidgetTester t, String user, String pass, {bool admin = false}) async {
    await tapAndSettle(t, find.byKey(Key(admin ? 'btn-admin' : 'btn-login')));
    await t.enterText(find.byKey(const Key('field-username')), user);
    await t.enterText(find.byKey(const Key('field-password')), pass);
    await tapAndSettle(t, find.byKey(const Key('btn-submit-login')));
  }

  testWidgets('UI-01 หน้า Home มีปุ่มเข้าสู่ระบบ สมัครสมาชิก และผู้ดูแลระบบ', (t) async {
    await start(t);
    expect(find.text('ห้องสมุดเล่มโปรด'), findsOneWidget);
    expect(find.byKey(const Key('btn-login')), findsOneWidget);
    expect(find.byKey(const Key('btn-register')), findsOneWidget);
    expect(find.byKey(const Key('btn-admin')), findsOneWidget);
  });

  testWidgets('UI-02 ล็อกอินโดยไม่กรอกข้อมูล แสดงข้อความเตือนใต้ช่อง', (t) async {
    await start(t);
    await tapAndSettle(t, find.byKey(const Key('btn-login')));
    await tapAndSettle(t, find.byKey(const Key('btn-submit-login')));
    expect(find.text('กรุณากรอกชื่อผู้ใช้'), findsOneWidget);
    expect(find.text('กรุณากรอกรหัสผ่าน'), findsOneWidget);
  });

  testWidgets('UI-03 รหัสผ่านผิด แสดงกล่อง error', (t) async {
    await start(t);
    await login(t, 'member1', 'wrongpass');
    expect(find.byKey(const Key('error-box')), findsOneWidget);
    expect(find.text('ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง'), findsOneWidget);
  });

  testWidgets('UI-04 สมาชิกล็อกอินผ่านหน้าแอดมินไม่ได้', (t) async {
    await start(t);
    await login(t, 'member1', 'pass1234', admin: true);
    expect(find.text('บัญชีนี้ไม่มีสิทธิ์ผู้ดูแลระบบ'), findsOneWidget);
  });

  testWidgets('UI-05 สมัครสมาชิก: รหัสยืนยันไม่ตรง แล้วสมัครสำเร็จและล็อกอินได้', (t) async {
    await start(t);
    await tapAndSettle(t, find.byKey(const Key('btn-register')));
    await tapAndSettle(t, find.byKey(const Key('btn-submit-register')));
    expect(find.text('กรุณากรอกชื่อ-นามสกุล'), findsOneWidget);

    await t.enterText(find.byKey(const Key('field-fullname')), 'มานะ ตั้งใจ');
    await t.enterText(find.byKey(const Key('field-username')), 'mana01');
    await t.enterText(find.byKey(const Key('field-phone')), '0891234567');
    await t.enterText(find.byKey(const Key('field-password')), 'secret99');
    await t.enterText(find.byKey(const Key('field-confirm')), 'secret00');
    await tapAndSettle(t, find.byKey(const Key('btn-submit-register')));
    expect(find.text('รหัสผ่านทั้งสองช่องไม่ตรงกัน'), findsOneWidget);

    await t.enterText(find.byKey(const Key('field-confirm')), 'secret99');
    await tapAndSettle(t, find.byKey(const Key('btn-submit-register')));
    expect(find.text('เข้าสู่ระบบสมาชิก'), findsOneWidget);

    await t.enterText(find.byKey(const Key('field-username')), 'mana01');
    await t.enterText(find.byKey(const Key('field-password')), 'secret99');
    await tapAndSettle(t, find.byKey(const Key('btn-submit-login')));
    expect(find.text('สวัสดี, มานะ ตั้งใจ'), findsOneWidget);
  });

  testWidgets('UI-06 รายการหนังสือแสดงครบพร้อมสถานะ และค้นหาได้', (t) async {
    await start(t);
    await login(t, 'member1', 'pass1234');
    expect(find.text('ทั้งหมด 5 เล่ม · ว่าง 4 เล่ม'), findsOneWidget);
    expect(find.text('ถูกยืม'), findsOneWidget);
    await t.enterText(find.byKey(const Key('field-search')), 'python');
    await settle(t);
    expect(find.text('ทั้งหมด 1 เล่ม · ว่าง 1 เล่ม'), findsOneWidget);
    expect(find.text('Python เบื้องต้น'), findsOneWidget);
  });

  testWidgets('UI-07 หนังสือที่ถูกยืมแล้ว: ปุ่มยืมถูกปิดและมีข้อความแจ้ง', (t) async {
    await start(t);
    await login(t, 'member1', 'pass1234');
    await tapAndSettle(t, find.text('ไดโนเสาร์ครองโลก'));
    expect(find.textContaining('ถูกยืมไปแล้ว'), findsOneWidget);
    expect(find.byKey(const Key('btn-confirm-borrow')), findsNothing);
    final btn = t.widget<FilledButton>(find.widgetWithText(FilledButton, 'ยืมไม่ได้'));
    expect(btn.onPressed, isNull);
  });

  testWidgets('UI-08 ยืม → คืน → ดูประวัติ ครบวงจร', (t) async {
    await start(t);
    await login(t, 'member1', 'pass1234');

    await tapAndSettle(t, find.text('Python เบื้องต้น'));
    await tapAndSettle(t, find.byKey(const Key('btn-confirm-borrow')));
    expect(find.textContaining('สำเร็จ'), findsOneWidget);
    expect(find.text('ถูกยืม'), findsNWidgets(2)); // ไดโนเสาร์ + Python

    await tapAndSettle(t, tab('คืนหนังสือ'));
    expect(find.textContaining('กำลังยืมอยู่ 1 เล่ม'), findsOneWidget);
    await tapAndSettle(t, find.widgetWithText(FilledButton, 'คืนหนังสือ'));
    await tapAndSettle(t, find.byKey(const Key('btn-dialog-confirm')));
    expect(find.textContaining('ไม่มีหนังสือที่ต้องคืน'), findsOneWidget);

    await tapAndSettle(t, tab('ประวัติ'));
    expect(find.text('ทั้งหมด (3)'), findsOneWidget);
    expect(find.text('คืนแล้ว'), findsNWidgets(4)); // ปุ่มกรอง 1 + ป้าย 3
  });

  testWidgets('UI-09 แอดมิน: ภาพรวม สมาชิก และหนังสือที่ถูกยืม', (t) async {
    await start(t);
    await login(t, 'admin', 'admin1234', admin: true);
    expect(find.text('5 เล่ม'), findsOneWidget);

    await tapAndSettle(t, tab('สมาชิก'));
    expect(find.text('สมาชิกทั้งหมด 2 คน'), findsOneWidget);
    expect(find.text('สมชาย ใจดี'), findsOneWidget);

    await tapAndSettle(t, tab('ถูกยืม'));
    expect(find.text('ไดโนเสาร์ครองโลก'), findsOneWidget);
    expect(find.text('สมหญิง รักอ่าน (@member2)'), findsOneWidget);
  });

  testWidgets('UI-10 แอดมินเพิ่มหนังสือ: ISBN ผิด / ซ้ำ แล้วบันทึกสำเร็จ', (t) async {
    await start(t);
    await login(t, 'admin', 'admin1234', admin: true);
    await tapAndSettle(t, tab('หนังสือ'));
    await tapAndSettle(t, find.byKey(const Key('btn-add-book')));

    await tapAndSettle(t, find.byKey(const Key('btn-save-book')));
    expect(find.text('กรุณากรอก ISBN'), findsOneWidget);

    await t.enterText(find.byKey(const Key('field-isbn')), '9786160000011');
    await t.enterText(find.byKey(const Key('field-title')), 'มีมทั่วโลก');
    await t.enterText(find.byKey(const Key('field-author')), 'ขำ ขัน');
    await tapAndSettle(t, find.byKey(const Key('btn-save-book')));
    expect(find.text('ISBN นี้มีอยู่ในระบบแล้ว'), findsOneWidget);

    await t.enterText(find.byKey(const Key('field-isbn')), '9786160000066');
    await tapAndSettle(t, find.byKey(const Key('btn-save-book')));
    expect(find.text('หนังสือในระบบ 6 เล่ม'), findsOneWidget);
    expect(find.text('มีมทั่วโลก'), findsOneWidget);
  });

  testWidgets('UI-11 ออกจากระบบกลับหน้า Home', (t) async {
    await start(t);
    await login(t, 'member1', 'pass1234');
    await tapAndSettle(t, find.byKey(const Key('btn-logout')));
    await tapAndSettle(t, find.byKey(const Key('btn-dialog-confirm')));
    expect(find.byKey(const Key('btn-login')), findsOneWidget);
    expect(Session.current, isNull);
  });
}
