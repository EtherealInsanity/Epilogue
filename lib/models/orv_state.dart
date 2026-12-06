import 'dart:convert';

/// Represents user progression in the Star Stream / ORV system.
class OrvState {
  final String incarnationName;
  final int coins;
  final String constellationModifier;
  final String sponsor;
  final List<String> unlockedModifiers;
  final List<String> completedScenarioIds;
  final List<String> acquiredFables;
  final String equippedFable;
  final List<String> acquiredGreatFables;
  final String equippedGreatFable;
  final String equippedAttribute;
  final List<String> unlockedAttributes;
  final String equippedExclusiveAttribute;
  final List<String> unlockedExclusiveAttributes;
  final List<String> unlockedSkills;
  final List<String> equippedSkills;
  final List<String> unlockedExclusiveSkills;
  final List<String> equippedExclusiveSkills;
  final List<String> unlockedStigmas;
  final List<String> equippedStigmas;
  final bool hasCompletedOnboarding;
  final bool hasMigratedV008Refund;
  final String? customAvatarPath;
  final String presetAvatarId; // 'dokja', 'joonghyuk', 'sooyoung', 'bihyung'

  // Manual migration offsets (from previous apps)
  final int manualPastSeconds;
  final int manualPastWords;
  final int manualPastVolumes;
  final int manualPastPages;

  const OrvState({
    this.incarnationName = 'Unnamed Incarnation',
    this.coins = 0,
    this.constellationModifier = '',
    this.sponsor = '',
    this.unlockedModifiers = const [],
    this.completedScenarioIds = const [],
    this.acquiredFables = const [],
    this.equippedFable = '',
    this.acquiredGreatFables = const [],
    this.equippedGreatFable = '',
    this.equippedAttribute = '',
    this.unlockedAttributes = const [],
    this.equippedExclusiveAttribute = '',
    this.unlockedExclusiveAttributes = const [],
    this.unlockedSkills = const [],
    this.equippedSkills = const [],
    this.unlockedExclusiveSkills = const [],
    this.equippedExclusiveSkills = const [],
    this.unlockedStigmas = const [],
    this.equippedStigmas = const [],
    this.hasCompletedOnboarding = false,
    this.hasMigratedV008Refund = false,
    this.customAvatarPath,
    this.presetAvatarId = 'dokja',
    this.manualPastSeconds = 0,
    this.manualPastWords = 0,
    this.manualPastVolumes = 0,
    this.manualPastPages = 0,
  });

  OrvState copyWith({
    String? incarnationName,
    int? coins,
    String? constellationModifier,
    String? sponsor,
    List<String>? unlockedModifiers,
    List<String>? completedScenarioIds,
    List<String>? acquiredFables,
    String? equippedFable,
    List<String>? acquiredGreatFables,
    String? equippedGreatFable,
    String? equippedAttribute,
    List<String>? unlockedAttributes,
    String? equippedExclusiveAttribute,
    List<String>? unlockedExclusiveAttributes,
    List<String>? unlockedSkills,
    List<String>? equippedSkills,
    List<String>? unlockedExclusiveSkills,
    List<String>? equippedExclusiveSkills,
    List<String>? unlockedStigmas,
    List<String>? equippedStigmas,
    bool? hasCompletedOnboarding,
    bool? hasMigratedV008Refund,
    String? customAvatarPath,
    String? presetAvatarId,
    int? manualPastSeconds,
    int? manualPastWords,
    int? manualPastVolumes,
    int? manualPastPages,
  }) {
    return OrvState(
      incarnationName: incarnationName ?? this.incarnationName,
      coins: coins ?? this.coins,
      constellationModifier: constellationModifier ?? this.constellationModifier,
      sponsor: sponsor ?? this.sponsor,
      unlockedModifiers: unlockedModifiers ?? this.unlockedModifiers,
      completedScenarioIds: completedScenarioIds ?? this.completedScenarioIds,
      acquiredFables: acquiredFables ?? this.acquiredFables,
      equippedFable: equippedFable ?? this.equippedFable,
      acquiredGreatFables: acquiredGreatFables ?? this.acquiredGreatFables,
      equippedGreatFable: equippedGreatFable ?? this.equippedGreatFable,
      equippedAttribute: equippedAttribute ?? this.equippedAttribute,
      unlockedAttributes: unlockedAttributes ?? this.unlockedAttributes,
      equippedExclusiveAttribute: equippedExclusiveAttribute ?? this.equippedExclusiveAttribute,
      unlockedExclusiveAttributes: unlockedExclusiveAttributes ?? this.unlockedExclusiveAttributes,
      unlockedSkills: unlockedSkills ?? this.unlockedSkills,
      equippedSkills: equippedSkills ?? this.equippedSkills,
      unlockedExclusiveSkills: unlockedExclusiveSkills ?? this.unlockedExclusiveSkills,
      equippedExclusiveSkills: equippedExclusiveSkills ?? this.equippedExclusiveSkills,
      unlockedStigmas: unlockedStigmas ?? this.unlockedStigmas,
      equippedStigmas: equippedStigmas ?? this.equippedStigmas,
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      hasMigratedV008Refund: hasMigratedV008Refund ?? this.hasMigratedV008Refund,
      customAvatarPath: customAvatarPath ?? this.customAvatarPath,
      presetAvatarId: presetAvatarId ?? this.presetAvatarId,
      manualPastSeconds: manualPastSeconds ?? this.manualPastSeconds,
      manualPastWords: manualPastWords ?? this.manualPastWords,
      manualPastVolumes: manualPastVolumes ?? this.manualPastVolumes,
      manualPastPages: manualPastPages ?? this.manualPastPages,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'incarnationName': incarnationName,
      'coins': coins,
      'constellationModifier': constellationModifier,
      'sponsor': sponsor,
      'unlockedModifiers': unlockedModifiers,
      'completedScenarioIds': completedScenarioIds,
      'acquiredFables': acquiredFables,
      'equippedFable': equippedFable,
      'acquiredGreatFables': acquiredGreatFables,
      'equippedGreatFable': equippedGreatFable,
      'equippedAttribute': equippedAttribute,
      'unlockedAttributes': unlockedAttributes,
      'equippedExclusiveAttribute': equippedExclusiveAttribute,
      'unlockedExclusiveAttributes': unlockedExclusiveAttributes,
      'unlockedSkills': unlockedSkills,
      'equippedSkills': equippedSkills,
      'unlockedExclusiveSkills': unlockedExclusiveSkills,
      'equippedExclusiveSkills': equippedExclusiveSkills,
      'unlockedStigmas': unlockedStigmas,
      'equippedStigmas': equippedStigmas,
      'hasCompletedOnboarding': hasCompletedOnboarding,
      'hasMigratedV008Refund': hasMigratedV008Refund,
      'customAvatarPath': customAvatarPath,
      'presetAvatarId': presetAvatarId,
      'manualPastSeconds': manualPastSeconds,
      'manualPastWords': manualPastWords,
      'manualPastVolumes': manualPastVolumes,
      'manualPastPages': manualPastPages,
    };
  }

  factory OrvState.fromMap(Map<String, dynamic> map) {
    return OrvState(
      incarnationName: map['incarnationName'] as String? ?? 'Unnamed Incarnation',
      coins: (map['coins'] as num?)?.toInt() ?? 0,
      constellationModifier: map['constellationModifier'] as String? ?? '',
      sponsor: map['sponsor'] as String? ?? '',
      unlockedModifiers: List<String>.from(map['unlockedModifiers'] ?? []),
      completedScenarioIds: List<String>.from(map['completedScenarioIds'] ?? []),
      acquiredFables: List<String>.from(map['acquiredFables'] ?? []),
      equippedFable: map['equippedFable'] as String? ?? '',
      acquiredGreatFables: List<String>.from(map['acquiredGreatFables'] ?? []),
      equippedGreatFable: map['equippedGreatFable'] as String? ?? '',
      equippedAttribute: map['equippedAttribute'] as String? ?? '',
      unlockedAttributes: List<String>.from(map['unlockedAttributes'] ?? []),
      equippedExclusiveAttribute: map['equippedExclusiveAttribute'] as String? ?? '',
      unlockedExclusiveAttributes: List<String>.from(map['unlockedExclusiveAttributes'] ?? []),
      unlockedSkills: List<String>.from(map['unlockedSkills'] ?? []),
      equippedSkills: List<String>.from(map['equippedSkills'] ?? []),
      unlockedExclusiveSkills: List<String>.from(map['unlockedExclusiveSkills'] ?? []),
      equippedExclusiveSkills: List<String>.from(map['equippedExclusiveSkills'] ?? []),
      unlockedStigmas: List<String>.from(map['unlockedStigmas'] ?? []),
      equippedStigmas: List<String>.from(map['equippedStigmas'] ?? []),
      hasCompletedOnboarding: map['hasCompletedOnboarding'] as bool? ?? false,
      hasMigratedV008Refund: map['hasMigratedV008Refund'] as bool? ?? false,
      customAvatarPath: map['customAvatarPath'] as String?,
      presetAvatarId: map['presetAvatarId'] as String? ?? 'dokja',
      manualPastSeconds: (map['manualPastSeconds'] as num?)?.toInt() ?? 0,
      manualPastWords: (map['manualPastWords'] as num?)?.toInt() ?? 0,
      manualPastVolumes: (map['manualPastVolumes'] as num?)?.toInt() ?? 0,
      manualPastPages: (map['manualPastPages'] as num?)?.toInt() ?? 0,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory OrvState.fromJson(String source) =>
      OrvState.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
