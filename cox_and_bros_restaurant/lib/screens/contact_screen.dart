import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// Palette Noir / Blanc / Orange / Jaune
class _C {
  static const black = Color(0xFF0B080A);
  static const blackCard = Color(0xFF151116);
  static const white = Color(0xFFF8F4F0);
  static const whiteSoft = Color(0xFFB8AEAA);
  static const orange = Color(0xFFF16B3F);
  static const orangeLight = Color(0xFFFF8A5C);
  static const orangeDeep = Color(0xFFB9472B);
  static const yellow = Color(0xFFFFC857);
  static const yellowDeep = Color(0xFFE6A822);
}

class _Employee {
  final String name;
  final String role;
  final String code;
  final String id;
  final String pole;
  final IconData icon;
  final Color accent;

  const _Employee({
    required this.name,
    required this.role,
    required this.code,
    required this.id,
    required this.pole,
    required this.icon,
    required this.accent,
  });
}

class _Partner {
  final String name;
  final String category;
  final String discount;
  final IconData icon;
  final Color color;

  const _Partner({
    required this.name,
    required this.category,
    required this.discount,
    required this.icon,
    required this.color,
  });
}

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen>
    with TickerProviderStateMixin {
  static const String _phoneRaw = '+22891863529';
  static const String _phoneDisplay = '+228 91 86 35 29';
  static const String _email = 'contact@coxandbros.tg';
  static const String _whatsappUrl = 'https://wa.me/22891863529';
  static const String _mapsUrl =
      'https://www.google.com/maps/search/?api=1&query=Agoe+Nyive+Lome+Togo';

  static const List<String> _poles = [
    'Tous',
    'Direction',
    'Accueil & Caisse',
    'Cuisine',
    'Salle & Service',
    'Technique',
    'Commercial & Com',
    'Logistique',
  ];

  String _selectedPole = 'Tous';
  int _userRating = 0;
  late AnimationController _scanCtrl;

  static const List<_Employee> _staff = [
    _Employee(
      name: 'Gilbert K. SESSOU',
      role: 'Directeur Général · Co-fondateur',
      code: 'DG-001',
      id: 'EMP-001',
      pole: 'Direction',
      icon: Icons.workspace_premium_rounded,
      accent: _C.yellow,
    ),
    _Employee(
      name: 'Kodjo A. MENSAH',
      role: 'Manager Général des Opérations',
      code: 'MG-002',
      id: 'EMP-002',
      pole: 'Direction',
      icon: Icons.admin_panel_settings_rounded,
      accent: _C.orange,
    ),
    _Employee(
      name: 'Afi M. KOUASSI',
      role: 'Chargée d’Accueil VIP',
      code: 'ACC-003',
      id: 'EMP-003',
      pole: 'Accueil & Caisse',
      icon: Icons.support_agent_rounded,
      accent: _C.orangeLight,
    ),
    _Employee(
      name: 'Yao K. ADJO',
      role: 'Caissier-Comptable',
      code: 'CC-004',
      id: 'EMP-004',
      pole: 'Accueil & Caisse',
      icon: Icons.point_of_sale_rounded,
      accent: _C.yellowDeep,
    ),
    _Employee(
      name: 'Mawuli T.',
      role: 'Réceptionniste',
      code: 'REC-005',
      id: 'EMP-005',
      pole: 'Accueil & Caisse',
      icon: Icons.receipt_long_rounded,
      accent: _C.orange,
    ),
    _Employee(
      name: 'Akossiwa D.',
      role: 'Réceptionniste',
      code: 'REC-006',
      id: 'EMP-006',
      pole: 'Accueil & Caisse',
      icon: Icons.receipt_long_rounded,
      accent: _C.orange,
    ),
    _Employee(
      name: 'Chef Kossi B.',
      role: 'Chef Cuisinier Exécutif',
      code: 'CH-007',
      id: 'EMP-007',
      pole: 'Cuisine',
      icon: Icons.soup_kitchen_rounded,
      accent: _C.yellow,
    ),
    _Employee(
      name: 'Kofi N.',
      role: 'Cuisinier Pizzas & Grill',
      code: 'CU-008',
      id: 'EMP-008',
      pole: 'Cuisine',
      icon: Icons.local_pizza_rounded,
      accent: _C.orange,
    ),
    _Employee(
      name: 'Essi K.',
      role: 'Cuisinière Fast-Food',
      code: 'CU-009',
      id: 'EMP-009',
      pole: 'Cuisine',
      icon: Icons.lunch_dining_rounded,
      accent: _C.orange,
    ),
    _Employee(
      name: 'Dodji S.',
      role: 'Assistant Cuisinier',
      code: 'ACU-010',
      id: 'EMP-010',
      pole: 'Cuisine',
      icon: Icons.kitchen_rounded,
      accent: _C.yellowDeep,
    ),
    _Employee(
      name: 'Senyo P.',
      role: 'Assistant Cuisinier',
      code: 'ACU-011',
      id: 'EMP-011',
      pole: 'Cuisine',
      icon: Icons.kitchen_rounded,
      accent: _C.yellowDeep,
    ),
    _Employee(
      name: 'Efua L.',
      role: 'Serveuse Principale',
      code: 'SRV-012',
      id: 'EMP-012',
      pole: 'Salle & Service',
      icon: Icons.room_service_rounded,
      accent: _C.orangeLight,
    ),
    _Employee(
      name: 'Kodjo F.',
      role: 'Serveur',
      code: 'SRV-013',
      id: 'EMP-013',
      pole: 'Salle & Service',
      icon: Icons.room_service_rounded,
      accent: _C.orangeLight,
    ),
    _Employee(
      name: 'Ama C.',
      role: 'Serveuse',
      code: 'SRV-014',
      id: 'EMP-014',
      pole: 'Salle & Service',
      icon: Icons.room_service_rounded,
      accent: _C.orangeLight,
    ),
    _Employee(
      name: 'Komlan E.',
      role: 'Chargé de Management',
      code: 'MNG-015',
      id: 'EMP-015',
      pole: 'Salle & Service',
      icon: Icons.assignment_ind_rounded,
      accent: _C.yellow,
    ),
    _Employee(
      name: 'Selom K.',
      role: 'Technicien Informatique & Systèmes',
      code: 'TI-016',
      id: 'EMP-016',
      pole: 'Technique',
      icon: Icons.memory_rounded,
      accent: _C.orange,
    ),
    _Employee(
      name: 'Benoît A.',
      role: 'Technicien Équipements & Maintenance',
      code: 'TE-017',
      id: 'EMP-017',
      pole: 'Technique',
      icon: Icons.handyman_rounded,
      accent: _C.yellowDeep,
    ),
    _Employee(
      name: 'Rachidatou M.',
      role: 'Agent Commercial & Partenariats',
      code: 'COM-018',
      id: 'EMP-018',
      pole: 'Commercial & Com',
      icon: Icons.handshake_rounded,
      accent: _C.yellow,
    ),
    _Employee(
      name: 'Sena D.',
      role: 'Chargée de Communication & Médias',
      code: 'CMC-019',
      id: 'EMP-019',
      pole: 'Commercial & Com',
      icon: Icons.campaign_rounded,
      accent: _C.orangeLight,
    ),
    _Employee(
      name: 'Kossi A.',
      role: 'Coursier Restaurant (Express)',
      code: 'CRS-020',
      id: 'EMP-020',
      pole: 'Logistique',
      icon: Icons.delivery_dining_rounded,
      accent: _C.orange,
    ),
    _Employee(
      name: 'Yaovi G.',
      role: 'Coursier Restaurant',
      code: 'CRS-021',
      id: 'EMP-021',
      pole: 'Logistique',
      icon: Icons.delivery_dining_rounded,
      accent: _C.orange,
    ),
    _Employee(
      name: 'Moussa B.',
      role: 'Livreur Partenaire',
      code: 'LIV-022',
      id: 'EMP-022',
      pole: 'Logistique',
      icon: Icons.two_wheeler_rounded,
      accent: _C.yellowDeep,
    ),
    _Employee(
      name: 'Eric T.',
      role: 'Livreur Partenaire',
      code: 'LIV-023',
      id: 'EMP-023',
      pole: 'Logistique',
      icon: Icons.two_wheeler_rounded,
      accent: _C.yellowDeep,
    ),
  ];

  static const List<_Partner> _partners = [
    _Partner(
      name: 'Mixx By Yas',
      category: 'Paiement Mobile',
      discount: 'Bonus fidélité',
      icon: Icons.phone_android_rounded,
      color: _C.yellow,
    ),
    _Partner(
      name: 'Moov Money',
      category: 'Paiement Mobile',
      discount: 'Cashback régulier',
      icon: Icons.account_balance_wallet_rounded,
      color: _C.orange,
    ),
    _Partner(
      name: 'Kkiapay',
      category: 'Passerelle Sécurisée',
      discount: 'Paiement 3D Secure',
      icon: Icons.verified_user_rounded,
      color: _C.orangeLight,
    ),
    _Partner(
      name: 'Cox & Bros Tech',
      category: 'Développement Digital',
      discount: 'App & IA embarquée',
      icon: Icons.memory_rounded,
      color: _C.yellowDeep,
    ),
    _Partner(
      name: 'Lomé Express',
      category: 'Logistique Urbaine',
      discount: 'Livraison prioritaire',
      icon: Icons.local_shipping_rounded,
      color: _C.orange,
    ),
    _Partner(
      name: 'Fresh Local Togo',
      category: 'Fournisseur Frais',
      discount: 'Circuit court',
      icon: Icons.eco_rounded,
      color: _C.yellow,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _loadRating();
  }

  @override
  void dispose() {
    _scanCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadRating() async {
    final prefs = await SharedPreferences.getInstance();
    final r = prefs.getInt('cox_user_rating') ?? 0;
    if (mounted) setState(() => _userRating = r);
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      _snack('Impossible d’ouvrir ce lien sur cet appareil.');
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: _C.blackCard,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: _C.orange, width: 0.8),
          ),
        ),
      );
  }

  Future<void> _copyPhone() async {
    await Clipboard.setData(const ClipboardData(text: _phoneRaw));
    _snack('Numéro copié : $_phoneDisplay');
  }

  Future<void> _openRatingDialog() async {
    int temp = _userRating == 0 ? 5 : _userRating;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: _C.blackCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: _C.orange.withValues(alpha: 0.45)),
          ),
          title: const Row(
            children: [
              Icon(Icons.star_rounded, color: _C.yellow, size: 26),
              SizedBox(width: 8),
              Text(
                'Noter Cox & Bros',
                style: TextStyle(
                  color: _C.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Votre avis nous aide à maintenir un service d’exception.',
                style: TextStyle(color: _C.whiteSoft, fontSize: 12.5),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final idx = i + 1;
                  final active = idx <= temp;
                  return GestureDetector(
                    onTap: () => setDialogState(() => temp = idx),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        active
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: active ? _C.yellow : Colors.white24,
                        size: 34,
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Annuler',
                style: TextStyle(color: Colors.white54),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _C.orange,
                foregroundColor: _C.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('cox_user_rating', temp);
                if (mounted) setState(() => _userRating = temp);
                if (ctx.mounted) Navigator.pop(ctx);
                _snack('Merci ! Votre note de $temp/5 a été enregistrée.');
              },
              child: const Text(
                'Valider ma note',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSuggestionDialog() async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _C.blackCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: _C.yellow.withValues(alpha: 0.45)),
        ),
        title: const Row(
          children: [
            Icon(Icons.lightbulb_outline_rounded, color: _C.yellow),
            SizedBox(width: 8),
            Text(
              'Boîte à suggestions',
              style: TextStyle(
                color: _C.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ],
        ),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          style: const TextStyle(color: _C.white),
          decoration: InputDecoration(
            hintText: 'Partagez votre idée, remarque ou suggestion...',
            hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
            filled: true,
            fillColor: _C.black.withValues(alpha: 0.6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: _C.orange.withValues(alpha: 0.4)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Fermer',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: _C.orange,
              foregroundColor: _C.white,
            ),
            onPressed: () {
              final text = ctrl.text.trim();
              if (text.isEmpty) return;
              Navigator.pop(ctx);
              _snack('Suggestion transmise à la Direction. Merci !');
            },
            icon: const Icon(Icons.send_rounded, size: 16),
            label: const Text(
              'Envoyer',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredStaff = _selectedPole == 'Tous'
        ? _staff
        : _staff.where((e) => e.pole == _selectedPole).toList();

    return Scaffold(
      backgroundColor: _C.black,
      body: Stack(
        children: [
          Positioned.fill(child: _buildBlurredBackground()),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _C.black.withValues(alpha: 0.72),
                    _C.black.withValues(alpha: 0.90),
                    _C.black.withValues(alpha: 0.98),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -80,
            right: -60,
            child: _Halo(color: _C.orange.withValues(alpha: 0.22), size: 260),
          ),
          Positioned(
            top: 340,
            left: -90,
            child: _Halo(color: _C.yellow.withValues(alpha: 0.15), size: 280),
          ),
          Positioned(
            bottom: 140,
            right: -70,
            child: _Halo(
              color: _C.orangeDeep.withValues(alpha: 0.24),
              size: 280,
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  backgroundColor: _C.black.withValues(alpha: 0.55),
                  elevation: 0,
                  pinned: true,
                  centerTitle: true,
                  title: const Text(
                    'Contact & Administration',
                    style: TextStyle(
                      color: _C.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                  actions: [
                    IconButton(
                      onPressed: _copyPhone,
                      icon: const Icon(
                        Icons.copy_rounded,
                        color: _C.yellow,
                        size: 19,
                      ),
                    ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                    child: _buildFuturisticHeader(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle(
                          'ORGANIGRAMME & ÉQUIPE',
                          'Direction, opérations et collaborateurs',
                          _C.yellow,
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 38,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _poles.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, i) {
                              final pole = _poles[i];
                              final active = _selectedPole == pole;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedPole = pole),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? _C.orange.withValues(alpha: 0.28)
                                        : _C.blackCard.withValues(alpha: 0.78),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: active
                                          ? _C.yellow
                                          : _C.orange.withValues(alpha: 0.3),
                                      width: active ? 1.4 : 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    pole,
                                    style: TextStyle(
                                      color: active ? _C.yellow : _C.whiteSoft,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildEmployeeCard(filteredStaff[i], i),
                      ),
                      childCount: filteredStaff.length,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle(
                          'INFORMATIONS & SERVICES',
                          'Nous joindre, réserver ou envoyer une suggestion',
                          _C.orange,
                        ),
                        const SizedBox(height: 12),
                        _buildRestaurantInfoCard(),
                        const SizedBox(height: 16),
                        _buildQuickActionsGrid(),
                        const SizedBox(height: 22),
                        _sectionTitle(
                          'RÉSEAUX SOCIAUX',
                          'Suivez notre actualité et nos offres',
                          _C.yellow,
                        ),
                        const SizedBox(height: 10),
                        _buildSocialRow(),
                        const SizedBox(height: 24),
                        _sectionTitle(
                          'PARTENAIRES OFFICIELS',
                          'Mis à jour régulièrement · Décembre 2026',
                          _C.orange,
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 132,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      scrollDirection: Axis.horizontal,
                      itemCount: _partners.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => _buildPartnerCard(_partners[i]),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 130)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlurredBackground() {
    const candidates = [
      'assets/fast-food/fast-food (13).jpg',
      'assets/fast-food/fast-food (1).jpg',
      'assets/fast-food/fast-food (5).jpg',
      'assets/fast_food_catalog/pizzas.jpg',
    ];
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
      child: Image.asset(
        candidates.first,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(
          candidates.last,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(color: _C.black),
        ),
      ),
    );
  }

  Widget _buildFuturisticHeader() {
    return ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.13),
                    _C.orange.withValues(alpha: 0.16),
                    _C.blackCard.withValues(alpha: 0.78),
                  ],
                ),
                border: Border.all(
                  color: _C.orange.withValues(alpha: 0.55),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _C.orange.withValues(alpha: 0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _scanCtrl,
                        builder: (_, __) =>
                            CustomPaint(painter: _HudPainter(_scanCtrl.value)),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      SizedBox(
                        width: 86,
                        height: 86,
                        child: AnimatedBuilder(
                          animation: _scanCtrl,
                          builder: (_, __) {
                            final m = Matrix4.identity()
                              ..setEntry(3, 2, 0.0016)
                              ..rotateY(_scanCtrl.value * math.pi * 2);
                            return Transform(
                              alignment: Alignment.center,
                              transform: m,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [
                                      _C.orange,
                                      _C.yellow,
                                      _C.orangeDeep,
                                    ],
                                  ),
                                  border: Border.all(color: _C.white, width: 2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _C.orange.withValues(alpha: 0.6),
                                      blurRadius: 18,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.restaurant_menu_rounded,
                                  color: _C.black,
                                  size: 38,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _C.yellow.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _C.yellow.withValues(alpha: 0.55),
                                ),
                              ),
                              child: const Text(
                                'QUARTIER GÉNÉRAL · OUVERT 10H–23H',
                                style: TextStyle(
                                  color: _C.yellow,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Restaurant Cox & Bros',
                              style: TextStyle(
                                color: _C.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Agoè-Nyivé, Lomé · Haute Gastronomie Urbaine',
                              style: TextStyle(
                                color: _C.whiteSoft,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 500.ms)
        .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildEmployeeCard(_Employee emp, int index) {
    final isTop = emp.code.startsWith('DG') || emp.code.startsWith('MG');
    return Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isTop
                ? emp.accent.withValues(alpha: 0.14)
                : _C.blackCard.withValues(alpha: 0.82),
            border: Border.all(
              color: isTop ? _C.yellow : emp.accent.withValues(alpha: 0.38),
              width: isTop ? 1.4 : 1.0,
            ),
            boxShadow: isTop
                ? [
                    BoxShadow(
                      color: _C.orange.withValues(alpha: 0.25),
                      blurRadius: 16,
                    ),
                  ]
                : [],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [emp.accent, emp.accent.withValues(alpha: 0.55)],
                  ),
                ),
                child: Icon(emp.icon, color: _C.black, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      emp.role.toUpperCase(),
                      style: TextStyle(
                        color: emp.accent,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      emp.name,
                      style: const TextStyle(
                        color: _C.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _miniTag('CODE : ${emp.code}', _C.orange),
                        _miniTag('ID : ${emp.id}', _C.yellow),
                        _miniTag(emp.pole, _C.whiteSoft),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: (index * 35).ms, duration: 380.ms)
        .slideX(
          begin: 0.06,
          end: 0,
          duration: 380.ms,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _miniTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildRestaurantInfoCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _C.blackCard.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _C.orange.withValues(alpha: 0.45)),
          ),
          child: Column(
            children: [
              _infoTile(
                icon: Icons.phone_rounded,
                color: _C.orange,
                title: _phoneDisplay,
                subtitle: 'Service client & commandes directes',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: _copyPhone,
                      icon: const Icon(
                        Icons.copy_rounded,
                        color: _C.yellow,
                        size: 18,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _launchUrl('tel:$_phoneRaw'),
                      icon: const Icon(
                        Icons.call_rounded,
                        color: _C.orange,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.white12, height: 18),
              _infoTile(
                icon: Icons.location_on_rounded,
                color: _C.yellow,
                title: 'Agoè-Nyivé, Lomé — Togo',
                subtitle: 'Livraison rapide dans toute la ville',
                trailing: GestureDetector(
                  onTap: () => _launchUrl(_mapsUrl),
                  child: _actionBadge('Itinéraire', _C.yellow),
                ),
              ),
              const Divider(color: Colors.white12, height: 18),
              _infoTile(
                icon: Icons.email_rounded,
                color: _C.orangeLight,
                title: _email,
                subtitle: 'Direction, partenariats & réclamations',
                trailing: GestureDetector(
                  onTap: () => _launchUrl('mailto:$_email'),
                  child: _actionBadge('Écrire', _C.orangeLight),
                ),
              ),
              const Divider(color: Colors.white12, height: 18),
              _infoTile(
                icon: Icons.schedule_rounded,
                color: _C.yellowDeep,
                title: 'Ouvert 7j/7 · 10h00 – 23h00',
                subtitle: 'Cuisine ouverte en continu',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.16),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Icon(icon, color: color, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _C.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: _C.whiteSoft, fontSize: 11.5),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _actionBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildQuickActionsGrid() {
    return Row(
      children: [
        Expanded(
          child: _actionTile(
            icon: Icons.mail_outline_rounded,
            title: 'Envoyer un mail',
            subtitle: 'Contact direct',
            color: _C.orange,
            onTap: () =>
                _launchUrl('mailto:$_email?subject=Contact%20Cox%20%26%20Bros'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionTile(
            icon: Icons.lightbulb_outline_rounded,
            title: 'Suggestions',
            subtitle: 'Boîte à idées',
            color: _C.yellow,
            onTap: _openSuggestionDialog,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionTile(
            icon: Icons.star_outline_rounded,
            title: _userRating > 0 ? '${_userRating}/5 Noté' : 'Noter',
            subtitle: 'Votre avis',
            color: _C.orangeLight,
            onTap: _openRatingDialog,
          ),
        ),
      ],
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: _C.blackCard.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withValues(alpha: 0.45)),
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 6),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _C.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _C.whiteSoft, fontSize: 9.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialRow() {
    final socials = [
      (Icons.chat_rounded, 'WhatsApp', _C.yellow, _whatsappUrl),
      (
        Icons.camera_alt_rounded,
        'Instagram',
        _C.orange,
        'https://instagram.com',
      ),
      (
        Icons.thumb_up_alt_rounded,
        'Facebook',
        _C.orangeLight,
        'https://facebook.com',
      ),
      (Icons.music_note_rounded, 'TikTok', _C.yellowDeep, 'https://tiktok.com'),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: socials.map((s) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => _launchUrl(s.$4),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _C.blackCard.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: s.$3.withValues(alpha: 0.45)),
                ),
                child: Column(
                  children: [
                    Icon(s.$1, color: s.$3, size: 22),
                    const SizedBox(height: 5),
                    Text(
                      s.$2,
                      style: const TextStyle(
                        color: _C.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPartnerCard(_Partner p) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: 150,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _C.blackCard.withValues(alpha: 0.86),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.color.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(p.icon, color: p.color, size: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: p.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'OFFICIEL',
                      style: TextStyle(
                        color: p.color,
                        fontSize: 7.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _C.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                p.category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _C.whiteSoft, fontSize: 10),
              ),
              const SizedBox(height: 4),
              Text(
                p.discount,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.color,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle, Color accent) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: accent,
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
                color: _C.white,
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(color: _C.whiteSoft, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }
}

class _Halo extends StatelessWidget {
  final Color color;
  final double size;
  const _Halo({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

class _HudPainter extends CustomPainter {
  final double t;
  _HudPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.48;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = _C.orange.withValues(alpha: 0.35);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      t * math.pi * 2,
      math.pi * 0.55,
      false,
      paint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.86),
      -t * math.pi * 2,
      math.pi * 0.35,
      false,
      paint..color = _C.yellow.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _HudPainter oldDelegate) => oldDelegate.t != t;
}
