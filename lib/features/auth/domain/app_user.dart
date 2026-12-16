import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/user_role.dart';

/// User profile stored at `users/{uid}`.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.phone,
    required this.role,
    required this.centreId,
    this.teamId,
    this.photoUrl,
    this.personalDailyTarget,
    required this.active,
    this.createdAt,
  });

  final String uid;
  final String name;
  final String phone;
  final UserRole role;
  final String centreId;
  final String? teamId;
  final String? photoUrl;
  final int? personalDailyTarget;
  final bool active;
  final DateTime? createdAt;

  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    final first = parts.first.characters.take(1).toString();
    final last = parts.last.characters.take(1).toString();
    return '$first$last'.toUpperCase();
  }

  factory AppUser.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final createdAtRaw = data['createdAt'];
    return AppUser(
      uid: doc.id,
      name: (data['name'] as String?)?.trim() ?? '',
      phone: (data['phone'] as String?)?.trim() ?? '',
      role: UserRole.fromString(data['role'] as String?),
      centreId: (data['centreId'] as String?)?.trim() ?? '',
      teamId: data['teamId'] as String?,
      photoUrl: data['photoUrl'] as String?,
      personalDailyTarget: (data['personalDailyTarget'] as num?)?.toInt(),
      active: data['active'] as bool? ?? true,
      createdAt: createdAtRaw is Timestamp ? createdAtRaw.toDate() : null,
    );
  }

  Map<String, dynamic> toFirestore({bool includeCreatedAt = false}) {
    return <String, dynamic>{
      'name': name,
      'phone': phone,
      'role': role.firestoreValue,
      'centreId': centreId,
      'teamId': teamId,
      'photoUrl': photoUrl,
      'personalDailyTarget': ?personalDailyTarget,
      'active': active,
      if (includeCreatedAt) 'createdAt': FieldValue.serverTimestamp(),
    };
  }

  AppUser copyWith({
    String? name,
    String? phone,
    UserRole? role,
    String? centreId,
    String? teamId,
    String? photoUrl,
    int? personalDailyTarget,
    bool? active,
    DateTime? createdAt,
  }) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      centreId: centreId ?? this.centreId,
      teamId: teamId ?? this.teamId,
      photoUrl: photoUrl ?? this.photoUrl,
      personalDailyTarget: personalDailyTarget ?? this.personalDailyTarget,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Minimal authenticated session before/during profile resolution.
class AuthSession {
  const AuthSession({
    required this.uid,
    required this.phone,
  });

  final String uid;
  final String phone;
}
