import 'dart:math';
import '../data/orv_canon_data.dart';
import '../models/orv_canon_item.dart';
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
    if (!state.unlockedModifiers.contains(modifier)) return false;
    final updated = state.copyWith(constellationModifier: modifier);
    await storageService.saveOrvState(updated);
    return true;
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
}
