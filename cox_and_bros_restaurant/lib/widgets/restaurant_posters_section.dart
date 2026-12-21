import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'food_image_preview.dart';
import 'liquid_glass.dart';

class RestaurantPostersSection extends StatelessWidget {
  const RestaurantPostersSection({super.key});

  static const List<Map<String, String>> _posters = [
    {
      'title': 'MENU FAMILLE XXL',
      'subtitle': '4 Burgers + 4 Frites + 4 Boissons · Dès 12 000 FCFA',
      'tag': 'AFFICHE OFFICIELLE',
      'image': 'assets/fast_food_catalog/menus_poulet_frit_frites_salade.jpg',
    },
    {
      'title': 'SOIRÉE PIZZA ARTISANALE',
      'subtitle': '-20% sur toutes les pizzas de 18h à 21h',
      'tag': 'CAMPAGNE DU SOIR',
      'image': 'assets/fast_food_catalog/pizza_pepperoni.jpg',
    },
    {
      'title': 'NOUVEAU DOUBLE CHEESE',
      'subtitle': 'Double steak charolais & cheddar fondu · 4 000 FCFA',
      'tag': 'NOUVEAUTÉ',
      'image':
          'assets/fast_food_catalog/burgers_double_burger_avec_fromage.jpg',
    },
    {
      'title': 'PACK POULET CROUSTILLANT',
      'subtitle': 'Ailes & tenders marinés maison · Dès 4 500 FCFA',
      'tag': 'BEST-SELLER',
      'image': 'assets/fast_food_catalog/fried_chicken_ailes_poulet_croustillantes.jpg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.campaign_rounded,
                    color: AppColors.champagne,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Affiches Publicitaires',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'ESPACE AFFICHAGE',
                  style: TextStyle(
                    color: AppColors.champagne,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 218,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            itemCount: _posters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, i) {
              final p = _posters[i];
              return GestureDetector(
                onTap: () => showFoodImagePreview(
                  context,
                  candidatePaths: [p['image']!],
                  title: p['title']!,
                  subtitle: '${p['tag']} · ${p['subtitle']}',
                ),
                child: SizedBox(
                  width: 162,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.champagne.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            SmartAssetImage(
                              candidatePaths: [p['image']!],
                              fit: BoxFit.cover,
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.15),
                                    Colors.black.withValues(alpha: 0.45),
                                    AppColors.background.withValues(
                                      alpha: 0.95,
                                    ),
                                  ],
                                  stops: const [0.0, 0.48, 1.0],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.88,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  p['tag']!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 10,
                              right: 10,
                              bottom: 12,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p['title']!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w900,
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    p['subtitle']!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 10.5,
                                      height: 1.25,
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
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
