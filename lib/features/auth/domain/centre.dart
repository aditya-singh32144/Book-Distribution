import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

/// Centre document stored at `centres/{centreId}`.
class Centre {
  const Centre({
    required this.id,
    required this.name,
    required this.code,
    this.dailyTarget,
    this.lowStockDefault = 10,
    this.largeEntryThreshold = 25,
    this.eveningReminderEnabled = true,
    this.morningReminderEnabled = true,
    this.createdAt,
  });

  final String id;
  final String name;
  final String code;
  final int? dailyTarget;
  final int lowStockDefault;
  final int largeEntryThreshold;
  final bool eveningReminderEnabled;
  final bool morningReminderEnabled;
  final DateTime? createdAt;

  static const String _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const int codeLength = 6;

  /// Generates a 6-character unambiguous uppercase centre code.
  static String generateCode({math.Random? random}) {
    final rng = random ?? math.Random.secure();
    return List.generate(
      codeLength,
      (_) => _codeAlphabet[rng.nextInt(_codeAlphabet.length)],
    ).join();
  }

  factory Centre.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final createdAtRaw = data['createdAt'];
    return Centre(
      id: doc.id,
      name: (data['name'] as String?)?.trim() ?? '',
      code: (data['code'] as String?)?.trim().toUpperCase() ?? '',
      dailyTarget: (data['dailyTarget'] as num?)?.toInt(),
      lowStockDefault: (data['lowStockDefault'] as num?)?.toInt() ?? 10,
      largeEntryThreshold: (data['largeEntryThreshold'] as num?)?.toInt() ?? 25,
      eveningReminderEnabled: data['eveningReminderEnabled'] as bool? ?? true,
      morningReminderEnabled: data['morningReminderEnabled'] as bool? ?? true,
      createdAt: createdAtRaw is Timestamp ? createdAtRaw.toDate() : null,
    );
  }

  Map<String, dynamic> toFirestore({bool includeCreatedAt = false}) {
    return <String, dynamic>{
      'name': name,
      'code': code,
      'dailyTarget': ?dailyTarget,
      'lowStockDefault': lowStockDefault,
      'largeEntryThreshold': largeEntryThreshold,
      'eveningReminderEnabled': eveningReminderEnabled,
      'morningReminderEnabled': morningReminderEnabled,
      if (includeCreatedAt) 'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

