import 'package:material_ui/material_ui.dart';

import '../../services/session.dart';
import '../home_screen.dart';
import '../logout.dart';
import 'admin_books_screen.dart';
import 'borrowed_books_screen.dart';
import 'dashboard_screen.dart';
import 'members_screen.dart';

/// โครงหน้าผู้ดูแลระบบ
class AdminShell extends StatefulWidget {
  const AdminShell({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  late int _tab = widget.initialTab;

  static const _titles = ['ภาพรวมห้องสมุด', 'ข้อมูลสมาชิก', 'จัดการหนังสือ', 'หนังสือที่ถูกยืม'];

  @override
  Widget build(BuildContext context) {
    final user = Session.current;
    if (user == null || !user.isAdmin) return const HomeScreen();
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tab]),
        actions: [
          IconButton(
            key: const Key('btn-logout'),
            tooltip: 'ออกจากระบบ',
            icon: const Icon(Icons.logout),
            onPressed: () => confirmLogout(context),
          ),
        ],
      ),
      body: switch (_tab) {
        0 => DashboardScreen(onOpenTab: (i) => setState(() => _tab = i)),
        1 => const MembersScreen(),
        2 => const AdminBooksScreen(),
        _ => const BorrowedBooksScreen(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'ภาพรวม'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'สมาชิก'),
          NavigationDestination(icon: Icon(Icons.library_books_outlined), selectedIcon: Icon(Icons.library_books), label: 'หนังสือ'),
          NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'ถูกยืม'),
        ],
      ),
    );
  }
}
