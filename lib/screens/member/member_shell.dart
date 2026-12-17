import 'package:material_ui/material_ui.dart';

import '../../services/session.dart';
import '../../theme.dart';
import '../home_screen.dart';
import '../logout.dart';
import 'book_list_screen.dart';
import 'history_screen.dart';
import 'return_screen.dart';

/// โครงหน้าของสมาชิก: แท็บ หนังสือ / คืนหนังสือ / ประวัติ
class MemberShell extends StatefulWidget {
  const MemberShell({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  State<MemberShell> createState() => _MemberShellState();
}

class _MemberShellState extends State<MemberShell> {
  late int _tab = widget.initialTab;

  static const _titles = ['รายการหนังสือ', 'คืนหนังสือ', 'ประวัติการยืม-คืน'];

  @override
  Widget build(BuildContext context) {
    final user = Session.current;
    if (user == null) return const HomeScreen();
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_titles[_tab]),
          Text('สวัสดี, ${user.fullName}',
              style: const TextStyle(fontSize: 13, color: maroonTint, fontWeight: FontWeight.w400)),
        ]),
        actions: [
          IconButton(
            key: const Key('btn-logout'),
            tooltip: 'ออกจากระบบ',
            icon: const Icon(Icons.logout),
            onPressed: () => confirmLogout(context),
          ),
        ],
      ),
      // สร้างหน้าใหม่ทุกครั้งที่สลับแท็บ ข้อมูลจึงสดเสมอ
      body: switch (_tab) {
        0 => const BookListScreen(),
        1 => const ReturnScreen(),
        _ => const HistoryScreen(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.library_books_outlined), selectedIcon: Icon(Icons.library_books), label: 'หนังสือ'),
          NavigationDestination(icon: Icon(Icons.assignment_return_outlined), selectedIcon: Icon(Icons.assignment_return), label: 'คืนหนังสือ'),
          NavigationDestination(icon: Icon(Icons.history), label: 'ประวัติ'),
        ],
      ),
    );
  }
}
