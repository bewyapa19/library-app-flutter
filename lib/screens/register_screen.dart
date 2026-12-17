import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../utils/app_exception.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

/// สมัครสมาชิก (ข้อ 2.2.4)
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_fullName, _username, _phone, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService().register(
        username: _username.text,
        password: _password.text,
        fullName: _fullName.text,
        phone: _phone.text,
      );
      if (!mounted) return;
      showSuccess(context, 'สมัครสมาชิกสำเร็จ เข้าสู่ระบบได้เลย');
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('สมัครสมาชิก')),
        body: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.all(24), children: [
            TextFormField(
              key: const Key('field-fullname'),
              controller: _fullName,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                  labelText: 'ชื่อ-นามสกุล', prefixIcon: Icon(Icons.badge_outlined)),
              validator: AuthService.validateFullName,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('field-username'),
              controller: _username,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'ชื่อผู้ใช้',
                helperText: 'a-z, 0-9 และ _ ยาว 4–20 ตัว',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: AuthService.validateUsername,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('field-phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              decoration: const InputDecoration(
                  labelText: 'เบอร์โทรศัพท์', prefixIcon: Icon(Icons.phone_outlined)),
              validator: AuthService.validatePhone,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('field-password'),
              controller: _password,
              obscureText: true,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                  labelText: 'รหัสผ่าน', prefixIcon: Icon(Icons.lock_outline)),
              validator: AuthService.validatePassword,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('field-confirm'),
              controller: _confirm,
              obscureText: true,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                  labelText: 'ยืนยันรหัสผ่าน', prefixIcon: Icon(Icons.lock_reset)),
              validator: (v) {
                if (v == null || v.isEmpty) return 'กรุณายืนยันรหัสผ่าน';
                if (v != _password.text) return 'รหัสผ่านทั้งสองช่องไม่ตรงกัน';
                return null;
              },
            ),
            if (_error != null) ...[const SizedBox(height: 16), ErrorBox(_error!)],
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('btn-submit-register'),
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(
                      width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : const Text('สมัครสมาชิก'),
            ),
          ]),
        ),
      );
}
