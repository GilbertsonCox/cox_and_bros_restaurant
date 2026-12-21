import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:animate_do/animate_do.dart';

import '../models/app_models.dart';
import '../models/fast_food_dishes.dart';
import '../theme/app_colors.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/pending_order_banner.dart';
import 'checkout_flow.dart';
import 'food_image_viewer.dart';
import 'pizza_builder.dart';
import '../widgets/cox_bros_prestige_logo.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _query = '';

  List<FoodCategory> get _cats {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return allCategories;
    return allCategories
        .where(
          (c) =>
              c.name.toLowerCase().contains(q) ||
              c.description.toLowerCase().contains(q),
        )
        .toList();
  }

  List<String> _imageCandidatesForCategory(FoodCategory cat) {
    final dishes = FastFoodDishes.byCategory(cat.id);
    return [cat.imageAsset, ...dishes.map((d) => d.imageAsset)];
  }

  @override
  Widget build(BuildContext context) {
    final cats = _cats;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0E),
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            CoxBrosPrestigeLogo(size: 42, showMotto: false),
            SizedBox(width: 10),
            Text(
              'COX & BROS',
              style: TextStyle(
                color: AppColors.cream,
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF211612), AppColors.bg, Color(0xFF0C0807)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Notre carte',
                          style: TextStyle(
                            color: AppColors.cream,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '18 catégories · 72 spécialités',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        LiquidGlassCard(
                          radius: 16,
                          padding: EdgeInsets.zero,
                          child: TextField(
                            onChanged: (v) => setState(() => _query = v),
                            style: const TextStyle(color: AppColors.cream),
                            decoration: const InputDecoration(
                              hintText: 'Rechercher un burger, un tacos...',
                              hintStyle: TextStyle(color: Colors.white38),
                              prefixIcon: Icon(
                                Icons.search,
                                color: AppColors.gold,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const PendingOrderBanner(),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                    child: LiquidGlassCard(
                      glowColor: AppColors.gold,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pizza sur mesure',
                                  style: TextStyle(
                                    color: AppColors.gold,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Composez votre pizza ingrédient par ingrédient.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PizzaBuilderScreen(),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Composer',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 130),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.80,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => FadeInUp(
                        duration: Duration(milliseconds: 320 + (i % 5) * 70),
                        child: _CategoryCard(
                          category: cats[i],
                          imageCandidates: _imageCandidatesForCategory(cats[i]),
                        ),
                      ),
                      childCount: cats.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const _CartBar(bottom: 96),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final FoodCategory category;
  final List<String> imageCandidates;

  const _CategoryCard({required this.category, required this.imageCandidates});

  void _openLargeImage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoodImageViewerScreen(
          candidatePaths: imageCandidates,
          title: category.name,
          subtitle: category.description,
          heroTag: 'category_cover_${category.id}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = FastFoodDishes.byCategory(category.id).length;

    return LiquidGlassCard(
      radius: 22,
      padding: EdgeInsets.zero,
      glowColor: AppColors.gold,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CategoryScreen(
            category: category,
            imageCandidates: imageCandidates,
          ),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Hero(
              tag: 'category_cover_${category.id}',
              child: SmartAssetImage(
                candidatePaths: imageCandidates,
                fit: BoxFit.cover,
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.05),
                  Colors.black.withValues(alpha: 0.35),
                  Colors.black.withValues(alpha: 0.88),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 10,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    '$count plats',
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Petit bouton pour agrandir la photo sans entrer dans la catégorie
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () => _openLargeImage(context),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                child: const Icon(
                  Icons.zoom_out_map_rounded,
                  color: AppColors.gold,
                  size: 15,
                ),
              ),
            ),
          ),
          Positioned(
            left: 10,
            right: 10,
            bottom: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: const TextStyle(
                    color: AppColors.cream,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryScreen extends StatelessWidget {
  final FoodCategory category;
  final List<String> imageCandidates;

  const CategoryScreen({
    super.key,
    required this.category,
    required this.imageCandidates,
  });

  void _openCategoryCover(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoodImageViewerScreen(
          candidatePaths: imageCandidates,
          title: category.name,
          subtitle: category.description,
          heroTag: 'category_cover_${category.id}',
        ),
      ),
    );
  }

  void _openDishImage(BuildContext context, FastDish dish) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoodImageViewerScreen(
          candidatePaths: [dish.imageAsset, ...imageCandidates],
          title: dish.name,
          subtitle: dish.description,
          priceCfa: dish.priceCfa,
          heroTag: 'dish_${dish.id}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dishes = FastFoodDishes.byCategory(category.id);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          category.name,
          style: const TextStyle(
            color: AppColors.cream,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.cream),
      ),
      body: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 130),
            itemCount: dishes.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) {
                return GestureDetector(
                  onTap: () => _openCategoryCover(context),
                  child: LiquidGlassCard(
                    radius: 22,
                    padding: EdgeInsets.zero,
                    child: SizedBox(
                      height: 170,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Hero(
                            tag: 'category_cover_${category.id}',
                            child: SmartAssetImage(
                              candidatePaths: imageCandidates,
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.85),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 14,
                            bottom: 12,
                            right: 14,
                            child: Text(
                              category.description,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.45),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.35),
                                ),
                              ),
                              child: const Icon(
                                Icons.zoom_out_map_rounded,
                                color: AppColors.gold,
                                size: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final dish = dishes[i - 1];
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: LiquidGlassCard(
                  radius: 20,
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _openDishImage(context, dish),
                        child: Stack(
                          children: [
                            Hero(
                              tag: 'dish_${dish.id}',
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: SmartAssetImage(
                                  candidatePaths: [dish.imageAsset],
                                  width: 84,
                                  height: 84,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 4,
                              bottom: 4,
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
                                  size: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dish.name,
                              style: const TextStyle(
                                color: AppColors.cream,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              dish.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 11.5,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${dish.priceCfa} FCFA',
                                  style: const TextStyle(
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    CartManager.instance.addItem(
                                      id: dish.id,
                                      title: dish.name,
                                      subtitle: category.name,
                                      unitPriceCfa: dish.priceCfa,
                                      imageAsset: dish.imageAsset,
                                    );
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${dish.name} ajouté au panier',
                                          ),
                                          backgroundColor: AppColors.success,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.accent,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'Ajouter',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const _CartBar(bottom: 20),
        ],
      ),
    );
  }
}

class _CartBar extends StatelessWidget {
  final double bottom;
  const _CartBar({required this.bottom});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: bottom,
      child: AnimatedBuilder(
        animation: CartManager.instance,
        builder: (_, _) {
          if (CartManager.instance.isEmpty) return const SizedBox.shrink();
          final count = CartManager.instance.itemCount;
          final total = CartManager.instance.totalCfa;
          return LiquidGlassCard(
            radius: 22,
            glowColor: AppColors.gold,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CheckoutScreen(
                  totalPrice: CartManager.instance.totalCfa.toDouble(),
                ),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.shopping_bag, color: AppColors.gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$count article${count > 1 ? 's' : ''}',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '$total FCFA',
                        style: const TextStyle(
                          color: AppColors.cream,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CheckoutScreen(
                        totalPrice: CartManager.instance.totalCfa.toDouble(),
                      ),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Commander',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
