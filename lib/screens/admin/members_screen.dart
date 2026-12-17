import 'package:material_ui/material_ui.dart';

import '../../models/user.dart';
import '../../services/library_service.dart';
import '../../theme.dart';
import '../../utils/dates.dart';
import '../../widgets/common.dart';

/// แสดงข้อมูลสมาชิก (ข้อ 2.2.12)
class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) => AsyncBody<List<MemberSummary>>(
        future: LibraryService().members(),
        builder: (members) {
          if (members.isEmpty) {
            return const EmptyState(icon: Icons.person_off, message: 'ยังไม่มีสมาชิก');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: members.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              if (i == 0) {
                return Text('สมาชิกทั้งหมด ${members.length} คน',
                    style: const TextStyle(color: muteColor));
              }
              final m = members[i - 1];
              final u = m.user;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: maroon,
                      child: Text(u.fullName.characters.first,
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(u.fullName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        Text('@${u.username} · ${u.phone}', style: const TextStyle(color: muteColor)),
                        Text('สมัครเมื่อ ${thaiDate(u.createdAt.substring(0, 10))}',
                            style: const TextStyle(color: muteColor, fontSize: 13)),
                      ]),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('${m.activeLoans}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: maroon)),
                      const Text('กำลังยืม', style: TextStyle(fontSize: 12, color: muteColor)),
                      Text('รวม ${m.totalLoans} ครั้ง', style: const TextStyle(fontSize: 12, color: muteColor)),
                    ]),
                  ]),
                ),
              );
            },
          );
        },
      );
}
