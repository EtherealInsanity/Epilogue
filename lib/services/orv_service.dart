import 'dart:math';
import '../data/orv_canon_data.dart';
import '../models/orv_canon_item.dart';
import '../models/orv_state.dart';
import '../models/scenario.dart';
import 'storage_service.dart';

class ConstellationEvent {
  final String modifier;
  final String message;
  final int coinsSponsored;

  const ConstellationEvent({
    required this.modifier,
    required this.message,
    this.coinsSponsored = 0,
  });
}

class OrvService {
  final StorageService storageService;

  OrvService(this.storageService);

  // ==========================================
  // 4-TIER CANON HIERARCHY
  // ==========================================

  static const List<OrvCanonItem> allModifiersWithTiers = OrvCanonData.modifiers;

  static List<String> get allCanonModifiers =>
      allModifiersWithTiers.map((m) => m.name).toList();

  static const List<OrvCanonItem> allFablesWithTiers = OrvCanonData.fables;

  static List<String> get allCanonFables =>
      allFablesWithTiers.map((f) => f.name).toList();

  static const List<OrvCanonItem> allGreatFablesWithTiers = OrvCanonData.greatFables;

  static List<String> get allCanonGreatFables =>
      allGreatFablesWithTiers.map((gf) => gf.name).toList();

  static const List<OrvCanonItem> allAttributesWithTiers = OrvCanonData.attributes;

  static List<String> get allCanonAttributes =>
      allAttributesWithTiers.map((a) => a.name).toList();

  static const List<OrvCanonItem> allExclusiveAttributesWithTiers = OrvCanonData.exclusiveAttributes;
  static const List<OrvCanonItem> allSkillsWithTiers = OrvCanonData.skills;
  static const List<OrvCanonItem> allExclusiveSkillsWithTiers = OrvCanonData.exclusiveSkills;
  static const List<OrvCanonItem> allStigmasWithTiers = OrvCanonData.stigmas;
  static const List<OrvCanonItem> allSponsorsWithTiers = OrvCanonData.sponsors;

  // ==========================================
  // SCENARIO EVALUATION & CLAIMING
  // ==========================================

  List<Scenario> evaluateScenarios() {
    final state = storageService.loadOrvState();
    final totalWords = storageService.getTotalLibraryWordsRead() + state.manualPastWords;
    final totalSeconds = storageService.getTotalLibraryReadingSeconds() + state.manualPastSeconds;
    final books = storageService.loadBooks();
    final completedBooks = books.where((b) =>
        b.totalChapters > 0 &&
        b.lastReadChapterIndex >= b.totalChapters - 1 &&
        b.lastReadProgressPercent > 95.0).length + state.manualPastVolumes;
    final totalChaptersRead = books.fold(0, (sum, b) => sum + b.lastReadChapterIndex);
    final currentStreak = storageService.getCurrentStreakDays();

    final allScenarios = Scenario.defaultScenarios();
    final List<Scenario> claimable = [];

    for (final s in allScenarios) {
      if (state.completedScenarioIds.contains(s.id)) continue;

      if (s.requiredPrerequisiteScenarioId != null &&
          !state.completedScenarioIds.contains(s.requiredPrerequisiteScenarioId)) {
        continue;
      }

      bool isFulfilled = false;
      if (s.unit == 'chapters' && totalChaptersRead >= s.targetValue) {
        isFulfilled = true;
      } else if (s.unit == 'words' && totalWords >= s.targetValue) {
        isFulfilled = true;
      } else if (s.unit == 'seconds' && totalSeconds >= s.targetValue) {
        isFulfilled = true;
      } else if (s.unit == 'completed books' && completedBooks >= s.targetValue) {
        isFulfilled = true;
      } else if (s.unit == 'streak_days' && currentStreak >= s.targetValue) {
        isFulfilled = true;
      }

      if (isFulfilled) {
        claimable.add(s);
      }
    }
    return claimable;
  }

  Future<void> claimScenario(Scenario scenario) async {
    final state = storageService.loadOrvState();
    if (state.completedScenarioIds.contains(scenario.id)) return;

    final updatedCompleted = List<String>.from(state.completedScenarioIds)..add(scenario.id);
    final updatedFables = List<String>.from(state.acquiredFables);
    final updatedGreatFables = List<String>.from(state.acquiredGreatFables);
    final updatedUnlocked = List<String>.from(state.unlockedModifiers);
    final updatedAttributes = List<String>.from(state.unlockedAttributes);

    final reward = scenario.fableReward;
    if (reward != null) {
      if (allCanonGreatFables.contains(reward)) {
        if (!updatedGreatFables.contains(reward)) {
          updatedGreatFables.add(reward);
        }
      } else if (allCanonModifiers.contains(reward)) {
        if (!updatedUnlocked.contains(reward)) {
          updatedUnlocked.add(reward);
        }
      } else if (allCanonAttributes.contains(reward)) {
        if (!updatedAttributes.contains(reward)) {
          updatedAttributes.add(reward);
        }
      } else {
        if (!updatedFables.contains(reward)) {
          updatedFables.add(reward);
        }
      }
    }

    // Also unlock any canon items tied to this scenario's ID
    for (final mod in allModifiersWithTiers) {
      if (mod.unlockScenarioId == scenario.id && !updatedUnlocked.contains(mod.name)) {
        updatedUnlocked.add(mod.name);
      }
    }
    for (final attr in allAttributesWithTiers) {
      if (attr.unlockScenarioId == scenario.id && !updatedAttributes.contains(attr.name)) {
        updatedAttributes.add(attr.name);
      }
    }
    for (final fable in allFablesWithTiers) {
      if (fable.unlockScenarioId == scenario.id && !updatedFables.contains(fable.name)) {
        updatedFables.add(fable.name);
      }
    }
    for (final gf in allGreatFablesWithTiers) {
      if (gf.unlockScenarioId == scenario.id && !updatedGreatFables.contains(gf.name)) {
        updatedGreatFables.add(gf.name);
      }
    }

    final updated = state.copyWith(
      coins: state.coins + scenario.coinReward,
      completedScenarioIds: updatedCompleted,
      acquiredFables: updatedFables,
      acquiredGreatFables: updatedGreatFables,
      unlockedModifiers: updatedUnlocked,
      unlockedAttributes: updatedAttributes,
    );
    await storageService.saveOrvState(updated);
  }

  // ==========================================
  // UNLOCKING & EQUIPPING WITH 4-TIER LOGIC
  // ==========================================

  Future<bool> equipModifier(String modifier) async {
    final state = storageService.loadOrvState();
    // Can only equip a Constellation Modifier if the user has NO Sponsor
    if (state.sponsor.isNotEmpty) return false;
    if (!state.unlockedModifiers.contains(modifier)) return false;
    final updated = state.copyWith(constellationModifier: modifier);
    await storageService.saveOrvState(updated);
    return true;
  }

  Future<void> setSponsor(String sponsor) async {
    final state = storageService.loadOrvState();
    final updated = state.copyWith(
      sponsor: sponsor,
      constellationModifier: sponsor.isNotEmpty ? '' : state.constellationModifier,
    );
    await storageService.saveOrvState(updated);
  }

  Future<void> setIncarnationName(String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return;
    final state = storageService.loadOrvState();
    final updated = state.copyWith(incarnationName: clean);
    await storageService.saveOrvState(updated);
  }

  Future<bool> unlockModifierWithCoins(String modifier) async {
    final item = allModifiersWithTiers.firstWhere(
      (m) => m.name == modifier,
      orElse: () => OrvCanonItem(
        id: modifier,
        name: modifier,
        type: CanonItemType.modifier,
        grade: CanonGrade.general,
        coinCost: 50000,
      ),
    );

    if (!item.isPurchasable || item.grade == CanonGrade.transcendent) {
      return false;
    }

    final state = storageService.loadOrvState();
    if (state.coins < item.coinCost || state.unlockedModifiers.contains(modifier)) return false;

    final updatedUnlocked = List<String>.from(state.unlockedModifiers)..add(modifier);
    final updated = state.copyWith(
      coins: state.coins - item.coinCost,
      unlockedModifiers: updatedUnlocked,
    );
    await storageService.saveOrvState(updated);
    return true;
  }

  Future<bool> equipFable(String fable) async {
    final state = storageService.loadOrvState();
    if (!state.acquiredFables.contains(fable)) return false;
    final updated = state.copyWith(equippedFable: fable);
    await storageService.saveOrvState(updated);
    return true;
  }

  Future<bool> unlockFableWithCoins(String fable) async {
    final item = allFablesWithTiers.firstWhere(
      (f) => f.name == fable,
      orElse: () => OrvCanonItem(
        id: fable,
        name: fable,
        type: CanonItemType.fable,
        grade: CanonGrade.general,
        coinCost: 50000,
      ),
    );

    if (!item.isPurchasable || item.grade == CanonGrade.transcendent) {
      return false;
    }

    final state = storageService.loadOrvState();
    if (state.coins < item.coinCost || state.acquiredFables.contains(fable)) return false;

    final updatedFables = List<String>.from(state.acquiredFables)..add(fable);
    final updated = state.copyWith(
      coins: state.coins - item.coinCost,
      acquiredFables: updatedFables,
    );
    await storageService.saveOrvState(updated);
    return true;
  }

  Future<bool> equipGreatFable(String greatFable) async {
    final state = storageService.loadOrvState();
    if (!state.acquiredGreatFables.contains(greatFable)) return false;
    final updated = state.copyWith(equippedGreatFable: greatFable);
    await storageService.saveOrvState(updated);
    return true;
  }

  Future<bool> unlockGreatFableWithCoins(String greatFable) async {
    final item = allGreatFablesWithTiers.firstWhere(
      (gf) => gf.name == greatFable,
      orElse: () => OrvCanonItem(
        id: greatFable,
        name: greatFable,
        type: CanonItemType.greatFable,
        grade: CanonGrade.myth,
        coinCost: 100000,
      ),
    );

    if (!item.isPurchasable || item.grade == CanonGrade.transcendent) {
      return false;
    }

    final state = storageService.loadOrvState();
    if (state.coins < item.coinCost || state.acquiredGreatFables.contains(greatFable)) return false;

    final updatedGreatFables = List<String>.from(state.acquiredGreatFables)..add(greatFable);
    final updated = state.copyWith(
      coins: state.coins - item.coinCost,
      acquiredGreatFables: updatedGreatFables,
    );
    await storageService.saveOrvState(updated);
    return true;
  }

  Future<bool> equipAttribute(String attribute) async {
    final state = storageService.loadOrvState();
    if (!state.unlockedAttributes.contains(attribute)) return false;
    final updated = state.copyWith(equippedAttribute: attribute);
    await storageService.saveOrvState(updated);
    return true;
  }

  Future<bool> unlockAttributeWithCoins(String attribute) async {
    final item = allAttributesWithTiers.firstWhere(
      (a) => a.name == attribute,
      orElse: () => OrvCanonItem(
        id: attribute,
        name: attribute,
        type: CanonItemType.attribute,
        grade: CanonGrade.general,
        coinCost: 50000,
      ),
    );

    if (!item.isPurchasable || item.grade == CanonGrade.transcendent) {
      return false;
    }

    final state = storageService.loadOrvState();
    if (state.coins < item.coinCost || state.unlockedAttributes.contains(attribute)) return false;

    final updatedAttributes = List<String>.from(state.unlockedAttributes)..add(attribute);
    final updated = state.copyWith(
      coins: state.coins - item.coinCost,
      unlockedAttributes: updatedAttributes,
    );
    await storageService.saveOrvState(updated);
    return true;
  }

  // ==========================================
  // IN-READER CONSTELLATION REACTION GENERATOR
  // ==========================================

  static final List<ConstellationEvent> _milestoneEvents = [
    const ConstellationEvent(
      modifier: 'Demon-like Judge of Fire',
      message: 'is deeply touched by your reading endurance and is wiping away her tears.',
      coinsSponsored: 500,
    ),
    const ConstellationEvent(
      modifier: 'Secretive Plotter',
      message: 'is silently observing the cadence of your story.',
      coinsSponsored: 300,
    ),
    const ConstellationEvent(
      modifier: 'Abyssal Black Flame Dragon',
      message: 'scoffs proudly and demands you turn to the next climax.',
      coinsSponsored: 666,
    ),
    const ConstellationEvent(
      modifier: 'Prisoner of the Golden Headband',
      message: 'scratches his ear and nods in thorough satisfaction.',
      coinsSponsored: 400,
    ),
    const ConstellationEvent(
      modifier: 'Queen of the Darkest Spring',
      message: 'smiles warmly at your steadfast devotion to this world.',
      coinsSponsored: 800,
    ),
    const ConstellationEvent(
      modifier: 'Maritime War God',
      message: 'admires your unwavering discipline on this reading voyage.',
      coinsSponsored: 350,
    ),
  ];

  ConstellationEvent getRandomConstellationReaction() {
    final rand = Random();
    return _milestoneEvents[rand.nextInt(_milestoneEvents.length)];
  }

  Future<void> creditSponsoredCoins(int amount) async {
    if (amount <= 0) return;
    final state = storageService.loadOrvState();
    final updated = state.copyWith(coins: state.coins + amount);
    await storageService.saveOrvState(updated);
  }

  Future<bool> spendCoins(int amount) async {
    if (amount <= 0) return true;
    final state = storageService.loadOrvState();
    if (state.coins < amount) return false;
    final updated = state.copyWith(coins: state.coins - amount);
    await storageService.saveOrvState(updated);
    return true;
  }

  // ==========================================
  // EXCLUSIVE ATTRIBUTES, SKILLS, STIGMAS
  // ==========================================

  Future<bool> equipExclusiveAttribute(String attr) async {
    final state = storageService.loadOrvState();
    if (!state.unlockedExclusiveAttributes.contains(attr)) return false;
    await storageService.saveOrvState(state.copyWith(equippedExclusiveAttribute: attr));
    return true;
  }

  Future<bool> unlockExclusiveAttributeWithCoins(String attr) async {
    final item = allExclusiveAttributesWithTiers.firstWhere(
      (a) => a.name == attr,
      orElse: () => OrvCanonItem(id: attr, name: attr, type: CanonItemType.exclusiveAttribute, grade: CanonGrade.narrative, coinCost: 3000),
    );
    if (!item.isPurchasable || item.grade == CanonGrade.transcendent) return false;
    final state = storageService.loadOrvState();
    if (state.coins < item.coinCost || state.unlockedExclusiveAttributes.contains(attr)) return false;
    final updated = List<String>.from(state.unlockedExclusiveAttributes)..add(attr);
    await storageService.saveOrvState(state.copyWith(coins: state.coins - item.coinCost, unlockedExclusiveAttributes: updated));
    return true;
  }

  Future<bool> toggleEquipSkill(String skill) async {
    final state = storageService.loadOrvState();
    if (!state.unlockedSkills.contains(skill)) return false;
    final equipped = List<String>.from(state.equippedSkills);
    if (equipped.contains(skill)) {
      equipped.remove(skill);
    } else {
      equipped.add(skill);
    }
    await storageService.saveOrvState(state.copyWith(equippedSkills: equipped));
    return true;
  }

  Future<bool> unlockSkillWithCoins(String skill) async {
    final item = allSkillsWithTiers.firstWhere(
      (s) => s.name == skill,
      orElse: () => OrvCanonItem(id: skill, name: skill, type: CanonItemType.skill, grade: CanonGrade.general, coinCost: 400),
    );
    if (!item.isPurchasable || item.grade == CanonGrade.transcendent) return false;
    final state = storageService.loadOrvState();
    if (state.coins < item.coinCost || state.unlockedSkills.contains(skill)) return false;
    final updated = List<String>.from(state.unlockedSkills)..add(skill);
    await storageService.saveOrvState(state.copyWith(coins: state.coins - item.coinCost, unlockedSkills: updated));
    return true;
  }

  Future<bool> toggleEquipExclusiveSkill(String skill) async {
    final state = storageService.loadOrvState();
    if (!state.unlockedExclusiveSkills.contains(skill)) return false;
    final equipped = List<String>.from(state.equippedExclusiveSkills);
    if (equipped.contains(skill)) {
      equipped.remove(skill);
    } else {
      equipped.add(skill);
    }
    await storageService.saveOrvState(state.copyWith(equippedExclusiveSkills: equipped));
    return true;
  }

  Future<bool> unlockExclusiveSkillWithCoins(String skill) async {
    final item = allExclusiveSkillsWithTiers.firstWhere(
      (s) => s.name == skill,
      orElse: () => OrvCanonItem(id: skill, name: skill, type: CanonItemType.exclusiveSkill, grade: CanonGrade.narrative, coinCost: 3000),
    );
    if (!item.isPurchasable || item.grade == CanonGrade.transcendent) return false;
    final state = storageService.loadOrvState();
    if (state.coins < item.coinCost || state.unlockedExclusiveSkills.contains(skill)) return false;
    final updated = List<String>.from(state.unlockedExclusiveSkills)..add(skill);
    await storageService.saveOrvState(state.copyWith(coins: state.coins - item.coinCost, unlockedExclusiveSkills: updated));
    return true;
  }

  Future<bool> toggleEquipStigma(String stigma) async {
    final state = storageService.loadOrvState();
    if (!state.unlockedStigmas.contains(stigma)) return false;
    final equipped = List<String>.from(state.equippedStigmas);
    if (equipped.contains(stigma)) {
      equipped.remove(stigma);
    } else {
      equipped.add(stigma);
    }
    await storageService.saveOrvState(state.copyWith(equippedStigmas: equipped));
    return true;
  }

  Future<bool> unlockStigmaWithCoins(String stigma) async {
    final item = allStigmasWithTiers.firstWhere(
      (s) => s.name == stigma,
      orElse: () => OrvCanonItem(id: stigma, name: stigma, type: CanonItemType.stigma, grade: CanonGrade.narrative, coinCost: 3000),
    );
    if (!item.isPurchasable || item.grade == CanonGrade.transcendent) return false;
    final state = storageService.loadOrvState();
    if (state.coins < item.coinCost || state.unlockedStigmas.contains(stigma)) return false;
    final updated = List<String>.from(state.unlockedStigmas)..add(stigma);
    await storageService.saveOrvState(state.copyWith(coins: state.coins - item.coinCost, unlockedStigmas: updated));
    return true;
  }

  /// Scales Skill/Stigma level (Lv. 1–10) automatically with total reading progress.
  int getSkillOrStigmaLevel() {
    final state = storageService.loadOrvState();
    final totalWords = storageService.getTotalLibraryWordsRead() + state.manualPastWords;
    if (totalWords >= 2000000) return 10;
    if (totalWords >= 1000000) return 9;
    if (totalWords >= 600000) return 8;
    if (totalWords >= 350000) return 7;
    if (totalWords >= 200000) return 6;
    if (totalWords >= 100000) return 5;
    if (totalWords >= 50000) return 4;
    if (totalWords >= 20000) return 3;
    if (totalWords >= 5000) return 2;
    return 1;
  }

  /// Generates a unique Star Stream Overall Evaluation from the user's chosen build and reading stats.
  String generateOverallEvaluation(OrvState state) {
    final totalWords = storageService.getTotalLibraryWordsRead() + state.manualPastWords;
    final scenariosCleared = state.completedScenarioIds.length;
    final hasSponsor = state.sponsor.isNotEmpty;
    final backing = hasSponsor
        ? 'backed by the constellation [${state.sponsor}]'
        : (state.constellationModifier.isNotEmpty
            ? 'walking independently as [${state.constellationModifier}]'
            : 'an unaligned incarnation without a Sponsor');

    final attr = state.equippedExclusiveAttribute.isNotEmpty
        ? state.equippedExclusiveAttribute
        : (state.equippedAttribute.isNotEmpty ? state.equippedAttribute : 'Unawakened Potential');

    final fableCount = state.acquiredFables.length + state.acquiredGreatFables.length;
    final skillCount = state.equippedSkills.length + state.equippedExclusiveSkills.length + state.equippedStigmas.length;

    String tierRemark;
    if (state.equippedGreatFable.isNotEmpty && scenariosCleared >= 15) {
      tierRemark = 'A transcendent narrative force capable of shaking the Star Stream.';
    } else if (fableCount >= 5 || totalWords >= 250000) {
      tierRemark = 'A seasoned story-forger whose probability resonates across the scenarios.';
    } else if (skillCount >= 2 || scenariosCleared >= 3) {
      tierRemark = 'A promising incarnation steadily carving a path through the early scenarios.';
    } else {
      tierRemark = 'A newly awakened reader standing at the threshold of the Star Stream.';
    }

    return '${state.incarnationName} is $backing, embodying [$attr]. '
        'With $skillCount active skills/stigmas and $fableCount recorded fables across $scenariosCleared cleared scenarios, '
        '$tierRemark';
  }

  /// One-time migration: refunds all previously unlocked items back into coins so users can repurchase under the 80% reduced pricing.
  Future<void> runV008CoinRefundMigration() async {
    final state = storageService.loadOrvState();
    if (state.hasMigratedV008Refund) return;

    int refund = 0;
    for (final name in state.unlockedModifiers) {
      final item = allModifiersWithTiers.where((m) => m.name == name).firstOrNull;
      if (item != null && item.isPurchasable) refund += item.coinCost * 5;
    }
    for (final name in state.unlockedAttributes) {
      final item = allAttributesWithTiers.where((a) => a.name == name).firstOrNull;
      if (item != null && item.isPurchasable) refund += item.coinCost * 5;
    }
    for (final name in state.acquiredFables) {
      final item = allFablesWithTiers.where((f) => f.name == name).firstOrNull;
      if (item != null && item.isPurchasable) refund += item.coinCost * 5;
    }
    for (final name in state.acquiredGreatFables) {
      final item = allGreatFablesWithTiers.where((gf) => gf.name == name).firstOrNull;
      if (item != null && item.isPurchasable) refund += item.coinCost * 5;
    }

    final updated = state.copyWith(
      coins: state.coins + refund,
      unlockedModifiers: const [],
      constellationModifier: '',
      unlockedAttributes: const [],
      equippedAttribute: '',
      acquiredFables: const [],
      equippedFable: '',
      acquiredGreatFables: const [],
      equippedGreatFable: '',
      hasMigratedV008Refund: true,
    );
    await storageService.saveOrvState(updated);
  }
}
