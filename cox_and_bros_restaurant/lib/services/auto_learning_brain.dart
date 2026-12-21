import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Un alias appris associé à un id de plat ou de catégorie
class LearnedAlias {
  final String phrase;
  final String targetId;
  final bool isCategory;
  double weight;

  LearnedAlias({
    required this.phrase,
    required this.targetId,
    required this.isCategory,
    this.weight = 0.5,
  });

  Map<String, dynamic> toJson() => {
    'phrase': phrase,
    'targetId': targetId,
    'isCategory': isCategory,
    'weight': weight,
  };

  factory LearnedAlias.fromJson(Map<String, dynamic> j) => LearnedAlias(
    phrase: j['phrase'] as String,
    targetId: j['targetId'] as String,
    isCategory: j['isCategory'] as bool,
    weight: (j['weight'] as num?)?.toDouble() ?? 0.5,
  );
}

/// Profil comportemental appris localement
class ClientHabits {
  final Map<String, int> categoryClicks;
  final Map<String, int> dishOrders;
  int? avgBudgetCfa;
  bool prefersSpicy;

  ClientHabits({
    Map<String, int>? categoryClicks,
    Map<String, int>? dishOrders,
    this.avgBudgetCfa,
    this.prefersSpicy = false,
  }) : categoryClicks = categoryClicks ?? {},
       dishOrders = dishOrders ?? {};

  Map<String, dynamic> toJson() => {
    'categoryClicks': categoryClicks,
    'dishOrders': dishOrders,
    'avgBudgetCfa': avgBudgetCfa,
    'prefersSpicy': prefersSpicy,
  };

  factory ClientHabits.fromJson(Map<String, dynamic> j) => ClientHabits(
    categoryClicks: Map<String, int>.from(j['categoryClicks'] ?? {}),
    dishOrders: Map<String, int>.from(j['dishOrders'] ?? {}),
    avgBudgetCfa: j['avgBudgetCfa'] as int?,
    prefersSpicy: j['prefersSpicy'] as bool? ?? false,
  );
}

/// Moteur d'apprentissage autonome persistant et léger
class AutoLearningBrain {
  AutoLearningBrain._();
  static final AutoLearningBrain instance = AutoLearningBrain._();

  static const _brainKey = 'chef_auto_brain_v1';
  static const _habitsKey = 'chef_client_habits_v1';

  final List<LearnedAlias> _aliases = [];
  ClientHabits _habits = ClientHabits();
  bool _loaded = false;

  bool get loaded => _loaded;
  List<LearnedAlias> get aliases => List.unmodifiable(_aliases);
  ClientHabits get habits => _habits;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final rawBrain = prefs.getString(_brainKey);
    if (rawBrain != null) {
      try {
        final list = jsonDecode(rawBrain) as List<dynamic>;
        _aliases
          ..clear()
          ..addAll(list.map((e) => LearnedAlias.fromJson(e)));
      } catch (_) {}
    }
    final rawHabits = prefs.getString(_habitsKey);
    if (rawHabits != null) {
      try {
        _habits = ClientHabits.fromJson(jsonDecode(rawHabits));
      } catch (_) {}
    }
    _loaded = true;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _brainKey,
      jsonEncode(_aliases.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(_habitsKey, jsonEncode(_habits.toJson()));
  }

  // ---------- Similarité floue légère (trigrammes de caractères) ----------
  static Set<String> _trigrams(String s) {
    final clean = s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    final padded = '  $clean ';
    final out = <String>{};
    for (int i = 0; i < padded.length - 2; i++) {
      out.add(padded.substring(i, i + 3));
    }
    return out;
  }

  static double similarity(String a, String b) {
    final ta = _trigrams(a);
    final tb = _trigrams(b);
    if (ta.isEmpty || tb.isEmpty) return 0;
    final inter = ta.intersection(tb).length;
    final union = ta.union(tb).length;
    return union == 0 ? 0 : inter / union;
  }

  // ---------- Auto-synthèse d'alias depuis les noms de plats/catégories ----------
  void bootstrapFromMenu(Iterable<MapEntry<String, String>> items) {
    if (_aliases.isNotEmpty) return;
    for (final e in items) {
      _aliases.add(
        LearnedAlias(
          phrase: e.value.toLowerCase(),
          targetId: e.key,
          isCategory: true,
          weight: 0.9,
        ),
      );
    }
    _save();
  }

  /// Recherche le meilleur alias appris pour une requête
  LearnedAlias? matchQuery(String query) {
    LearnedAlias? best;
    double bestScore = 0;
    for (final a in _aliases) {
      final sim = similarity(query, a.phrase) * a.weight;
      final contains = query.toLowerCase().contains(a.phrase) ? 1.0 : 0.0;
      final score = sim + contains;
      if (score > bestScore) {
        bestScore = score;
        best = a;
      }
    }
    return bestScore >= 0.55 ? best : null;
  }

  /// Apprentissage supervisé implicite : le client a confirmé / cliqué / commandé
  Future<void> reinforce({
    required String query,
    required String targetId,
    required bool isCategory,
    double delta = 0.35,
  }) async {
    final q = query.trim().toLowerCase();
    final existing = _aliases.indexWhere(
      (a) => a.phrase == q && a.targetId == targetId,
    );
    if (existing >= 0) {
      _aliases[existing].weight = (_aliases[existing].weight + delta).clamp(
        0.1,
        3.0,
      );
    } else {
      _aliases.add(
        LearnedAlias(
          phrase: q,
          targetId: targetId,
          isCategory: isCategory,
          weight: 0.6 + delta,
        ),
      );
    }

    if (isCategory) {
      _habits.categoryClicks[targetId] =
          (_habits.categoryClicks[targetId] ?? 0) + 1;
    } else {
      _habits.dishOrders[targetId] = (_habits.dishOrders[targetId] ?? 0) + 1;
    }
    await _save();
  }

  /// Décroissance si le client ignore la suggestion
  Future<void> penalize(String query, String targetId) async {
    final i = _aliases.indexWhere(
      (a) => a.phrase == query.trim().toLowerCase() && a.targetId == targetId,
    );
    if (i >= 0) {
      _aliases[i].weight = (_aliases[i].weight - 0.15).clamp(0.1, 3.0);
      await _save();
    }
  }

  /// Mémorise un budget ou une préférence pimentée
  Future<void> learnBudget(int budgetCfa) async {
    _habits.avgBudgetCfa = _habits.avgBudgetCfa == null
        ? budgetCfa
        : ((_habits.avgBudgetCfa! * 2 + budgetCfa) / 3).round();
    await _save();
  }

  Future<void> learnSpicyPreference(bool spicy) async {
    _habits.prefersSpicy = spicy;
    await _save();
  }

  /// Exporte uniquement les alias à forte confiance pour la synchro collective
  List<Map<String, dynamic>> exportGlobalRulepack() {
    return _aliases
        .where((a) => a.weight >= 1.1)
        .map((a) => a.toJson())
        .toList();
  }

  /// Fusionne un rulepack venu du cloud/collectif sans écraser les habitudes locales
  Future<void> mergeGlobalRulepack(List<Map<String, dynamic>> remote) async {
    for (final raw in remote) {
      final remoteAlias = LearnedAlias.fromJson(raw);
      final idx = _aliases.indexWhere(
        (a) =>
            a.phrase == remoteAlias.phrase &&
            a.targetId == remoteAlias.targetId,
      );
      if (idx < 0) {
        _aliases.add(remoteAlias);
      } else if (remoteAlias.weight > _aliases[idx].weight) {
        _aliases[idx].weight = remoteAlias.weight;
      }
    }
    await _save();
  }
}
