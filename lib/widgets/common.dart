import 'package:material_ui/material_ui.dart';

import '../models/book.dart';
import '../models/borrow_record.dart';
import '../theme.dart';

/// ป้ายสถานะ "ว่าง / ถูกยืม" (ข้อ 2.2.7)
class BookStatusChip extends StatelessWidget {
  const BookStatusChip({super.key, required this.available});
  final bool available;

  @override
  Widget build(BuildContext context) => _Pill(
        label: available ? 'ว่าง' : 'ถูกยืม',
        icon: available ? Icons.check_circle_outline : Icons.lock_clock,
        filled: !available,
      );
}

class LoanStatusChip extends StatelessWidget {
  const LoanStatusChip({super.key, required this.record});
  final BorrowRecord record;

  @override
  Widget build(BuildContext context) {
    if (record.isReturned) {
      return const _Pill(label: 'คืนแล้ว', icon: Icons.done_all, filled: false, muted: true);
    }
    final late = record.daysOverdue();
    if (late > 0) {
      return _Pill(label: 'เกินกำหนด $late วัน', icon: Icons.warning_amber, filled: true, dark: true);
    }
    return const _Pill(label: 'กำลังยืม', icon: Icons.schedule, filled: true);
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.icon,
    required this.filled,
    this.muted = false,
    this.dark = false,
  });
  final String label;
  final IconData icon;
  final bool filled, muted, dark;

  @override
  Widget build(BuildContext context) {
    final color = muted ? muteColor : (dark ? maroonDark : maroon);
    final fg = filled ? Colors.white : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : Colors.white,
        border: Border.all(color: color, width: 1.2),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: fg),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

/// ปกหนังสือจำลอง สีตามหมวดหมู่
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.book, this.width = 52, this.height = 70});
  final Book book;
  final double width, height;

  static const _shades = {
    'นิยาย': Color(0xFF7A1424),
    'วิทยาศาสตร์': Color(0xFF8E2A38),
    'คอมพิวเตอร์': Color(0xFF560C18),
    'ประวัติศาสตร์': Color(0xFFA0404D),
  };

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: book.isAvailable ? (_shades[book.category] ?? maroon) : const Color(0xFFB9A4A7),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(Icons.menu_book, color: Colors.white, size: width * .5),
      );
}

class BookCard extends StatelessWidget {
  const BookCard({super.key, required this.book, this.onTap});
  final Book book;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              BookCover(book: book),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(book.author, style: const TextStyle(color: muteColor)),
                  const SizedBox(height: 6),
                  Row(children: [
                    BookStatusChip(available: book.isAvailable),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(book.category,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: muteColor, fontSize: 13)),
                    ),
                  ]),
                ]),
              ),
              if (onTap != null) const Icon(Icons.chevron_right, color: maroon),
            ]),
          ),
        ),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 64, color: maroonLine),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: muteColor)),
          ]),
        ),
      );
}

class ErrorBox extends StatelessWidget {
  const ErrorBox(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
        key: const Key('error-box'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: maroonSoft,
          border: const Border(left: BorderSide(color: maroon, width: 4)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(children: [
          const Icon(Icons.error_outline, color: maroon),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: const TextStyle(color: maroonDark))),
        ]),
      );
}

/// แสดง FutureBuilder แบบมีโหลด / error / ข้อมูล
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({super.key, required this.future, required this.builder});
  final Future<T> future;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: future,
        builder: (context, snap) {
          if (snap.hasError) {
            return Padding(padding: const EdgeInsets.all(16), child: ErrorBox('${snap.error}'));
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: maroon));
          return builder(snap.data as T);
        },
      );
}

void showSuccess(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      backgroundColor: maroon,
      content: Row(children: [
        const Icon(Icons.check_circle, color: Colors.white),
        const SizedBox(width: 10),
        Expanded(child: Text(message)),
      ]),
    ));
}

void showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      backgroundColor: maroonDark,
      content: Row(children: [
        const Icon(Icons.error_outline, color: Colors.white),
        const SizedBox(width: 10),
        Expanded(child: Text(message)),
      ]),
    ));
}

Future<bool> confirmDialog(BuildContext context,
    {required String title, required String message, required String confirmLabel}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('ยกเลิก')),
        TextButton(
          key: const Key('btn-dialog-confirm'),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
  return ok ?? false;
}
