class User {
  const User({
    required this.id,
    required this.username,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.createdAt,
  });

  final int id;
  final String username;
  final String fullName;
  final String phone;
  final String role; // member | admin
  final String createdAt;

  bool get isAdmin => role == 'admin';

  factory User.fromMap(Map<String, Object?> m) => User(
        id: m['user_id'] as int,
        username: m['username'] as String,
        fullName: m['full_name'] as String,
        phone: (m['phone'] as String?) ?? '',
        role: m['role'] as String,
        createdAt: m['created_at'] as String,
      );
}

/// สมาชิก + จำนวนการยืม สำหรับหน้าแอดมิน (2.2.12)
class MemberSummary {
  const MemberSummary(this.user, {required this.activeLoans, required this.totalLoans});
  final User user;
  final int activeLoans;
  final int totalLoans;

  factory MemberSummary.fromMap(Map<String, Object?> m) => MemberSummary(
        User.fromMap(m),
        activeLoans: m['active_loans'] as int,
        totalLoans: m['total_loans'] as int,
      );
}
