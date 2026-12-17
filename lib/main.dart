import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'screens/home_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Android/iOS ใช้ sqflite ปกติ ส่วนเดสก์ท็อป (ไว้ทดสอบบนคอม) ใช้ sqflite_ffi
  if (!kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
    sqfliteFfiInit();
    sqflite.databaseFactory = databaseFactoryFfi;
  }
  runApp(const LibraryApp());
}

class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key, this.home});

  /// ให้เทสต์เปิดหน้าที่ต้องการได้โดยตรง
  final Widget? home;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'ห้องสมุดเล่มโปรด',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: home ?? const HomeScreen(),
      );
}
