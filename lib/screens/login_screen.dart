import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../utils/app_exception.dart';
import '../widgets/common.dart';
import 'admin/admin_shell.dart';
import 'member/member_shell.dart';
import 'register_screen.dart';

/// เข้าสู่ระบบสมาชิก (2.2.5) / ผู้ดูแลระบบ (2.2.11)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.asAdmin = false});
  final bool asAdmin;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = await AuthService()
          .login(_username.text, _password.text, asAdmin: widget.asAdmin);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
            builder: (_) => user.isAdmin ? const AdminShell() : const MemberShell()),
        (_) => false,
      );
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = widget.asAdmin;
    return Scaffold(
      appBar: AppBar(title: Text(admin ? 'เข้าสู่ระบบผู้ดูแลระบบ' : 'เข้าสู่ระบบสมาชิก')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(24), children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: maroonTint,
              child: Icon(admin ? Icons.admin_panel_settings : Icons.person,
                  size: 44, color: maroon),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            admin ? 'จัดการสมาชิกและหนังสือในห้องสมุด' : 'ยินดีต้อนรับกลับมา',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 24),
          TextFormField(
            key: const Key('field-username'),
            controller: _username,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
                labelText: 'ชื่อผู้ใช้', prefixIcon: Icon(Icons.person_outline)),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'กรุณากรอกชื่อผู้ใช้' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const Key('field-password'),
            controller: _password,
            obscureText: _obscure,
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'รหัสผ่าน',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _obscure ? 'แสดงรหัสผ่าน' : 'ซ่อนรหัสผ่าน',
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: (v) => (v == null || v.isEmpty) ? 'กรุณากรอกรหัสผ่าน' : null,
          ),
          if (_error != null) ...[const SizedBox(height: 16), ErrorBox(_error!)],
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('btn-submit-login'),
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(
                    width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                : const Text('เข้าสู่ระบบ'),
          ),
          if (!admin) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
              child: const Text('ยังไม่มีบัญชี? สมัครสมาชิก'),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            admin ? 'บัญชีทดลอง: admin / admin1234' : 'บัญชีทดลอง: member1 / pass1234',
            textAlign: TextAlign.center,
            style: const TextStyle(color: muteColor, fontSize: 13),
          ),
        ]),
      ),
    );
  }
}
