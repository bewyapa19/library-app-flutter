# ห้องสมุดเล่มโปรด: แอปยืม-คืนหนังสือ

แอปมือถือ Flutter + SQLite โทนขาวกับแดงเลือดหมู
ทำตามโจทย์สอบมาตรฐานวิชาชีพ ปวส. 2567 สาขาเทคโนโลยีสารสนเทศ
**สมรรถนะงานที่ 4: การพัฒนาระบบการยืมคืนหนังสือบนอุปกรณ์เคลื่อนที่**

| หน้าแรก | รายการหนังสือ | ยืม | คืน | แอดมิน |
|---|---|---|---|---|
| ![](docs/screenshots/01_home.png) | ![](docs/screenshots/05_books.png) | ![](docs/screenshots/06_borrow_available.png) | ![](docs/screenshots/08_return.png) | ![](docs/screenshots/11_admin_dashboard.png) |

## วิธีรัน

ต้องมี Flutter 3.50 ขึ้นไป และ Android Emulator หรือมือถือจริงที่เปิด USB debugging

```bash
flutter pub get
```

```bash
flutter run
```

ฐานข้อมูลถูกสร้างพร้อมข้อมูลตัวอย่างอัตโนมัติตอนล็อกอินครั้งแรก ถ้าอยากเริ่มใหม่ให้ลบแอปออกจากเครื่องแล้วรันอีกครั้ง

### บัญชีทดลอง

| บทบาท | ชื่อผู้ใช้ | รหัสผ่าน |
|---|---|---|
| ผู้ดูแลระบบ | `admin` | `admin1234` |
| สมาชิก | `member1` | `pass1234` |
| สมาชิก | `member2` | `pass1234` |

## ฟังก์ชันตามโจทย์

| ข้อ | ฟังก์ชัน | ไฟล์ |
|---|---|---|
| 2.2.3 | หน้าหลัก (Home) | `lib/screens/home_screen.dart` |
| 2.2.4 | สมัครสมาชิก | `lib/screens/register_screen.dart` |
| 2.2.5 | เข้าสู่ระบบสมาชิก | `lib/screens/login_screen.dart` |
| 2.2.6–2.2.7 | รายการหนังสือ + สถานะว่าง/ถูกยืม + ค้นหา | `lib/screens/member/book_list_screen.dart` |
| 2.2.8 | ยืมหนังสือ | `lib/screens/member/borrow_screen.dart` |
| 2.2.9 | คืนหนังสือ | `lib/screens/member/return_screen.dart` |
| 2.2.10 | ประวัติการยืม-คืน | `lib/screens/member/history_screen.dart` |
| 2.2.11 | เข้าสู่ระบบผู้ดูแลระบบ | `lib/screens/login_screen.dart` (`asAdmin: true`) |
| 2.2.12 | ข้อมูลสมาชิก | `lib/screens/admin/members_screen.dart` |
| 2.2.13 | เพิ่มรายการหนังสือ | `lib/screens/admin/add_book_screen.dart` |
| 2.2.14 | หนังสือที่ถูกยืม | `lib/screens/admin/borrowed_books_screen.dart` |

กติกาที่ระบบบังคับ:
- ยืมได้คนละไม่เกิน 3 เล่มพร้อมกัน กำหนดคืน 7 วัน
- ยืมหนังสือที่ถูกยืมอยู่ไม่ได้ ตรวจทั้งในแอปและมี unique index ในฐานข้อมูลกันซ้ำอีกชั้น
- คืนได้เฉพาะรายการของตัวเองที่ยังไม่คืน
- การยืมและการคืนบันทึก 2 ตารางพร้อมกันใน transaction เดียว ถ้าพลาดจะ rollback ทั้งคู่
- รหัสผ่านเก็บเป็น salt + SHA-256 ไม่เก็บเป็นข้อความธรรมดา
- สมาชิกเข้าหน้าแอดมินไม่ได้ และแอดมินต้องเข้าทางหน้าผู้ดูแลระบบ

## ฐานข้อมูล (ข้อ 2.1)

```mermaid
erDiagram
    users ||--o{ borrows : "ยืม"
    books ||--o{ borrows : "ถูกยืม"
    users {
        INTEGER user_id PK
        TEXT username UK
        TEXT password_hash
        TEXT full_name
        TEXT phone
        TEXT role "member | admin"
        TEXT created_at
    }
    books {
        INTEGER book_id PK
        TEXT isbn UK
        TEXT title
        TEXT author
        TEXT category
        TEXT status "available | borrowed"
    }
    borrows {
        INTEGER borrow_id PK
        INTEGER user_id FK
        INTEGER book_id FK
        TEXT borrow_date
        TEXT due_date
        TEXT return_date "null = ยังไม่คืน"
        TEXT status "borrowing | returned"
    }
```

- สมาชิก 1 คนยืมได้หลายครั้ง และหนังสือ 1 เล่มถูกยืมได้หลายครั้งในเวลาต่างกัน ความสัมพันธ์จริงจึงเป็น N:M โดยมี `borrows` เป็นตารางกลาง
- โค้ดสร้างตารางและข้อมูลตัวอย่างอยู่ใน `lib/db/app_database.dart`
- ข้อมูลตัวอย่างมีผู้ใช้ 3 คน หนังสือ 5 เล่ม และการยืม 3 รายการ โดยตั้งใจให้ "ไดโนเสาร์ครองโลก" ค้างสถานะถูกยืม ไว้ทดสอบเคสยืมซ้ำ ข้อมูลทั้งหมดเป็นข้อมูลสมมติ

## การทดสอบ (ข้อ 2.3)

```bash
flutter test
```

ผลล่าสุด: **38/38 ผ่าน**
- `test/library_service_test.dart` 27 เคส: ฐานข้อมูล, FK, unique index, สมัคร/ล็อกอิน, ยืม/คืน, สิทธิ์, แอดมิน
- `test/ui_flow_test.dart` 11 เคส: กดผ่านหน้าจอจริงตั้งแต่ Home จนถึงยืม → คืน → ประวัติ และฝั่งแอดมิน

| เคส | ผลที่คาดหวัง | ผล |
|---|---|---|
| ล็อกอินโดยไม่กรอกข้อมูล | ขึ้นข้อความใต้ช่องที่ว่าง | ผ่าน |
| รหัสผ่านผิด | ขึ้น "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง" | ผ่าน |
| สมาชิกล็อกอินหน้าแอดมิน | ขึ้น "ไม่มีสิทธิ์ผู้ดูแลระบบ" | ผ่าน |
| สมัครโดยยืนยันรหัสไม่ตรง | ขึ้น "รหัสผ่านทั้งสองช่องไม่ตรงกัน" | ผ่าน |
| ยืมหนังสือที่ถูกยืมไปแล้ว | ปุ่มยืมถูกปิด และ service ปฏิเสธ | ผ่าน |
| ยืมเกิน 3 เล่ม | ถูกปฏิเสธ และหนังสือไม่เปลี่ยนสถานะ (rollback) | ผ่าน |
| ยืม → คืน → ประวัติ | สถานะหนังสือเปลี่ยนถูกต้องทุกขั้น | ผ่าน |
| คืนรายการของคนอื่น / คืนซ้ำ | ถูกปฏิเสธ | ผ่าน |
| แอดมินเพิ่มหนังสือ ISBN ผิด/ซ้ำ | ขึ้นข้อความเตือน และไม่บันทึก | ผ่าน |

ภาพหน้าจอทั้ง 15 หน้าอยู่ใน `docs/screenshots/` สร้างใหม่ได้ด้วยคำสั่งนี้

```bash
flutter test test_screens --update-goldens
```

## บันทึกข้อผิดพลาดที่พบจริงระหว่างพัฒนา (ข้อ 2.3.3–2.4)

| # | อาการ | ประเภท | สาเหตุ | วิธีแก้ | ทดสอบซ้ำ |
|---|---|---|---|---|---|
| 1 | `flutter analyze` แจ้ง `The name 'MyApp' isn't a class` | Compile-time Error | ไฟล์เทสต์ตัวอย่างของ template ยังเรียก `MyApp` ซึ่งถูกเปลี่ยนชื่อเป็น `LibraryApp` แล้ว | ลบไฟล์เทสต์เดิม แล้วเขียนเทสต์ใหม่ที่ใช้ `LibraryApp` | analyze ไม่มี error |
| 2 | พิมพ์ในช่องค้นหาแล้วขึ้น `setState() callback argument returned a Future` และรายการไม่อัปเดต | Runtime Error | เขียน `setState(() => _future = _load())` ซึ่ง arrow function คืนค่า Future ออกมาจาก setState | เปลี่ยนเป็น `setState(() { _future = _load(); })` ใน 3 หน้าจอ | UI-06 ผ่าน |
| 3 | หน้าภาพรวมแอดมินขึ้นแถบเหลืองดำ `RenderFlex overflowed by 9.7 pixels` | Runtime Error (Layout) | การ์ดสถิติใช้ `childAspectRatio` ความสูงจึงขึ้นกับความกว้างจอ จอแคบแล้วเนื้อหาล้น | เปลี่ยนเป็น `mainAxisExtent: 132` ให้การ์ดสูงคงที่ | UI-09 ผ่าน |

ข้อ 2 และ 3 เจอจากการรัน `flutter test` ทั้งคู่ ไม่ได้แต่งขึ้นเพื่อใส่ตาราง

## โครงสร้างโปรเจกต์

```
lib/
  main.dart                 เริ่มแอป (เดสก์ท็อปใช้ sqflite_ffi)
  theme.dart                สีขาว + แดงเลือดหมู
  db/app_database.dart      สร้างตาราง + ข้อมูลตัวอย่าง
  models/                   User, Book, BorrowRecord
  services/                 AuthService, LibraryService, Session
  screens/                  หน้าจอสมาชิก (member/) และแอดมิน (admin/)
  widgets/common.dart       ป้ายสถานะ, การ์ดหนังสือ, กล่อง error
test/                       เทสต์ service + เทสต์ UI
test_screens/               สร้างภาพหน้าจอ
docs/screenshots/           ภาพหน้าจอ 15 หน้า
```

ฟอนต์ IBM Plex Sans Thai ใช้สัญญาอนุญาต SIL Open Font License (`assets/fonts/OFL.txt`)
