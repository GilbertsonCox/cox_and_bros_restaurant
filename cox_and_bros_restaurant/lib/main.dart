import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_core/firebase_core.dart';

import 'models/app_models.dart';
import 'models/fast_food_dishes.dart';
import 'screens/auth_screen.dart';
import 'screens/menu_screen.dart';
import 'screens/pizza_builder.dart';
import 'screens/profile_contact.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'widgets/cox_bros_prestige_logo.dart';
import 'widgets/glass_card.dart';
import 'widgets/home_extras.dart';
import 'widgets/liquid_glass.dart';
import 'widgets/premium_background.dart';
import 'widgets/premium_button.dart';
import 'widgets/premium_entrance.dart';
import 'widgets/product_3d_card.dart';
import 'widgets/restaurant_posters_section.dart';
import 'widgets/chef_robot_assistant.dart';
import 'services/ai_service.dart';
import 'services/auto_learning_brain.dart';
import 'screens/contact_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('ERREUR FIREBASE: $e');
  }
  await AuthManager.instance.init();
  await OrderHistoryManager.instance.init();
  await CartManager.instance.init();
  await AutoLearningBrain.instance.init();
  AutoLearningBrain.instance.bootstrapFromMenu(
    allCategories.map((c) => MapEntry(c.id, c.name)),
  );

  final inconnues = await ChefAiEngine.unknownQueries();
  debugPrint('Questions à entraîner (${inconnues.length}) : $inconnues');
  runApp(const CoxAndBrosApp());
}

class CoxAndBrosApp extends StatelessWidget {
  const CoxAndBrosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Restaurant Cox & Bros',
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('fr', 'FR'), Locale('en', 'US')],
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AuthManager.instance,
      builder: (_, __) {
        if (!AuthManager.instance.loaded) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        return AuthManager.instance.isLoggedIn
            ? const MainNavigationScreen()
            : const AuthScreen();
      },
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkPendingOrder());
  }

  Future<void> _checkPendingOrder() async {
    if (CartManager.instance.isEmpty) return;
    final count = CartManager.instance.itemCount;
    final total = CartManager.instance.totalCfa;

    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Commande en attente',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w900),
        ),
        content: Text(
          'Vous avez une commande en attente ($count article${count > 1 ? 's' : ''} · $total FCFA).\n'
          'Voulez-vous la conserver ou la supprimer ?',
          style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'delete'),
            child: const Text(
              'Supprimer',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, 'keep'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text(
              'Conserver',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (action == 'delete') {
      CartManager.instance.clear();
    }
  }

  void _goToTab(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onOpenMenu: () => _goToTab(1)),
      const MenuScreen(),
      const ProfileScreen(),
      const ContactScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              height: 66,
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _nav(Icons.home_filled, 'Accueil', 0),
                  _nav(Icons.restaurant_menu, 'Menu', 1),
                  _nav(Icons.person_rounded, 'Profil', 2),
                  _nav(Icons.contact_support, 'Contact', 3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _nav(IconData icon, String label, int i) {
    final active = _index == i;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _goToTab(i),
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: active
                ? AppColors.primary.withValues(alpha: 0.22)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: active ? AppColors.champagne : Colors.white60,
                size: 22,
              ),
              if (active) ...[
                const SizedBox(width: 7),
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== PAGE D'ACCUEIL PREMIUM ====================
class HomeScreen extends StatelessWidget {
  final VoidCallback? onOpenMenu;
  const HomeScreen({super.key, this.onOpenMenu});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: PremiumBackground(
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // ---- TOP BAR ----
                  SliverToBoxAdapter(
                    child: PremiumEntrance(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                        child: Row(
                          children: [
                            const CoxBrosPrestigeLogo(
                              size: 46,
                              showMotto: false,
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'COX & BROS',
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  Text(
                                    'Haute Gastronomie Urbaine',
                                    style: TextStyle(
                                      color: AppColors.champagne,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AnimatedBuilder(
                              animation: AuthManager.instance,
                              builder: (_, __) {
                                final wallet =
                                    AuthManager.instance.profile?.walletCfa ??
                                    0;
                                return GlassCard(
                                  radius: 20,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.account_balance_wallet_rounded,
                                        color: AppColors.champagne,
                                        size: 15,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${wallet.toStringAsFixed(0)} F',
                                        style: const TextStyle(
                                          color: AppColors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ---- HERO CARD ----
                  SliverToBoxAdapter(
                    child: PremiumEntrance(
                      delay: 120,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: GlassCard(
                          radius: 28,
                          padding: EdgeInsets.zero,
                          child: Container(
                            height: 246,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  ColorFiltered(
                                    colorFilter: AppColors.saturationFilter,
                                    child: SmartAssetImage(
                                      candidatePaths: const [
                                        'assets/fast-food/fast-food (92).jpg',
                                        'assets/fast-food/fast-food (72).jpg',
                                      ],
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: [
                                          AppColors.background.withValues(
                                            alpha: 0.94,
                                          ),
                                          AppColors.background.withValues(
                                            alpha: 0.72,
                                          ),
                                          Colors.transparent,
                                        ],
                                        stops: const [0.0, 0.58, 1.0],
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(18),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 3.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.champagne
                                                .withValues(alpha: 0.16),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: const Text(
                                            'EST. 2026 • SAVOIR-FAIRE',
                                            style: TextStyle(
                                              color: AppColors.champagne,
                                              fontSize: 8.5,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 9),
                                        const Text(
                                          'L’Art du Grill\n& de la Pizza',
                                          style: TextStyle(
                                            color: AppColors.white,
                                            fontSize: 22,
                                            fontWeight: FontWeight.w900,
                                            height: 1.12,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          'Pizzas artisanales, Burgers, Tacos et Poulet croustillant.',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 11.5,
                                            height: 1.35,
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 220,
                                          ),
                                          child: PremiumButton(
                                            label: 'Composer ma pizza',
                                            icon: Icons.local_pizza_rounded,
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const PizzaBuilderScreen(),
                                                ),
                                              );
                                            },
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
                    ),
                  ),

                  // ---- STARS DU MOMENT ----
                  SliverToBoxAdapter(
                    child: PremiumEntrance(
                      delay: 220,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.local_fire_department_rounded,
                                  color: AppColors.champagne,
                                  size: 20,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Stars du Moment',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: onOpenMenu,
                              child: const Text(
                                'Tout le menu →',
                                style: TextStyle(
                                  color: AppColors.champagne,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 196,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        children: [
                          PremiumEntrance(
                            delay: 260,
                            child: SizedBox(
                              width: 148,
                              child: Product3DCard(
                                image: 'assets/fast_food_catalog/burgers_cheeseburger_classique.jpg',
                                name: 'Cheeseburger',
                                price: '3 000 FCFA',
                                onTap: () {
                                  CartManager.instance.addItem(
                                    id: 'burgers_cheeseburger_classique',
                                    title: 'Cheeseburger classique',
                                    subtitle: 'Stars du Moment',
                                    unitPriceCfa: 3000,
                                    imageAsset: 'assets/fast_food_catalog/burgers_cheeseburger_classique.jpg',
                                  );
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                          'Cheeseburger ajouté',
                                        ),
                                        backgroundColor: AppColors.success,
                                        behavior: SnackBarBehavior.floating,
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          PremiumEntrance(
                            delay: 340,
                            child: SizedBox(
                              width: 148,
                              child: Product3DCard(
                                image: 'assets/fast_food_catalog/drinks_boisson_petillante_aux_fruits.jpg',
                                name: 'Boisson fruits',
                                price: '1 300 FCFA',
                                onTap: () {
                                  CartManager.instance.addItem(
                                    id: 'drinks_boisson_petillante_aux_fruits',
                                    title: 'Boisson pétillante fruits',
                                    subtitle: 'Stars du Moment',
                                    unitPriceCfa: 1300,
                                    imageAsset: 'assets/fast_food_catalog/drinks_boisson_petillante_aux_fruits.jpg',
                                  );
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: const Text('Boisson ajoutée'),
                                        backgroundColor: AppColors.success,
                                        behavior: SnackBarBehavior.floating,
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          PremiumEntrance(
                            delay: 420,
                            child: SizedBox(
                              width: 148,
                              child: Product3DCard(
                                image: 'assets/fast_food_catalog/fries_frites_chargees_fromage_garnitures.jpg',
                                name: 'Frites chargées',
                                price: '2 200 FCFA',
                                onTap: () {
                                  CartManager.instance.addItem(
                                    id: 'fries_frites_chargees_fromage_garnitures',
                                    title: 'Frites chargées fromage',
                                    subtitle: 'Stars du Moment',
                                    unitPriceCfa: 2200,
                                    imageAsset: 'assets/fast_food_catalog/fries_frites_chargees_fromage_garnitures.jpg',
                                  );
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: const Text('Frites ajoutées'),
                                        backgroundColor: AppColors.success,
                                        behavior: SnackBarBehavior.floating,
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ---- EXPLORER LA CARTE ----
                  SliverToBoxAdapter(
                    child: PremiumEntrance(
                      delay: 480,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Explorer la carte',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '${allCategories.length} catégories',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 48,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        scrollDirection: Axis.horizontal,
                        itemCount: allCategories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final cat = allCategories[i];
                          final dishes = FastFoodDishes.byCategory(cat.id);
                          final candidates = [
                            cat.imageAsset,
                            'assets/${cat.id}.jpg',
                            ...dishes.take(2).map((d) => d.imageAsset),
                          ];
                          return GestureDetector(
                            onTap: onOpenMenu,
                            child: GlassCard(
                              radius: 22,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              child: Row(
                                children: [
                                  ClipOval(
                                    child: SmartAssetImage(
                                      candidatePaths: candidates,
                                      width: 26,
                                      height: 26,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    cat.name,
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 18)),
                  const SliverToBoxAdapter(child: HomeClientSection()),
                  const SliverToBoxAdapter(child: SizedBox(height: 125)),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  const SliverToBoxAdapter(child: RestaurantPostersSection()),
                ],
              ),
            ),

            // ---- SCÈNE FLOTTANTE SANS CADRE DANS LE COIN INFÉRIEUR GAUCHE ----
            const Positioned(
              bottom: 92,
              left: -18,
              child: IgnorePointer(child: _FloatingCornerWrap()),
            ),
            Positioned(
              bottom: 92,
              left: -14,
              child: ChefRobotAssistant(onOpenMenu: onOpenMenu),
            ),
          ],
        ),
      ),
    );
  }
}

/// Scène de wrap/shawarma flottante sans cadre, bords fondus en transparence
class _FloatingCornerWrap extends StatelessWidget {
  const _FloatingCornerWrap();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
          width: 112,
          height: 142,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 94,
                height: 94,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.26),
                      AppColors.champagne.withValues(alpha: 0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => RadialGradient(
                  center: const Alignment(0.0, -0.05),
                  radius: 0.86,
                  colors: [
                    Colors.white,
                    Colors.white,
                    Colors.white.withValues(alpha: 0.85),
                    Colors.white.withValues(alpha: 0.22),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.56, 0.76, 0.90, 1.0],
                ).createShader(bounds),
                child: SmartAssetImage(
                  candidatePaths: const [
                    'assets/fast-food/burgercb.png',
                    'assets/fast-food/wraps.png',
                  ],
                  width: 112,
                  height: 142,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        )
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .moveY(begin: -5, end: 5, duration: 2400.ms, curve: Curves.easeInOut)
        .fadeIn(duration: 700.ms);
  }
}
