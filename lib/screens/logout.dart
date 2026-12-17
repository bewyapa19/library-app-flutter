import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'home_screen.dart';

Future<void> confirmLogout(BuildContext context) async {
  final ok = await confirmDialog(context,
      title: 'ออกจากระบบ', message: 'ต้องการออกจากระบบใช่ไหม?', confirmLabel: 'ออกจากระบบ');
  if (!ok || !context.mounted) return;
  AuthService().logout();
  Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
}
