import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// หน้าหลักของโปรแกรม (ข้อ 2.2.3)
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: Column(children: [
        Expanded(
          flex: 11,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(28, top + 24, 28, 28),
            decoration: const BoxDecoration(
              color: maroon,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(Icons.auto_stories, size: 64, color: Colors.white),
                ),
                const SizedBox(height: 24),
                const Text('ห้องสมุดเล่มโปรด',
                    style: TextStyle(fontSize: 34, height: 1.15, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 8),
                const Text('ค้นหา ยืม และคืนหนังสือได้จากมือถือ\nเช็กได้ทันทีว่าเล่มไหนว่าง',
                    style: TextStyle(fontSize: 16, height: 1.5, color: Color(0xFFF6DADF))),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 9,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
              child: Column(children: [
                FilledButton.icon(
                  key: const Key('btn-login'),
                  icon: const Icon(Icons.login),
                  label: const Text('เข้าสู่ระบบสมาชิก'),
                  onPressed: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('btn-register'),
                  icon: const Icon(Icons.person_add_alt),
                  label: const Text('สมัครสมาชิก'),
                  onPressed: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                ),
                const Spacer(),
                TextButton.icon(
                  key: const Key('btn-admin'),
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  label: const Text('สำหรับผู้ดูแลระบบ'),
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LoginScreen(asAdmin: true))),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
