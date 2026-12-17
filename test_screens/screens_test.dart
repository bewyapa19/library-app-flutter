// สร้างภาพหน้าจอทุกหน้าไว้ใน docs/screenshots
// รัน: flutter test test_screens --update-goldens
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_app/db/app_database.dart';
import 'package:library_app/main.dart';
import 'package:library_app/screens/admin/add_book_screen.dart';
import 'package:library_app/screens/admin/admin_shell.dart';
import 'package:library_app/screens/home_screen.dart';
import 'package:library_app/screens/login_screen.dart';
import 'package:library_app/screens/member/borrow_screen.dart';
import 'package:library_app/screens/member/member_shell.dart';
import 'package:library_app/screens/register_screen.dart';
import 'package:library_app/services/auth_service.dart';
import 'package:library_app/services/library_service.dart';
import 'package:library_app/services/session.dart';
import 'package:material_ui/material_ui.dart';

import '../test/helpers.dart';

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File(f).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont('IBMPlexSansThai', [
      'assets/fonts/IBMPlexSansThai-Regular.ttf',
      'assets/fonts/IBMPlexSansThai-SemiBold.ttf',
      'assets/fonts/IBMPlexSansThai-Bold.ttf',
    ]);
    final root = Platform.environment['FLUTTER_ROOT']!;
    await _loadFont('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
  });

  setUp(() {
    AppDatabase.instance = freshDatabase();
    Session.current = null;
  });
  tearDown(() => AppDatabase.instance.close());

  Future<void> shot(WidgetTester t, String name, Widget home,
      {Future<void> Function()? before, Future<void> Function()? after}) async {
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    if (before != null) await t.runAsync(before);
    await t.pumpWidget(LibraryApp(home: home));
    await settle(t);
    if (after != null) {
      await after();
      await settle(t);
    }
    debugDisableShadows = false; // ให้เงาเหมือนเครื่องจริง
    await t.pump();
    try {
      await expectLater(find.byType(LibraryApp), matchesGoldenFile('../docs/screenshots/$name.png'));
    } finally {
      debugDisableShadows = true;
    }
  }

  Future<void> asMember() async => AuthService().login('member1', 'pass1234');
  Future<void> asAdmin() async => AuthService().login('admin', 'admin1234', asAdmin: true);
  Future<void> memberWithLoans() async {
    await asMember();
    final lib = LibraryService();
    await lib.borrowBook(userId: 2, bookId: 3);
    await lib.borrowBook(userId: 2, bookId: 4, now: DateTime.now().subtract(const Duration(days: 10)));
  }

  testWidgets('01 home', (t) => shot(t, '01_home', const HomeScreen()));
  testWidgets('02 login', (t) => shot(t, '02_login', const LoginScreen()));
  testWidgets('03 login error', (t) => shot(t, '03_login_error', const LoginScreen(), after: () async {
        await t.enterText(find.byKey(const Key('field-username')), 'member1');
        await t.enterText(find.byKey(const Key('field-password')), 'wrong');
        await t.tap(find.byKey(const Key('btn-submit-login')));
      }));
  testWidgets('04 register validation', (t) => shot(t, '04_register_validation', const RegisterScreen(),
          after: () async {
        await t.enterText(find.byKey(const Key('field-username')), 'ab');
        await t.enterText(find.byKey(const Key('field-phone')), '123');
        await t.tap(find.byKey(const Key('btn-submit-register')));
      }));
  testWidgets('05 books', (t) => shot(t, '05_books', const MemberShell(), before: asMember));
  testWidgets('06 borrow available', (t) async {
    final book = (await t.runAsync(() => LibraryService().book(3)))!;
    await shot(t, '06_borrow_available', BorrowScreen(book: book), before: asMember);
  });
  testWidgets('07 borrow taken', (t) async {
    final book = (await t.runAsync(() => LibraryService().book(2)))!;
    await shot(t, '07_borrow_taken', BorrowScreen(book: book), before: asMember);
  });
  testWidgets('08 return', (t) => shot(t, '08_return', const MemberShell(initialTab: 1), before: memberWithLoans));
  testWidgets('09 history', (t) => shot(t, '09_history', const MemberShell(initialTab: 2), before: memberWithLoans));
  testWidgets('10 admin login', (t) => shot(t, '10_admin_login', const LoginScreen(asAdmin: true)));
  testWidgets('11 admin dashboard', (t) => shot(t, '11_admin_dashboard', const AdminShell(), before: () async {
        await memberWithLoans();
        await asAdmin();
      }));
  testWidgets('12 admin members', (t) => shot(t, '12_admin_members', const AdminShell(initialTab: 1), before: () async {
        await memberWithLoans();
        await asAdmin();
      }));
  testWidgets('13 admin books', (t) => shot(t, '13_admin_books', const AdminShell(initialTab: 2), before: asAdmin));
  testWidgets('14 add book', (t) => shot(t, '14_add_book', const AddBookScreen(), before: asAdmin, after: () async {
        await t.enterText(find.byKey(const Key('field-isbn')), '12345');
        await t.enterText(find.byKey(const Key('field-title')), 'มีมทั่วโลก');
        await t.tap(find.byKey(const Key('btn-save-book')));
      }));
  testWidgets('15 borrowed books', (t) => shot(t, '15_admin_borrowed', const AdminShell(initialTab: 3), before: () async {
        await memberWithLoans();
        await asAdmin();
      }));
}
