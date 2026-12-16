import '../../../core/constants/user_role.dart';
import 'app_user.dart';

/// Enforces community role invariants:
/// - Multiple admins are allowed.
/// - There must always be at least one active admin in a centre.
abstract final class RoleGuard {
  static bool canModifyMember({
    required List<AppUser> centreUsers,
    required String targetUid,
    UserRole? newRole,
    bool? newActive,
  }) {
    final targetIndex = centreUsers.indexWhere((u) => u.uid == targetUid);
    if (targetIndex == -1) return false;

    final target = centreUsers[targetIndex];
    final resultingRole = newRole ?? target.role;
    final resultingActive = newActive ?? target.active;

    final wasActiveAdmin = target.active && target.role == UserRole.admin;
    final staysActiveAdmin =
        resultingActive && resultingRole == UserRole.admin;

    if (!wasActiveAdmin || staysActiveAdmin) {
      return true;
    }

    // Count other active admins in the same centre.
    final otherActiveAdmins = centreUsers.where(
      (u) => u.uid != targetUid && u.active && u.role == UserRole.admin,
    );
    return otherActiveAdmins.isNotEmpty;
  }
}

