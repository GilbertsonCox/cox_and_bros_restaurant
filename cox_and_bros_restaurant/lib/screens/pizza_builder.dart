import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:animate_do/animate_do.dart';

import '../models/app_models.dart';
import '../theme/app_colors.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/glass_card.dart';

class _PizzaSize {
  final String id;
  final String label;
  final String diameter;
  final String slices;
  final int priceCfa;
  final double scale;

  const _PizzaSize({
    required this.id,
    required this.label,
    required this.diameter,
    required this.slices,
    required this.priceCfa,
    required this.scale,
  });
}

class _Topping {
  final String id;
  final String name;
  final String origin;
  final String family;
  final int priceCfa;
  final List<String> imageCandidates;

  const _Topping({
    required this.id,
    required this.name,
    required this.origin,
    required this.family,
    required this.priceCfa,
    required this.imageCandidates,
  });
}

class PizzaBuilderScreen extends StatefulWidget {
  const PizzaBuilderScreen({super.key});

  @override
  State<PizzaBuilderScreen> createState() => _PizzaBuilderScreenState();
}

class _PizzaBuilderScreenState extends State<PizzaBuilderScreen> {
  static const String _basePizzaAsset = 'assets/condiments/pate_pizza.png';

  static const List<_PizzaSize> _sizes = [
    _PizzaSize(
      id: 'S',
      label: 'S',
      diameter: '25 cm',
      slices: '4 parts',
      priceCfa: 2500,
      scale: 0.80,
    ),
    _PizzaSize(
      id: 'M',
      label: 'M',
      diameter: '31 cm',
      slices: '6 parts',
      priceCfa: 3000,
      scale: 0.94,
    ),
    _PizzaSize(
      id: 'L',
      label: 'L',
      diameter: '40 cm',
      slices: '8 parts',
      priceCfa: 4000,
      scale: 1.06,
    ),
  ];

  static const List<String> _families = [
    'Tous',
    'Fromages',
    'Viandes & Mer',
    'Légumes',
    'Saveurs',
  ];

  // Les 18 condiments présents dans assets/condiments/
  static const List<_Topping> _toppings = [
    // ---- FROMAGES ----
    _Topping(
      id: 'provolone',
      name: 'Provolone fondant',
      origin: 'Italie · Affiné',
      family: 'Fromages',
      priceCfa: 500,
      imageCandidates: ['assets/condiments/provolone.jpg'],
    ),
    _Topping(
      id: 'parmesan',
      name: 'Parmesan 24 mois',
      origin: 'Copeaux AOP',
      family: 'Fromages',
      priceCfa: 600,
      imageCandidates: ['assets/condiments/parmesan.jpg'],
    ),
    _Topping(
      id: 'gorgonzola',
      name: 'Gorgonzola AOP',
      origin: 'Crémeux & intense',
      family: 'Fromages',
      priceCfa: 650,
      imageCandidates: ['assets/condiments/gorgonzola.jpg'],
    ),
    _Topping(
      id: 'feta',
      name: 'Feta artisanale',
      origin: 'Brebis & chèvre',
      family: 'Fromages',
      priceCfa: 500,
      imageCandidates: ['assets/condiments/feta.jpg'],
    ),

    // ---- VIANDES & MER ----
    _Topping(
      id: 'saucisse_italienne',
      name: 'Saucisse italienne',
      origin: 'Épicée · Séchée',
      family: 'Viandes & Mer',
      priceCfa: 1000,
      imageCandidates: ['assets/condiments/saucisse_italienne.jpg'],
    ),
    _Topping(
      id: 'bacon',
      name: 'Bacon fumé croustillant',
      origin: 'Fumé au bois',
      family: 'Viandes & Mer',
      priceCfa: 700,
      imageCandidates: ['assets/condiments/bacon.jpg'],
    ),
    _Topping(
      id: 'crevettes',
      name: 'Crevettes rosées',
      origin: 'Cuisson minute',
      family: 'Viandes & Mer',
      priceCfa: 1200,
      imageCandidates: ['assets/condiments/crevettes.jpg'],
    ),
    _Topping(
      id: 'anchois',
      name: 'Anchois marinés',
      origin: 'Salés & parfumés',
      family: 'Viandes & Mer',
      priceCfa: 800,
      imageCandidates: ['assets/condiments/anchois.jpg'],
    ),

    // ---- LÉGUMES ----
    _Topping(
      id: 'tomate',
      name: 'Tomates fraîches',
      origin: 'Tranchées du jour',
      family: 'Légumes',
      priceCfa: 250,
      imageCandidates: ['assets/condiments/tomate.jpg'],
    ),
    _Topping(
      id: 'tomates_cerises',
      name: 'Tomates cerises',
      origin: 'Rôties au four',
      family: 'Légumes',
      priceCfa: 350,
      imageCandidates: ['assets/condiments/tomates_cerises.jpg'],
    ),
    _Topping(
      id: 'epinards',
      name: 'Épinards frais',
      origin: 'Jeunes pousses',
      family: 'Légumes',
      priceCfa: 350,
      imageCandidates: ['assets/condiments/epinards.jpg'],
    ),
    _Topping(
      id: 'basilic',
      name: 'Basilic frais',
      origin: 'Feuilles ciselées',
      family: 'Légumes',
      priceCfa: 200,
      imageCandidates: ['assets/condiments/basilic.jpg'],
    ),
    _Topping(
      id: 'ail',
      name: 'Ail rôti',
      origin: 'Douceur confite',
      family: 'Légumes',
      priceCfa: 200,
      imageCandidates: ['assets/condiments/ail.jpg'],
    ),

    // ---- HUILES & SAVEURS ----
    _Topping(
      id: 'pesto',
      name: 'Pesto de basilic',
      origin: 'Pignons & parmesan',
      family: 'Saveurs',
      priceCfa: 450,
      imageCandidates: ['assets/condiments/pesto.jpg'],
    ),
    _Topping(
      id: 'huile_olive',
      name: 'Huile d’olive vierge',
      origin: 'Filet parfumé',
      family: 'Saveurs',
      priceCfa: 150,
      imageCandidates: ['assets/condiments/huile_olive.jpg'],
    ),
    _Topping(
      id: 'piment',
      name: 'Piment doux / épicé',
      origin: 'Touche relevée',
      family: 'Saveurs',
      priceCfa: 200,
      imageCandidates: ['assets/condiments/piment.jpg'],
    ),
    _Topping(
      id: 'miel',
      name: 'Miel crémeux',
      origin: 'Note sucrée-salée',
      family: 'Saveurs',
      priceCfa: 300,
      imageCandidates: ['assets/condiments/miel.jpg'],
    ),
    _Topping(
      id: 'sel',
      name: 'Fleur de sel',
      origin: 'Récolte artisanale',
      family: 'Saveurs',
      priceCfa: 100,
      imageCandidates: ['assets/condiments/sel.jpg'],
    ),
  ];

  _PizzaSize _selectedSize = _sizes[1]; // M par défaut
  String _selectedFamily = 'Tous';
  final Set<String> _selectedToppings = {};

  List<_Topping> get _filteredToppings {
    if (_selectedFamily == 'Tous') return _toppings;
    return _toppings.where((t) => t.family == _selectedFamily).toList();
  }

  int get _totalCfa {
    int sum = _selectedSize.priceCfa;
    for (final t in _toppings) {
      if (_selectedToppings.contains(t.id)) sum += t.priceCfa;
    }
    return sum;
  }

  void _toggleTopping(String id) {
    setState(() {
      if (_selectedToppings.contains(id)) {
        _selectedToppings.remove(id);
      } else {
        _selectedToppings.add(id);
      }
    });
  }

  void _addCustomPizzaToCart() {
    final selectedList = _toppings
        .where((t) => _selectedToppings.contains(t.id))
        .map((t) => t.name.split(' ').first)
        .join(', ');

    final title = 'Pizza sur mesure (${_selectedSize.label})';
    final subtitle = selectedList.isEmpty
        ? 'Base sauce tomate & pâte artisanale'
        : 'Garnitures : $selectedList';

    CartManager.instance.addItem(
      id: 'custom_pizza_${_selectedSize.id}_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      subtitle: subtitle,
      unitPriceCfa: _totalCfa,
      imageAsset: _basePizzaAsset,
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$title ajoutée au panier ($_totalCfa FCFA)'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final activeToppings = _toppings
        .where((t) => _selectedToppings.contains(t.id))
        .toList();
    final displayedToppings = _filteredToppings;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Fond dégradé sombre + halo
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.backgroundSecondary,
                    AppColors.background,
                    const Color(0xFF0B090F),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -90,
            right: -70,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.18),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // ---- EN-TÊTE ----
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: GlassCard(
                          radius: 21,
                          padding: const EdgeInsets.all(10),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: AppColors.white,
                            size: 17,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Atelier Pizza',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.4,
                              ),
                            ),
                            Text(
                              'Pâte artisanale & 18 condiments',
                              style: TextStyle(
                                color: AppColors.champagne,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_selectedToppings.isNotEmpty)
                        TextButton.icon(
                          onPressed: () =>
                              setState(() => _selectedToppings.clear()),
                          icon: const Icon(
                            Icons.restart_alt_rounded,
                            color: Colors.white60,
                            size: 16,
                          ),
                          label: const Text(
                            'Effacer',
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // ---- CORPS DÉFILABLE ----
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 130),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // 1. SCÈNE VISUELLE DE LA PIZZA
                      FadeInDown(
                        duration: const Duration(milliseconds: 450),
                        child: _buildPizzaStage(activeToppings),
                      ),

                      const SizedBox(height: 22),

                      // 2. SÉLECTEUR DE TAILLE
                      _sectionHeader(
                        'TAILLE DE LA PÂTE',
                        'Choisissez le format idéal',
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: _sizes.map((size) {
                          final active = _selectedSize.id == size.id;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: size.id == 'L' ? 0 : 10,
                              ),
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedSize = size),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.surfaceLight
                                        : AppColors.surface.withValues(
                                            alpha: 0.55,
                                          ),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: active
                                          ? AppColors.champagne
                                          : AppColors.border.withValues(
                                              alpha: 0.5,
                                            ),
                                      width: active ? 1.6 : 1.0,
                                    ),
                                    boxShadow: active
                                        ? [
                                            BoxShadow(
                                              color: AppColors.primary
                                                  .withValues(alpha: 0.22),
                                              blurRadius: 16,
                                              offset: const Offset(0, 6),
                                            ),
                                          ]
                                        : [],
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        size.label,
                                        style: TextStyle(
                                          color: active
                                              ? AppColors.champagne
                                              : AppColors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        size.diameter,
                                        style: TextStyle(
                                          color: active
                                              ? AppColors.white
                                              : AppColors.textSecondary,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${size.priceCfa} F',
                                        style: TextStyle(
                                          color: active
                                              ? AppColors.champagne
                                              : AppColors.textSecondary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 24),

                      // 3. FILTRES PAR FAMILLE
                      _sectionHeader(
                        'GARNITURES D’EXCEPTION',
                        '${_toppings.length} condiments disponibles',
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _families.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, i) {
                            final fam = _families[i];
                            final active = _selectedFamily == fam;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedFamily = fam),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.primary.withValues(
                                          alpha: 0.28,
                                        )
                                      : AppColors.surface.withValues(
                                          alpha: 0.65,
                                        ),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: active
                                        ? AppColors.champagne
                                        : AppColors.border.withValues(
                                            alpha: 0.45,
                                          ),
                                  ),
                                ),
                                child: Text(
                                  fam,
                                  style: TextStyle(
                                    color: active
                                        ? AppColors.champagne
                                        : AppColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 4. LISTE DES CONDIMENTS
                      ...displayedToppings.map((topping) {
                        final selected = _selectedToppings.contains(topping.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GestureDetector(
                            onTap: () => _toggleTopping(topping.id),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.surfaceLight
                                    : AppColors.surface.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.champagne.withValues(
                                          alpha: 0.85,
                                        )
                                      : AppColors.border.withValues(
                                          alpha: 0.45,
                                        ),
                                  width: selected ? 1.4 : 1.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Vignette ingrédient
                                  Container(
                                    width: 54,
                                    height: 54,
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.champagne
                                            : Colors.white24,
                                        width: selected ? 1.8 : 1.0,
                                      ),
                                    ),
                                    child: ClipOval(
                                      child: ColorFiltered(
                                        colorFilter: selected
                                            ? const ColorFilter.mode(
                                                Colors.transparent,
                                                BlendMode.multiply,
                                              )
                                            : const ColorFilter.matrix(<double>[
                                                0.45,
                                                0,
                                                0,
                                                0,
                                                0,
                                                0,
                                                0.45,
                                                0,
                                                0,
                                                0,
                                                0,
                                                0,
                                                0.45,
                                                0,
                                                0,
                                                0,
                                                0,
                                                0,
                                                0.85,
                                                0,
                                              ]),
                                        child: SmartAssetImage(
                                          candidatePaths:
                                              topping.imageCandidates,
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          topping.name,
                                          style: TextStyle(
                                            color: selected
                                                ? AppColors.white
                                                : Colors.white70,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${topping.origin} · ${topping.family}',
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '+${topping.priceCfa} F',
                                    style: TextStyle(
                                      color: selected
                                          ? AppColors.champagne
                                          : AppColors.textSecondary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: selected
                                          ? AppColors.champagne
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.champagne
                                            : Colors.white30,
                                        width: 1.4,
                                      ),
                                    ),
                                    child: Icon(
                                      selected
                                          ? Icons.check_rounded
                                          : Icons.add_rounded,
                                      color: selected
                                          ? const Color(0xFF14100A)
                                          : Colors.white60,
                                      size: 17,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ---- BARRE INFÉRIEURE STICKY ----
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundSecondary.withValues(
                      alpha: 0.92,
                    ),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: AppColors.champagne.withValues(alpha: 0.35),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.6),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Taille ${_selectedSize.label} · ${_selectedSize.diameter}'
                              '${activeToppings.isEmpty ? '' : ' · ${activeToppings.length} condiment${activeToppings.length > 1 ? 's' : ''}'}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            TweenAnimationBuilder<int>(
                              tween: IntTween(begin: _totalCfa, end: _totalCfa),
                              duration: const Duration(milliseconds: 280),
                              builder: (_, value, __) => Text(
                                '$value FCFA',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _addCustomPizzaToCart,
                        icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                        label: const Text(
                          'Ajouter au panier',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.champagne,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPizzaStage(List<_Topping> activeToppings) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface, AppColors.backgroundSecondary],
        ),
        border: Border.all(
          color: AppColors.champagne.withValues(alpha: 0.35),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.champagne,
                    size: 16,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'VOTRE CRÉATION EN DIRECT',
                    style: TextStyle(
                      color: AppColors.champagne,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.1,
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
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_selectedSize.slices} · ${_selectedSize.diameter}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Médaillon central avec la pâte pizza (pate_pizza.png) + condiments
          SizedBox(
            height: 224,
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 210,
                    height: 210,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.champagne.withValues(alpha: 0.25),
                        width: 1,
                      ),
                    ),
                  ),
                  AnimatedScale(
                    scale: _selectedSize.scale,
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: 178,
                      height: 178,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFFF3C4),
                            Color(0xFFD4AF37),
                            Color(0xFF996515),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.65),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF0B0B0E),
                        ),
                        child: ClipOval(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Image de la pâte à pizza demandée
                              SmartAssetImage(
                                candidatePaths: const [
                                  _basePizzaAsset,
                                  'assets/fast_food_catalog/pizza_garnie_viande_fromage.jpg',
                                ],
                                fit: BoxFit.cover,
                              ),
                              // Voile chaud subtil si des condiments sont ajoutés
                              if (activeToppings.isNotEmpty)
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      colors: [
                                        Colors.transparent,
                                        AppColors.primary.withValues(
                                          alpha: 0.22,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.16),
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.35),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Médaillons des condiments sélectionnés autour de la pizza
                  if (activeToppings.isNotEmpty)
                    ...List.generate(activeToppings.length, (i) {
                      final total = activeToppings.length;
                      final angle =
                          (-1.2) + (i * (2.4 / (total > 1 ? total - 1 : 1)));
                      const radius = 102.0;
                      final dx = radius * math.cos(angle);
                      final dy = radius * math.sin(angle);
                      final t = activeToppings[i];
                      return Transform.translate(
                        offset: Offset(dx, dy),
                        child: FadeIn(
                          key: ValueKey('chip_${t.id}'),
                          duration: const Duration(milliseconds: 220),
                          child: Container(
                            width: 36,
                            height: 36,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF16131C),
                              border: Border.all(
                                color: AppColors.champagne,
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: SmartAssetImage(
                                candidatePaths: t.imageCandidates,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            activeToppings.isEmpty
                ? 'Pâte artisanale nature · Ajoutez vos condiments'
                : '${activeToppings.length} condiment${activeToppings.length > 1 ? 's' : ''} sélectionné${activeToppings.length > 1 ? 's' : ''}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}
