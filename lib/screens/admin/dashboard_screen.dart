import 'package:material_ui/material_ui.dart';

import '../../services/library_service.dart';
import '../../services/session.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onOpenTab});
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) => AsyncBody<LibraryStats>(
        future: LibraryService().stats(),
        builder: (s) => ListView(padding: const EdgeInsets.all(16), children: [
          Text('สวัสดี, ${Session.current?.fullName ?? ''}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const Text('สรุปสถานะห้องสมุดวันนี้', style: TextStyle(color: muteColor)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: maroon, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('หนังสือทั้งหมด', style: TextStyle(color: maroonTint)),
                  Text('${s.books} เล่ม',
                      style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: s.books == 0 ? 0 : s.borrowed / s.books,
                      minHeight: 8,
                      color: Colors.white,
                      backgroundColor: Colors.white24,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('ถูกยืม ${s.borrowed} · ว่าง ${s.available}',
                      style: const TextStyle(color: maroonTint)),
                ]),
              ),
              const Icon(Icons.auto_stories, color: Colors.white54, size: 64),
            ]),
          ),
          const SizedBox(height: 12),
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            // ความสูงคงที่ ไม่ผูกกับความกว้างจอ (เดิมใช้ childAspectRatio แล้วล้นบนจอแคบ)
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 132,
            ),
            children: [
              _Stat('สมาชิก', '${s.members}', 'คน', Icons.people, () => onOpenTab(1)),
              _Stat('ถูกยืมอยู่', '${s.borrowed}', 'เล่ม', Icons.bookmark, () => onOpenTab(3)),
              _Stat('ว่างให้ยืม', '${s.available}', 'เล่ม', Icons.check_circle_outline, () => onOpenTab(2)),
              _Stat('เกินกำหนดคืน', '${s.overdue}', 'รายการ', Icons.warning_amber, () => onOpenTab(3),
                  alert: s.overdue > 0),
            ],
          ),
        ]),
      );
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.unit, this.icon, this.onTap, {this.alert = false});
  final String label, value, unit;
  final IconData icon;
  final VoidCallback onTap;
  final bool alert;

  @override
  Widget build(BuildContext context) => Card(
        color: alert ? maroonTint : Colors.white,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, color: maroon),
              const Spacer(),
              Text.rich(TextSpan(children: [
                TextSpan(text: value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: maroon)),
                TextSpan(text: ' $unit', style: const TextStyle(color: muteColor)),
              ])),
              Text(label, style: const TextStyle(color: muteColor)),
            ]),
          ),
        ),
      );
}
