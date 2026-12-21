import 'package:material_ui/material_ui.dart';
import 'package:animate_do/animate_do.dart';

import '../theme/app_colors.dart';
import 'food_image_preview.dart';
import 'liquid_glass.dart';

/// Filtre naturel : baisse la luminosité et neutralise le voile jaune
const ColorFilter _satFilter = ColorFilter.matrix(<double>[
  0.90,
  0.00,
  0.00,
  0,
  -8,
  0.00,
  0.91,
  0.00,
  0,
  -6,
  0.00,
  0.00,
  1.02,
  0,
  -2,
  0.00,
  0.00,
  0.00,
  1,
  0,
]);

class HomeClientSection extends StatelessWidget {
  const HomeClientSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title('Annonces & Promotions'),
        const AnnouncementsCarousel(),
        const SizedBox(height: 18),
        _title('Publicités'),
        const _AdBanners(),
        const SizedBox(height: 18),
        _title('Jeu de réflexion'),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: BrainTeaserGame(),
        ),
      ],
    );
  }

  Widget _title(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
    child: Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.gold,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          t,
          style: const TextStyle(
            color: AppColors.cream,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}

class AnnouncementsCarousel extends StatelessWidget {
  const AnnouncementsCarousel({super.key});

  static const _items = [
    (
      ' Promo du jour',
      '-20% sur toutes les pizzas de 18h à 20h',
      'assets/fast_food_catalog/pizza_pepperoni.jpg',
    ),
    (
      ' Nouveau Burger',
      'Découvrez le Double Cheese Signature',
      'assets/fast_food_catalog/burgers_double_burger_avec_fromage.jpg',
    ),
    (
      ' Livraison offerte',
      'Dès 10 000 FCFA d’achat sur Lomé',
      'assets/fast_food_catalog/menus_formule_burger_frites.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 165,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final it = _items[i];
          return FadeInRight(
            duration: Duration(milliseconds: 400 + i * 120),
            child: SizedBox(
              width: 255,
              child: GestureDetector(
                onTap: () => showFoodImagePreview(
                  context,
                  candidatePaths: [it.$3],
                  title: it.$1,
                  subtitle: it.$2,
                ),
                child: LiquidGlassCard(
                  radius: 20,
                  padding: EdgeInsets.zero,
                  glowColor: AppColors.gold,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColorFiltered(
                        colorFilter: _satFilter,
                        child: SmartAssetImage(
                          candidatePaths: [it.$3],
                          fit: BoxFit.cover,
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.18),
                              Colors.black.withValues(alpha: 0.55),
                              const Color(0xFF08090D).withValues(alpha: 0.96),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Icon(
                            Icons.zoom_in_rounded,
                            color: AppColors.gold,
                            size: 14,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              it.$1,
                              style: const TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              it.$2,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AdBanners extends StatelessWidget {
  const _AdBanners();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Expanded(
            child: _adCard(
              context,
              'Pack KFC',
              'Dès 4 500 FCFA',
              'assets/fast_food_catalog/fried_chicken_ailes_poulet_croustillantes.jpg',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _adCard(
              context,
              'Boissons fraîches',
              'Dès 800 FCFA',
              'assets/fast_food_catalog/drinks_limonade_fraiche.jpg',
            ),
          ),
        ],
      ),
    );
  }

  Widget _adCard(BuildContext context, String title, String sub, String img) {
    return GestureDetector(
      onTap: () => showFoodImagePreview(
        context,
        candidatePaths: [img],
        title: title,
        subtitle: sub,
      ),
      child: SizedBox(
        height: 125,
        child: LiquidGlassCard(
          radius: 18,
          padding: EdgeInsets.zero,
          glowColor: AppColors.accent,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColorFiltered(
                colorFilter: _satFilter,
                child: SmartAssetImage(
                  candidatePaths: [img],
                  fit: BoxFit.cover,
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.15),
                      const Color(0xFF08090D).withValues(alpha: 0.90),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Icon(
                    Icons.zoom_in_rounded,
                    color: AppColors.gold,
                    size: 12,
                  ),
                ),
              ),
              Positioned(
                left: 10,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.cream,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      sub,
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ], // <-- C'est ce crochet qui manquait
          ),
        ),
      ),
    );
  }
}

class _Quiz {
  final String question;
  final List<String> options;
  final int correct;
  const _Quiz(this.question, this.options, this.correct);
}

class BrainTeaserGame extends StatefulWidget {
  const BrainTeaserGame({super.key});

  @override
  State<BrainTeaserGame> createState() => _BrainTeaserGameState();
}

class _BrainTeaserGameState extends State<BrainTeaserGame> {
  static const _quizzes = [
    _Quiz('Combien font 5 + 3 × 2 ?', ['11', '16', '13', '10'], 0),
    _Quiz('Prochain nombre : 2, 4, 8, 16, ?', ['24', '32', '20', '64'], 1),
    _Quiz('Un livre coûte 10 F + la moitié de son prix. Combien coûte-t-il ?', [
      '15 F',
      '20 F',
      '10 F',
      '30 F',
    ], 1),
    _Quiz('Combien de mois ont 28 jours ?', ['1', '2', 'Tous', 'Aucun'], 2),
  ];

  int _index = 0;
  int? _selected;
  int _score = 0;

  void _next() {
    setState(() {
      _index = (_index + 1) % _quizzes.length;
      _selected = null;
    });
  }

  void _answer(int i) {
    if (_selected != null) return;
    setState(() {
      _selected = i;
      if (i == _quizzes[_index].correct) _score++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = _quizzes[_index];
    return LiquidGlassCard(
      radius: 22,
      glowColor: AppColors.gold,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.psychology_rounded,
                    color: AppColors.gold,
                    size: 18,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Brain Teaser',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Score : $_score',
                  style: const TextStyle(
                    color: AppColors.cream,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            q.question,
            style: const TextStyle(
              color: AppColors.cream,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(q.options.length, (i) {
              final isSelected = _selected == i;
              final isCorrect = i == q.correct;
              Color? bg;
              if (_selected != null) {
                if (isCorrect) {
                  bg = Colors.green;
                } else if (isSelected) {
                  bg = Colors.redAccent;
                }
              }
              return GestureDetector(
                onTap: () => _answer(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: bg ?? Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Text(
                    q.options[i],
                    style: const TextStyle(
                      color: AppColors.cream,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (_selected != null)
                Text(
                  _selected == q.correct
                      ? ' Bonne réponse !'
                      : ' Mauvaise réponse',
                  style: TextStyle(
                    color: _selected == q.correct
                        ? Colors.greenAccent
                        : Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                )
              else
                const SizedBox.shrink(),
              TextButton(
                onPressed: _next,
                child: const Text(
                  'Question suivante',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
