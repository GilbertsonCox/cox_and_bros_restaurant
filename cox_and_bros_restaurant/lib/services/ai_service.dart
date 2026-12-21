import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_models.dart';
import '../models/fast_food_dishes.dart';
import 'auto_learning_brain.dart';

class AiReply {
  final String text;
  final String? action;
  final String? actionLabel;

  const AiReply(this.text, {this.action, this.actionLabel});
}

class ChefAiEngine {
  ChefAiEngine._();

  static const String _geminiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );
  static const String _unknownKey = 'chef_ai_unknown_queries';

  // Dernier plat / catégorie pour répondre à « autre chose »
  static String? _lastDishId;
  static String? _lastCategoryId;

  /// Exemples d'entraînement par intention (phrases normalisées sans accents)
  static const Map<String, List<String>> _trainingExamples = {
    'salutation': [
      'bonjour',
      'bonsoir',
      'salut',
      'coucou',
      'hello',
      'bonjour chef',
      'bonjour ca va',
      'slt',
    ],
    'menu': [
      'carte',
      'menu',
      'que proposez vous',
      'qu est ce que vous avez',
      'a manger',
      'voir le menu',
      'vos plats',
      'specialites',
      'categories',
    ],
    'promo': [
      'promo',
      'promotion',
      'reduction',
      'remise',
      'offre',
      'moins cher',
      'bon plan',
      'solde',
      'bonne affaire',
      'discount',
    ],
    'livraison': [
      'livraison',
      'livrer',
      'livrez vous',
      'frais de livraison',
      'adresse',
      'ou etes vous',
      'horaire',
      'ouvert',
      'combien de temps',
      'delai',
      'zone',
      'lome',
    ],
    'paiement': [
      'paiement',
      'payer',
      'mixx',
      'moov',
      'carte bancaire',
      'kkiapay',
      'mobile money',
      'moyen de paiement',
      'visa',
      'mastercard',
    ],
    'panier': [
      'panier',
      'ma commande',
      'total',
      'combien je dois',
      'ce que j ai commande',
      'mon panier',
      'article',
      'articles',
    ],
    'commander': [
      'commander',
      'valider',
      'passer commande',
      'payer maintenant',
      'checkout',
      'finaliser',
      'payer',
    ],
    'allergie': [
      'allergie',
      'allergique',
      'gluten',
      'lactose',
      'sans porc',
      'vegetarien',
      'vegetarienne',
      'vegan',
      'halal',
      'sans viande',
    ],
    'recommandation': [
      'conseil',
      'conseille',
      'recommande',
      'recommandation',
      'suggestion',
      'surprise',
      'specialite',
      'best seller',
      'populaire',
      'que prendre',
      'qu est ce que tu me conseilles',
      'un truc bon',
      'j ai faim',
      'quel plat',
      'meilleur',
    ],
    'budget': [
      'budget',
      'j ai',
      'je peux',
      'combien je peux',
      'pas cher',
      'petit budget',
      'avec',
      'pour',
      'fcfa',
      'f cfa',
    ],
    'pizza_sur_mesure': [
      'pizza sur mesure',
      'composer',
      'personnaliser',
      'ma pizza',
      'atelier pizza',
      'creer ma pizza',
      'faire ma pizza',
    ],
    'remerciement': [
      'merci',
      'thanks',
      'super',
      'parfait',
      'top',
      'genial',
      'cool',
      'nickel',
      'ok merci',
    ],
    'contact': [
      'telephone',
      'numero',
      'contact',
      'appeler',
      'joindre',
      'adresse',
      'localisation',
      'ou etes vous',
      'restaurant',
    ],
  };

  /// Synonymes de catégories pour comprendre les demandes courantes
  static const Map<String, List<String>> _categoryAliases = {
    'burgers': [
      'burger',
      'burgers',
      'cheeseburger',
      'hamburger',
      'double cheese',
    ],
    'pizzas': ['pizza', 'pizzas', 'margherita', 'pepperoni', '4 fromages'],
    'tacos': ['tacos', 'taco'],
    'shawarmas': ['shawarma', 'shawarmas', 'chawarma', 'kebab', 'gyros'],
    'hotdogs': ['hot dog', 'hotdog', 'hot-dog', 'hotdogs', 'hot dogs'],
    'salads': ['salade', 'salades', 'cesar', 'grecque', 'cobb', 'healthy'],
    'fries': ['frite', 'frites', 'patate douce', 'potatoes', 'chips'],
    'sandwiches': ['sandwich', 'sandwichs', 'club sandwich', 'grilled cheese'],
    'wraps': ['wrap', 'wraps', 'tortilla'],
    'noodles': ['nouille', 'nouilles', 'ramen', 'pad thai', 'pates', 'wok'],
    'desserts': [
      'dessert',
      'desserts',
      'cheesecake',
      'brownie',
      'donut',
      'churros',
      'sucre',
    ],
    'drinks': [
      'boisson',
      'boissons',
      'limonade',
      'the glace',
      'cafe glace',
      'coca',
      'soda',
      'eau',
    ],
    'breakfast': [
      'petit dejeuner',
      'petit-dejeuner',
      'pancake',
      'pancakes',
      'oeuf',
      'gaufre',
      'waffle',
      'matin',
    ],
    'menus': ['menu', 'menus', 'combo', 'formule', 'plateau', 'pack'],
    'fried_chicken': [
      'poulet',
      'poulet frit',
      'kfc',
      'ailes',
      'tenders',
      'pilons',
      'chicken',
      'poulet croustillant',
    ],
    'ice_cream': ['glace', 'glaces', 'cornet', 'sundae', 'ice cream', 'coupe'],
    'fruit_juices': [
      'jus',
      'jus de fruit',
      'orange',
      'mangue',
      'pasteque',
      'watermelon',
      'jus frais',
    ],
    'milkshakes': [
      'milkshake',
      'milk shake',
      'shake',
      'fruits rouges',
      'vanille',
      'banane',
    ],
  };

  static const Set<String> _stopWords = {
    'avec',
    'pour',
    'dans',
    'une',
    'des',
    'les',
    'mon',
    'ma',
    'mes',
    'est',
    'que',
    'qui',
    'quoi',
    'sur',
    'par',
    'pas',
    'plus',
    'bien',
    'tres',
    'bon',
    'bonne',
    'svp',
    'stp',
    'please',
    'fcfa',
    'de',
    'du',
    'le',
    'la',
    'un',
    'et',
    'ou',
    'je',
    'tu',
    'il',
    'on',
    'nous',
    'vous',
    'ils',
    'ce',
    'cette',
    'ces',
    'au',
    'aux',
    'en',
    'se',
    'sa',
    'son',
    'leur',
    'leurs',
    'y',
    'a',
    'ai',
    'as',
    'avons',
    'avez',
    'ont',
    'suis',
    'es',
    'sommes',
    'etes',
    'sont',
    'voudrais',
    'veux',
    'peux',
    'puis',
    'fait',
    'faire',
    'prendre',
    'prends',
    'donne',
    'donnez',
    'moi',
    'commander',
    'commande',
    'ajouter',
    'ajoute',
    'acheter',
    'achete',
    'manger',
    'boire',
    'avoir',
    "s'il",
    'plait',
  };

  static String formatCfa(int v) => v.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]} ',
  );

  static String _norm(String s) {
    var t = s.toLowerCase();
    const accents = {
      'à': 'a',
      'â': 'a',
      'ä': 'a',
      'á': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'î': 'i',
      'ï': 'i',
      'í': 'i',
      'ô': 'o',
      'ö': 'o',
      'ó': 'o',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ú': 'u',
      'ç': 'c',
      'ñ': 'n',
      'œ': 'oe',
      'æ': 'ae',
    };
    accents.forEach((k, v) => t = t.replaceAll(k, v));
    t = t.replaceAll(RegExp(r"[^a-z0-9\s]"), ' ');
    return t.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String? _detectIntent(String q) {
    String? best;
    int bestScore = 0;
    _trainingExamples.forEach((intent, examples) {
      int score = 0;
      for (final ex in examples) {
        if (q == ex) {
          score += 6;
        } else if (q.contains(ex)) {
          score += 3;
        } else {
          for (final tok in ex.split(' ')) {
            if (tok.length >= 4 && q.contains(tok)) score += 1;
          }
        }
      }
      if (score > bestScore) {
        bestScore = score;
        best = intent;
      }
    });
    return bestScore >= 2 ? best : null;
  }

  static double _scoreDish(FastDish d, String q, List<String> tokens) {
    final nameN = _norm(d.name);
    final descN = _norm(d.description);
    final cat = categoryById(d.categoryId);
    final catN = _norm(cat?.name ?? '');

    double s = 0;
    if (q.contains(nameN)) s += 10;
    for (final t in tokens) {
      if (nameN.contains(t)) {
        s += 4;
      } else if (descN.contains(t)) {
        s += 2;
      } else if (catN.contains(t)) {
        s += 2.5;
      }
    }
    if (d.badge.isNotEmpty) s += 0.5;
    return s;
  }

  static List<String> _tokens(String q) => q
      .split(' ')
      .where((t) => t.length >= 3 && !_stopWords.contains(t))
      .toList();

  static FastDish? _findDish(String q) {
    final tokens = _tokens(q);
    FastDish? best;
    double bestScore = 0;
    for (final d in FastFoodDishes.all) {
      final s = _scoreDish(d, q, tokens);
      if (s > bestScore) {
        bestScore = s;
        best = d;
      }
    }
    return bestScore >= 3 ? best : null;
  }

  static FastDish? _closestDish(String q) {
    final tokens = _tokens(q);
    if (tokens.isEmpty) return null;
    FastDish? best;
    double bestScore = 0;
    for (final d in FastFoodDishes.all) {
      final s = _scoreDish(d, q, tokens);
      if (s > bestScore) {
        bestScore = s;
        best = d;
      }
    }
    return bestScore >= 1 ? best : null;
  }

  static FoodCategory? _findCategory(String q) {
    for (final entry in _categoryAliases.entries) {
      for (final alias in entry.value) {
        if (q.contains(alias)) {
          return categoryById(entry.key);
        }
      }
    }
    for (final c in allCategories) {
      final cn = _norm(c.name);
      if (cn.isNotEmpty && q.contains(cn)) return c;
    }
    return null;
  }

  static FastDish? _bestDishOfCategory(String categoryId, {String? excludeId}) {
    final list = FastFoodDishes.byCategory(categoryId)
        .where((d) => d.id != excludeId)
        .toList();
    if (list.isEmpty) return null;
    list.sort((a, b) {
      final ba = a.badge.isNotEmpty ? 1 : 0;
      final bb = b.badge.isNotEmpty ? 1 : 0;
      return bb.compareTo(ba);
    });
    return list.first;
  }

  static int? _extractBudget(String raw) {
    var s = raw;
    for (int i = 0; i < 3; i++) {
      s = s.replaceAllMapped(RegExp(r'(\d)\s+(\d)'), (m) => '${m[1]}${m[2]}');
    }
    final matches = RegExp(r'\d{3,6}').allMatches(s);
    for (final m in matches) {
      final v = int.tryParse(m.group(0)!);
      if (v != null && v >= 500 && v <= 60000) return v;
    }
    return null;
  }

  static int _extractQty(String q) {
    const words = {
      'un': 1,
      'une': 1,
      'deux': 2,
      'trois': 3,
      'quatre': 4,
      'cinq': 5,
    };
    for (final e in words.entries) {
      if (q.contains(' ${e.key} ') || q.startsWith('${e.key} ')) {
        return e.value;
      }
    }
    final m = RegExp(r'\b([1-9])\s*(x|fois)?\b').firstMatch(q);
    if (m != null) {
      final v = int.tryParse(m.group(1)!);
      if (v != null && v <= 9) return v;
    }
    return 1;
  }

  static Future<void> _logUnknown(String q) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_unknownKey) ?? [];
      if (q.length > 2 && !list.contains(q) && list.length < 200) {
        list.add(q);
        await prefs.setStringList(_unknownKey, list);
      }
    } catch (_) {}
  }

  /// Permet de revoir les questions non comprises pour enrichir l'entraînement
  static Future<List<String>> unknownQueries() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_unknownKey) ?? [];
  }

  static Future<void> clearUnknownQueries() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_unknownKey);
  }

  // ================= POINT D'ENTRÉE =================
  static Future<AiReply> answer(
    String raw, {
    List<String> history = const [],
  }) async {
    final q = _norm(raw);
    if (q.isEmpty) {
      return const AiReply('Dites-moi ce qui vous ferait plaisir 😊');
    }

    // 1) Option IA générative cloud (Gemini) si clé fournie
    if (_geminiKey.isNotEmpty) {
      try {
        final cloud = await _askGemini(raw, history);
        if (cloud != null && cloud.trim().isNotEmpty) {
          return AiReply(cloud.trim());
        }
      } catch (e) {
        debugPrint('ChefAiEngine cloud error: $e');
      }
    }

    // 2) Moteur local (toujours disponible hors-ligne)
    return _localAnswer(raw, q);
  }

  static Future<String?> _askGemini(String raw, List<String> history) async {
    final menu = FastFoodDishes.all
        .take(40)
        .map((d) => '${d.name} (${d.priceCfa} FCFA)')
        .join(', ');

    final system =
        '''Tu es Chef Cox, assistant virtuel du restaurant fast-food "Cox & Bros" à Lomé (Togo).
Réponds toujours en français, de façon chaleureuse, concise (max 3 phrases), avec au plus 2 emojis.
Tu connais la carte : 18 catégories, 72 plats. Exemples : $menu.
Règles : livraison 500 FCFA jusqu'à 3 km puis +200 FCFA/km, offerte dès 10 000 FCFA d'achat sur Lomé ; retrait sur place gratuit ; paiement Mixx By Yas, Moov Money, carte bancaire via Kkiapay ; promos : -20% sur les pizzas de 18h à 20h ; ouvert 7j/7 de 10h à 23h.
Ne promets jamais de prix hors carte, ne donne pas de conseils médicaux, et pour toute allergie invite à préciser à la commande.
Si la demande est ambiguë, pose une question courte pour préciser.''';

    final recent = history.length > 6
        ? history.sublist(history.length - 6)
        : history;
    final prompt = recent.isEmpty
        ? raw
        : 'Historique récent : ${recent.join(' | ')}\nClient : $raw';

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/'
      'gemini-1.5-flash:generateContent?key=$_geminiKey',
    );

    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'system_instruction': {
          'parts': [
            {'text': system},
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': prompt},
            ],
          },
        ],
        'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 180},
      }),
    );

    if (res.statusCode != 200) return null;
    final data = jsonDecode(res.body);
    final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
    return text?.toString();
  }

  // ================= MOTEUR LOCAL =================
  static AiReply _localAnswer(String raw, String q) {
    final profile = AuthManager.instance.profile;
    final firstName = (profile?.fullName.trim().isNotEmpty ?? false)
        ? profile!.fullName.trim().split(RegExp(r'\s+')).first
        : '';
    final wallet = profile?.walletCfa ?? 0;
    final orders = OrderHistoryManager.instance.orders;
    final cart = CartManager.instance;

    final intent = _detectIntent(q);

    // ---- Pizza sur mesure (priorité avant l'ajout générique) ----
    if (q.contains('sur mesure') ||
        q.contains('composer') ||
        q.contains('personnaliser') ||
        q.contains('atelier pizza') ||
        intent == 'pizza_sur_mesure') {
      return const AiReply(
        'Excellente idée ! Ouvrez l’Atelier Pizza : pâte artisanale et 18 condiments prestigieux à composer selon vos envies.',
        action: 'pizza',
        actionLabel: 'Composer ma pizza',
      );
    }

    // ---- Retirer / vider le panier ----
    if (q.contains('vide') ||
        q.contains('supprime') ||
        q.contains('enleve') ||
        q.contains('retire')) {
      if (q.contains('tout') || q.contains('panier')) {
        if (cart.isEmpty) {
          return const AiReply('Votre panier est déjà vide.');
        }
        cart.clear();
        return const AiReply('🧺 Votre panier a été vidé.');
      }
      final dish = _findDish(q);
      if (dish != null) {
        final match = cart.items.where(
          (e) => e.id == dish.id || e.title == dish.name,
        );
        if (match.isNotEmpty) {
          final item = match.first;
          cart.removeItem(item.id, item.subtitle);
          return AiReply(
            '🗑️ ${dish.name} retiré du panier. Total actuel : ${formatCfa(cart.totalCfa)} FCFA.',
            action: cart.isEmpty ? null : 'checkout',
            actionLabel: cart.isEmpty ? null : 'Voir le panier',
          );
        }
        return AiReply('${dish.name} n’est pas dans votre panier.');
      }
      return const AiReply(
        'Dites-moi quel plat retirer, par exemple « retire le cheeseburger ».',
      );
    }

    // ---- Ajout au panier ----
    final addVerb = RegExp(
      r'\b(ajoute|ajouter|je veux|je prends|prends|donne moi|commande moi)\b',
    ).hasMatch(q);
    if (addVerb) {
      final dish = _findDish(q);
      if (dish != null) {
        final qty = _extractQty(q);
        final cat = categoryById(dish.categoryId);
        cart.addItem(
          id: dish.id,
          title: dish.name,
          subtitle: cat?.name ?? 'Menu',
          unitPriceCfa: dish.priceCfa,
          imageAsset: dish.imageAsset,
          quantity: qty,
        );
        _lastDishId = dish.id;
        _lastCategoryId = dish.categoryId;
        return AiReply(
          '✅ ${dish.name} x$qty ajouté au panier (${formatCfa(dish.priceCfa * qty)} FCFA).\nTotal du panier : ${formatCfa(cart.totalCfa)} FCFA.',
          action: 'checkout',
          actionLabel: 'Finaliser la commande',
        );
      }
    }

    // ---- Salutation ----
    if (intent == 'salutation') {
      final hello = firstName.isEmpty ? 'Bonjour' : 'Bonjour $firstName';
      final walletTxt = profile != null
          ? ' Votre portefeuille : ${formatCfa(wallet.toInt())} FCFA.'
          : '';
      return AiReply(
        '$hello ! 👋 Je suis Chef Cox 🤖, votre assistant culinaire.$walletTxt\nEnvie d’une pizza sur mesure, d’un conseil du chef ou de voir les promos ?',
        action: 'menu',
        actionLabel: 'Voir le menu',
      );
    }

    // ---- Remerciement ----
    if (intent == 'remerciement') {
      return AiReply(
        'Avec plaisir ${firstName.isEmpty ? '' : firstName} ! 😊 Bon appétit avec Cox & Bros.',
      );
    }

    // ---- Budget explicite ----
    final budget = _extractBudget(q);
    if (budget != null &&
        (q.contains('j ai') ||
            q.contains('budget') ||
            q.contains('pour') ||
            q.contains('avec') ||
            q.contains('je peux'))) {
      final affordable =
          FastFoodDishes.all.where((d) => d.priceCfa <= budget).toList()
            ..sort((a, b) => b.priceCfa.compareTo(a.priceCfa));
      if (affordable.isEmpty) {
        final cheapest = [...FastFoodDishes.all]
          ..sort((a, b) => a.priceCfa.compareTo(b.priceCfa));
        final d = cheapest.first;
        return AiReply(
          'Avec ${formatCfa(budget)} FCFA, le plus accessible est ${d.name} à ${formatCfa(d.priceCfa)} FCFA.',
          action: 'add:${d.id}',
          actionLabel: 'Ajouter ${d.name.split(' ').first}',
        );
      }
      final picks = affordable.take(3).toList();
      final lines = picks
          .map((d) => '• ${d.name} — ${formatCfa(d.priceCfa)} FCFA')
          .join('\n');
      return AiReply(
        'Pour ${formatCfa(budget)} FCFA, voici mes suggestions :\n$lines',
        action: 'add:${picks.first.id}',
        actionLabel: 'Ajouter ${picks.first.name.split(' ').first}',
      );
    }

    // ---- Promotions ----
    if (intent == 'promo') {
      return const AiReply(
        '🔥 Promo du jour : -20% sur toutes les pizzas de 18h à 20h.\n🚚 Livraison offerte dès 10 000 FCFA d’achat sur Lomé.',
        action: 'menu',
        actionLabel: 'Voir les plats en promo',
      );
    }

    // ---- Livraison / horaires / adresse ----
    if (intent == 'livraison' || q.contains('combien de temps')) {
      return const AiReply(
        '🛵 Nous livrons à Lomé et environs, 7j/7 de 10h à 23h.\nFrais : 500 FCFA jusqu’à 3 km, puis +200 FCFA par km supplémentaire. Livraison offerte dès 10 000 FCFA d’achat.\nRetrait sur place gratuit à Agoè-Nyivé.',
      );
    }

    // ---- Paiement ----
    if (intent == 'paiement') {
      return const AiReply(
        '💳 Paiement 100% sécurisé par Kkiapay : Mixx By Yas, Moov Money ou carte bancaire (Visa / Mastercard).',
      );
    }

    // ---- Contact ----
    if (intent == 'contact' ||
        q.contains('numero') ||
        q.contains('telephone')) {
      return const AiReply(
        '📍 Restaurant Cox & Bros, Agoè-Nyivé, Lomé.\n📞 +228 91 86 35 29 — service client & commandes.',
      );
    }

    // ---- Allergies / régimes ----
    if (intent == 'allergie') {
      final veg = FastFoodDishes.all
          .where(
            (d) =>
                _norm('${d.name} ${d.description}').contains('veget') ||
                _norm(d.name).contains('falafel') ||
                _norm(d.name).contains('salade') ||
                _norm(d.name).contains('wrap aux legumes'),
          )
          .take(4)
          .toList();
      final vegList = veg.isEmpty
          ? ''
          : '\nOptions végétariennes : ${veg.map((d) => '${d.name} (${formatCfa(d.priceCfa)} F)').join(', ')}.';
      return AiReply(
        '⚠️ Nos plats peuvent contenir gluten, lactose ou fruits à coque. Précisez vos allergies à la commande ou contactez-nous.$vegList',
      );
    }

    // ---- Panier ----
    if (intent == 'panier' ||
        q.contains('combien je dois') ||
        q.contains('mon panier')) {
      if (cart.isEmpty) {
        return const AiReply(
          'Votre panier est vide pour l’instant. Ajoutez un plat depuis la carte ou demandez-moi une suggestion !',
          action: 'menu',
          actionLabel: 'Voir le menu',
        );
      }
      final items = cart.items;
      final head = items
          .take(3)
          .map((e) => '• ${e.title} x${e.quantity}')
          .join('\n');
      final more = items.length > 3
          ? '\n… et ${items.length - 3} autre(s) article(s).'
          : '';
      return AiReply(
        '🛒 Votre panier ($head$more)\nTotal : ${formatCfa(cart.totalCfa)} FCFA.',
        action: 'checkout',
        actionLabel: 'Finaliser la commande',
      );
    }

    // ---- Commander / Payer ----
    if (intent == 'commander') {
      if (cart.isEmpty) {
        return const AiReply(
          'Votre panier est vide. Choisissez d’abord un plat dans le menu.',
          action: 'menu',
          actionLabel: 'Voir le menu',
        );
      }
      return AiReply(
        '🧾 Total à régler : ${formatCfa(cart.totalCfa)} FCFA.\nVous pouvez finaliser le paiement sécurisé dès maintenant.',
        action: 'checkout',
        actionLabel: 'Payer ${formatCfa(cart.totalCfa)} FCFA',
      );
    }

    // ---- Voir la carte / menu ----
    if (intent == 'menu' ||
        q.contains('que proposez') ||
        q.contains('a manger')) {
      return AiReply(
        'Nous avons 18 catégories : Burgers, Pizzas, Tacos, Shawarmas, Hot-dogs, Salades, Frites, Sandwichs, Wraps, Nouilles, Desserts, Boissons, Petits-déjeuners, Menus & Combos, Poulet frit, Glaces, Jus de fruits et Milk-shakes.\nDites-moi ce qui vous tente !',
        action: 'menu',
        actionLabel: 'Ouvrir la carte',
      );
    }

    // ---- « Autre chose » dans la même catégorie ----
    if ((q.contains('autre') || q.contains('encore')) &&
        _lastCategoryId != null) {
      final d = _bestDishOfCategory(_lastCategoryId!, excludeId: _lastDishId);
      if (d != null) {
        _lastDishId = d.id;
        final cat = categoryById(d.categoryId);
        return AiReply(
          'Autre suggestion côté ${cat?.name ?? 'menu'} : ${d.name} (${formatCfa(d.priceCfa)} FCFA) — ${d.description}',
          action: 'add:${d.id}',
          actionLabel: 'Ajouter ${d.name.split(' ').first}',
        );
      }
    }

    // ---- Recherche d'un plat précis ----
    final dish = _findDish(q);
    if (dish != null) {
      _lastDishId = dish.id;
      _lastCategoryId = dish.categoryId;
      final cat = categoryById(dish.categoryId);
      return AiReply(
        '${dish.name} (${cat?.name ?? ''}) — ${formatCfa(dish.priceCfa)} FCFA.\n${dish.description}\nVoulez-vous l’ajouter au panier ?',
        action: 'add:${dish.id}',
        actionLabel: 'Ajouter ${dish.name.split(' ').first}',
      );
    }

    // ---- Recherche d'une catégorie ----
    final cat = _findCategory(q);
    if (cat != null) {
      final best = _bestDishOfCategory(cat.id);
      if (best != null) {
        _lastDishId = best.id;
        _lastCategoryId = cat.id;
        return AiReply(
          'Côté ${cat.name}, je vous recommande ${best.name} (${formatCfa(best.priceCfa)} FCFA) — ${best.description}',
          action: 'add:${best.id}',
          actionLabel: 'Ajouter ${best.name.split(' ').first}',
        );
      }
    }

    // ---- Recommandation / surprise ----
    if (intent == 'recommandation' ||
        q.contains('faim') ||
        q.contains('surprise')) {
      final rnd = Random();
      final pool = FastFoodDishes.all.where((d) => d.badge.isNotEmpty).toList();
      final dishPick = pool.isNotEmpty
          ? pool[rnd.nextInt(pool.length)]
          : FastFoodDishes.all[rnd.nextInt(FastFoodDishes.all.length)];
      final drink =
          _bestDishOfCategory('drinks') ?? _bestDishOfCategory('fruit_juices');
      _lastDishId = dishPick.id;
      _lastCategoryId = dishPick.categoryId;
      final drinkTxt = drink != null
          ? '\nAccord parfait avec ${drink.name} (${formatCfa(drink.priceCfa)} FCFA).'
          : '';
      return AiReply(
        'Je vous conseille ${dishPick.name} (${formatCfa(dishPick.priceCfa)} FCFA) — ${dishPick.description}.$drinkTxt',
        action: 'add:${dishPick.id}',
        actionLabel: 'Ajouter ${dishPick.name.split(' ').first}',
      );
    }

    // ---- Rappel dernière commande ----
    if (q.contains('derniere') || q.contains('habituel')) {
      if (orders.isEmpty) {
        return const AiReply(
          'Vous n’avez pas encore de commande enregistrée. Que souhaitez-vous découvrir ?',
          action: 'menu',
          actionLabel: 'Voir le menu',
        );
      }
      final last = orders.first;
      return AiReply(
        'Votre dernière commande : ${last.productSummary} (${formatCfa(last.totalCfa)} FCFA). Souhaitez-vous la reprendre ?',
        action: 'menu',
        actionLabel: 'Voir le menu',
      );
    }

    // ---- Repli intelligent : suggestion proche + journal d'apprentissage ----
    final close = _closestDish(q);
    if (close != null) {
      _lastDishId = close.id;
      _lastCategoryId = close.categoryId;
      return AiReply(
        'Je n’ai pas tout compris, mais je peux vous proposer ${close.name} (${formatCfa(close.priceCfa)} FCFA) — ${close.description}\nVoulez-vous l’ajouter au panier ?',
        action: 'add:${close.id}',
        actionLabel: 'Ajouter ${close.name.split(' ').first}',
      );
    }

    // ---- AUTO-APPRENTISSAGE : alias appris & clarification intelligente ----
    final learned = AutoLearningBrain.instance.matchQuery(q);
    if (learned != null) {
      if (learned.isCategory) {
        final best = _bestDishOfCategory(learned.targetId);
        if (best != null) {
          final cat = categoryById(learned.targetId);
          _lastDishId = best.id;
          _lastCategoryId = best.categoryId;
          return AiReply(
            'D’après vos habitudes, côté ${cat?.name ?? 'menu'} je vous propose ${best.name} (${formatCfa(best.priceCfa)} FCFA) — ${best.description}',
            action: 'add:${best.id}',
            actionLabel: 'Ajouter ${best.name.split(' ').first}',
          );
        }
      } else {
        final matches = FastFoodDishes.all.where(
          (d) => d.id == learned.targetId,
        );
        if (matches.isNotEmpty) {
          final dish = matches.first;
          _lastDishId = dish.id;
          _lastCategoryId = dish.categoryId;
          return AiReply(
            'Je pense que vous cherchez ${dish.name} (${formatCfa(dish.priceCfa)} FCFA).\n${dish.description}',
            action: 'add:${dish.id}',
            actionLabel: 'Ajouter ${dish.name.split(' ').first}',
          );
        }
      }
    }

    // Si incompris : proposer le meilleur candidat pour apprendre en 1 tap
    final fallbackTokens = _tokens(q);
    if (fallbackTokens.isNotEmpty) {
      final scored =
          FastFoodDishes.all
              .map((d) => MapEntry(d, _scoreDish(d, q, fallbackTokens)))
              .where((e) => e.value > 0)
              .toList()
            ..sort((a, b) => b.value.compareTo(a.value));
      if (scored.isNotEmpty) {
        final top = scored.first.key;
        _lastDishId = top.id;
        _lastCategoryId = top.categoryId;
        return AiReply(
          'Je n’ai pas tout compris, mais je vous propose ${top.name} (${formatCfa(top.priceCfa)} FCFA). Est-ce ce que vous cherchiez ?',
          action: 'add:${top.id}',
          actionLabel: 'Oui, ajouter ${top.name.split(' ').first}',
        );
      }
    }

    _logUnknown(q);
    return const AiReply(
      'Je peux vous aider pour : composer une pizza sur mesure, choisir un plat selon votre budget, consulter votre panier, connaître les promos, les frais de livraison ou les moyens de paiement.',
    );
  }
}
