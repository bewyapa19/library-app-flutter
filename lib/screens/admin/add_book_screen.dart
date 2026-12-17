import 'package:material_ui/material_ui.dart';

import '../../services/library_service.dart';
import '../../utils/app_exception.dart';
import '../../widgets/common.dart';

/// การเพิ่มรายการหนังสือ (ข้อ 2.2.13)
class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _form = GlobalKey<FormState>();
  final _isbn = TextEditingController();
  final _title = TextEditingController();
  final _author = TextEditingController();
  String _category = LibraryService.categories.first;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_isbn, _title, _author]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await LibraryService().addBook(
          isbn: _isbn.text, title: _title.text, author: _author.text, category: _category);
      if (!mounted) return;
      showSuccess(context, 'เพิ่ม "${_title.text.trim()}" เข้าห้องสมุดแล้ว');
      Navigator.pop(context, true);
    } on AppException catch (e) {
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('เพิ่มรายการหนังสือ')),
        body: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.all(24), children: [
            TextFormField(
              key: const Key('field-isbn'),
              controller: _isbn,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                  labelText: 'ISBN', helperText: 'ตัวเลข 10 หรือ 13 หลัก', prefixIcon: Icon(Icons.qr_code)),
              validator: LibraryService.validateIsbn,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('field-title'),
              controller: _title,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'ชื่อหนังสือ', prefixIcon: Icon(Icons.title)),
              validator: (v) => LibraryService.validateRequired(v, 'ชื่อหนังสือ'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('field-author'),
              controller: _author,
              decoration: const InputDecoration(labelText: 'ผู้แต่ง', prefixIcon: Icon(Icons.edit_outlined)),
              validator: (v) => LibraryService.validateRequired(v, 'ชื่อผู้แต่ง'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'หมวดหมู่', prefixIcon: Icon(Icons.category_outlined)),
              items: [
                for (final c in LibraryService.categories) DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            if (_error != null) ...[const SizedBox(height: 16), ErrorBox(_error!)],
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('btn-save-book'),
              onPressed: _loading ? null : _save,
              icon: const Icon(Icons.save),
              label: const Text('บันทึกหนังสือ'),
            ),
          ]),
        ),
      );
}
