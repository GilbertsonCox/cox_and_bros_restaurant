import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_models.dart';
import '../services/ai_service.dart';
import '../services/news_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _pickingImage = false;
  bool _bonusClaimed = false;
  int _bonusPoints = 0;

  Future<void> _pickAvatar() async {
    if (_pickingImage) return;
    setState(() => _pickingImage = true);
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (file != null) {
        final bytes = await file.readAsBytes();
        final b64 = base64Encode(bytes);
        await AuthManager.instance.updateAvatar(b64);
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Photo de profil mise à jour'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Impossible de charger la photo : $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  void _showTopUpSheet(BuildContext context) {
    final amountCtrl = TextEditingController(text: '5000');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 18,
            right: 18,
          ),
          child: GlassCard(
            radius: 28,
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_rounded,
                      color: AppColors.champagne,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Recharger mon portefeuille',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [2000, 5000, 10000, 20000].map((v) {
                    return ActionChip(
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                      side: const BorderSide(
                        color: AppColors.champagne,
                        width: 0.8,
                      ),
                      label: Text(
                        '+$v FCFA',
                        style: const TextStyle(
                          color: AppColors.champagne,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () => amountCtrl.text = '$v',
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppColors.white, fontSize: 18),
                  decoration: InputDecoration(
                    labelText: 'Montant en FCFA',
                    labelStyle: const TextStyle(color: Colors.white60),
                    prefixIcon: const Icon(
                      Icons.payments_rounded,
                      color: AppColors.champagne,
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.06),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () async {
                      final val =
                          double.tryParse(
                            amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
                          ) ??
                          0;
                      if (val <= 0) return;
                      await AuthManager.instance.topUpWallet(val);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text(
                      'Confirmer la recharge',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _claimDailyBonus() async {
    if (_bonusClaimed) return;
    final gain = 100 + math.Random().nextInt(400);
    setState(() {
      _bonusClaimed = true;
      _bonusPoints += gain;
    });
    await AuthManager.instance.topUpWallet(gain.toDouble());
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Bonus fidélité : +$gain FCFA ajoutés au portefeuille'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _showAiTraining() async {
    final queries = await ChefAiEngine.unknownQueries();
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Questions IA à entraîner (${queries.length})',
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: queries.isEmpty
              ? const Text(
                  'Aucune question incomprise enregistrée.',
                  style: TextStyle(color: Colors.white70),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: queries.length,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '• ${queries[i]}',
                      style: const TextStyle(
                        color: AppColors.champagne,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await ChefAiEngine.clearUnknownQueries();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text(
              'Vider',
              style: TextStyle(color: AppColors.error),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Se déconnecter ?',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Vous pourrez vous reconnecter à tout moment avec votre numéro.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Annuler',
              style: TextStyle(color: Colors.white60),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await AuthManager.instance.logout();
    }
  }

  String _frenchDate(DateTime d) {
    const days = [
      'Lundi',
      'Mardi',
      'Mercredi',
      'Jeudi',
      'Vendredi',
      'Samedi',
      'Dimanche',
    ];
    const months = [
      'Janvier',
      'Février',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Décembre',
    ];
    return '${days[d.weekday - 1]} ${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        AuthManager.instance,
        OrderHistoryManager.instance,
      ]),
      builder: (context, _) {
        final profile = AuthManager.instance.profile;
        final orders = OrderHistoryManager.instance.orders;
        final now = DateTime.now();

        if (profile == null) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              Positioned(
                top: -90,
                left: -60,
                child: _GlowOrb(
                  color: AppColors.champagne.withValues(alpha: 0.18),
                  size: 260,
                ),
              ),
              Positioned(
                top: 220,
                right: -80,
                child: _GlowOrb(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  size: 280,
                ),
              ),
              Positioned(
                bottom: -100,
                left: 40,
                child: _GlowOrb(
                  color: const Color(0xFF8E302C).withValues(alpha: 0.28),
                  size: 300,
                ),
              ),

              SafeArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    // ---- EN-TÊTE + DATE EN DIRECT ----
                    Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Mon Espace VIP',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 23,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _frenchDate(now),
                                  style: const TextStyle(
                                    color: AppColors.champagne,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () => _confirmLogout(context),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.07),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.15),
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.logout_rounded,
                                      color: AppColors.primary,
                                      size: 16,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Quitter',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                        .animate()
                        .fadeIn(duration: 400.ms)
                        .slideY(
                          begin: -0.2,
                          end: 0,
                          curve: Curves.easeOutCubic,
                        ),

                    const SizedBox(height: 16),

                    // ---- CARTE CLIENT PRESTIGE ----
                    GlassCard(
                          radius: 26,
                          padding: const EdgeInsets.all(18),
                          child: Row(
                            children: [
                              _AvatarPickerWidget(
                                base64Image: profile.avatarBase64,
                                fullName: profile.fullName,
                                loading: _pickingImage,
                                onTap: _pickAvatar,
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
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFFFFF3C4),
                                                Color(0xFFF5C27A),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: const Text(
                                            'MEMBRE PRESTIGE',
                                            style: TextStyle(
                                              color: Color(0xFF1A1408),
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 1,
                                            ),
                                          ),
                                        )
                                        .animate(
                                          onPlay: (c) =>
                                              c.repeat(reverse: true),
                                        )
                                        .shimmer(
                                          duration: 2400.ms,
                                          color: Colors.white.withValues(
                                            alpha: 0.45,
                                          ),
                                        ),
                                    const SizedBox(height: 8),
                                    Text(
                                      profile.fullName,
                                      style: const TextStyle(
                                        color: AppColors.white,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.phone_iphone_rounded,
                                          size: 13,
                                          color: Colors.white60,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          profile.phone,
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      'ID : ${profile.id}',
                                      style: const TextStyle(
                                        color: Colors.white38,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 450.ms, delay: 80.ms)
                        .slideY(
                          begin: 0.12,
                          end: 0,
                          curve: Curves.easeOutCubic,
                        ),

                    const SizedBox(height: 16),

                    // ---- PORTEFEUILLE ANIMÉ ----
                    Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(26),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF2E1418),
                                Color(0xFF1C1715),
                                Color(0xFF261C16),
                              ],
                            ),
                            border: Border.all(
                              color: AppColors.champagne.withValues(
                                alpha: 0.45,
                              ),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(
                                  alpha: 0.22,
                                ),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.account_balance_wallet_rounded,
                                        color: AppColors.champagne,
                                        size: 20,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Portefeuille Cox & Bros',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'FCFA',
                                      style: TextStyle(
                                        color: AppColors.champagne,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              TweenAnimationBuilder<double>(
                                    tween: Tween(
                                      begin: 0,
                                      end: profile.walletCfa,
                                    ),
                                    duration: const Duration(milliseconds: 650),
                                    curve: Curves.easeOutCubic,
                                    builder: (_, val, __) => Text(
                                      '${val.toStringAsFixed(0)} FCFA',
                                      style: const TextStyle(
                                        color: AppColors.white,
                                        fontSize: 32,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  )
                                  .animate(
                                    key: ValueKey(profile.walletCfa),
                                    onPlay: (c) => c.repeat(reverse: true),
                                  )
                                  .scaleXY(
                                    begin: 1.0,
                                    end: 1.025,
                                    duration: 1600.ms,
                                    curve: Curves.easeInOut,
                                  ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _showTopUpSheet(context),
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                        size: 18,
                                      ),
                                      label: const Text(
                                        'Recharger',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 13,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.06,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.stars_rounded,
                                          color: AppColors.champagne,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${orders.length} cmd',
                                          style: const TextStyle(
                                            color: AppColors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                        .animate(key: ValueKey('wallet_${profile.walletCfa}'))
                        .fadeIn(duration: 350.ms)
                        .blurXY(
                          begin: 6,
                          end: 0,
                          duration: 450.ms,
                          curve: Curves.easeOut,
                        )
                        .then()
                        .shimmer(
                          duration: 1200.ms,
                          color: AppColors.champagne.withValues(alpha: 0.35),
                        ),

                    const SizedBox(height: 22),

                    // ---- SECTION BONUS & COFFRE QUOTIDIEN ----
                    Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.surface,
                                AppColors.backgroundSecondary,
                              ],
                            ),
                            border: Border.all(
                              color: AppColors.champagne.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: _claimDailyBonus,
                                child:
                                    Container(
                                          width: 68,
                                          height: 68,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFFFFE082),
                                                Color(0xFFF5C27A),
                                              ],
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppColors.champagne
                                                    .withValues(alpha: 0.45),
                                                blurRadius: 18,
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            _bonusClaimed
                                                ? Icons.check_circle_rounded
                                                : Icons.card_giftcard_rounded,
                                            color: const Color(0xFF1A1408),
                                            size: 32,
                                          ),
                                        )
                                        .animate(
                                          key: ValueKey('bonus_$_bonusClaimed'),
                                          onPlay: (c) => _bonusClaimed
                                              ? c.forward()
                                              : c.repeat(reverse: true),
                                        )
                                        .then()
                                        .shakeX(amount: 5, duration: 500.ms)
                                        .scaleXY(
                                          begin: 0.9,
                                          end: 1.15,
                                          duration: 400.ms,
                                          curve: Curves.easeOutBack,
                                        )
                                        .then()
                                        .scaleXY(end: 1.0, duration: 200.ms),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _bonusClaimed
                                          ? 'Bonus réclamé (+$_bonusPoints F)'
                                          : 'Coffre Bonus Quotidien',
                                      style: const TextStyle(
                                        color: AppColors.champagne,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      _bonusClaimed
                                          ? 'Revenez demain pour un nouveau bonus fidélité.'
                                          : 'Touchez le coffre pour recevoir un bonus aléatoire FCFA !',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 450.ms, delay: 160.ms)
                        .slideY(
                          begin: 0.12,
                          end: 0,
                          curve: Curves.easeOutCubic,
                        ),

                    const SizedBox(height: 24),

                    // ---- PRIVILÈGES & DÉFIS (REMPLACE LE CUBE 3D) ----
                    const _PrivilegesAndChallengesSection()
                        .animate()
                        .fadeIn(duration: 450.ms, delay: 220.ms)
                        .slideY(
                          begin: 0.12,
                          end: 0,
                          curve: Curves.easeOutCubic,
                        ),

                    const SizedBox(height: 24),

                    // ---- MES COMMANDES (HISTORIQUE ANIMÉ) ----
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Mes commandes',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (orders.isNotEmpty)
                          Text(
                            '${orders.length} au total',
                            style: const TextStyle(
                              color: AppColors.champagne,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ).animate().fadeIn(duration: 400.ms, delay: 260.ms),

                    const SizedBox(height: 12),

                    if (orders.isEmpty)
                      GlassCard(
                            radius: 22,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 24,
                            ),
                            child: Column(
                              children: [
                                Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: AppColors.champagne.withValues(
                                          alpha: 0.12,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.restaurant_menu_rounded,
                                        color: AppColors.champagne,
                                        size: 32,
                                      ),
                                    )
                                    .animate(
                                      onPlay: (c) => c.repeat(reverse: true),
                                    )
                                    .moveY(
                                      begin: -3,
                                      end: 3,
                                      duration: 1800.ms,
                                      curve: Curves.easeInOut,
                                    ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Aucune commande pour le moment',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Explorez notre carte prestigieuse et régalez-vous dès maintenant.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 450.ms, delay: 300.ms)
                          .slideY(
                            begin: 0.12,
                            end: 0,
                            curve: Curves.easeOutCubic,
                          )
                    else
                      ...List.generate(orders.length, (i) {
                        final o = orders[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child:
                              GlassCard(
                                    radius: 20,
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              o.id,
                                              style: const TextStyle(
                                                color: AppColors.champagne,
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 4,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.success
                                                        .withValues(alpha: 0.2),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    o.status,
                                                    style: const TextStyle(
                                                      color: AppColors.success,
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                )
                                                .animate(
                                                  onPlay: (c) =>
                                                      c.repeat(reverse: true),
                                                )
                                                .tint(
                                                  color: AppColors.success
                                                      .withValues(alpha: 0.12),
                                                  duration: 1500.ms,
                                                ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          o.productSummary,
                                          style: const TextStyle(
                                            color: AppColors.white,
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              o.formattedDate,
                                              style: const TextStyle(
                                                color: Colors.white54,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                            Text(
                                              '${o.totalCfa} FCFA',
                                              style: const TextStyle(
                                                color: AppColors.primary,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                  .animate()
                                  .fadeIn(
                                    delay: Duration(milliseconds: 100 + i * 70),
                                    duration: 400.ms,
                                  )
                                  .slideY(
                                    begin: 0.15,
                                    end: 0,
                                    duration: 450.ms,
                                    curve: Curves.easeOutCubic,
                                  )
                                  .blurXY(begin: 4, end: 0, duration: 450.ms),
                        );
                      }),

                    const SizedBox(height: 22),

                    // ---- ANNONCES & JOURNAL DU MONDE (RFI AFRIQUE EN DIRECT) ----
                    const _LiveWorldNewsSection()
                        .animate()
                        .fadeIn(duration: 450.ms, delay: 340.ms)
                        .slideX(
                          begin: -0.06,
                          end: 0,
                          duration: 450.ms,
                          curve: Curves.easeOutCubic,
                        ),

                    const SizedBox(height: 22),

                    // ---- ENTRAÎNEMENT IA (ADMIN) ----
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OutlinedButton.icon(
                        onPressed: _showAiTraining,
                        icon: const Icon(
                          Icons.psychology_alt_rounded,
                          color: AppColors.champagne,
                        ),
                        label: const Text(
                          'Entraînement IA (admin)',
                          style: TextStyle(
                            color: AppColors.champagne,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: AppColors.champagne.withValues(alpha: 0.45),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(duration: 450.ms, delay: 380.ms),

                    // ---- DÉCONNEXION ----
                    OutlinedButton.icon(
                          onPressed: () => _confirmLogout(context),
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: AppColors.primary,
                          ),
                          label: const Text(
                            'Se déconnecter',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: AppColors.primary.withValues(alpha: 0.65),
                              width: 1.3,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.08,
                            ),
                          ),
                        )
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .shimmer(
                          duration: 2400.ms,
                          color: AppColors.primary.withValues(alpha: 0.22),
                        ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ================= HALO LUMINEUX =================
class _GlowOrb extends StatelessWidget {
  final Color color;
  final double size;
  const _GlowOrb({required this.color, required this.size});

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

// ================= AVATAR PICKER ANIMÉ =================
class _AvatarPickerWidget extends StatelessWidget {
  final String base64Image;
  final String fullName;
  final bool loading;
  final VoidCallback onTap;

  const _AvatarPickerWidget({
    required this.base64Image,
    required this.fullName,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageContent;
    if (base64Image.isNotEmpty) {
      try {
        final bytes = base64Decode(base64Image);
        imageContent = Image.memory(
          bytes,
          width: 84,
          height: 84,
          fit: BoxFit.cover,
        );
      } catch (_) {
        imageContent = _initials();
      }
    } else {
      imageContent = _initials();
    }

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
                width: 88,
                height: 88,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFF3C4),
                      Color(0xFFF5C27A),
                      Color(0xFF996515),
                    ],
                  ),
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF1A171F),
                  ),
                  child: ClipOval(child: imageContent),
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(
                begin: -3,
                end: 3,
                duration: 2200.ms,
                curve: Curves.easeInOut,
              )
              .boxShadow(
                begin: BoxShadow(
                  color: AppColors.champagne.withValues(alpha: 0.25),
                  blurRadius: 12,
                ),
                end: BoxShadow(
                  color: AppColors.champagne.withValues(alpha: 0.65),
                  blurRadius: 24,
                ),
                duration: 1600.ms,
              ),
          Positioned(
            bottom: 0,
            right: 0,
            child:
                Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.background,
                          width: 2,
                        ),
                      ),
                      child: loading
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                    )
                    .animate(target: loading ? 1 : 0)
                    .scaleXY(
                      begin: 1,
                      end: 1.25,
                      duration: 300.ms,
                      curve: Curves.easeOutBack,
                    )
                    .shakeX(amount: 4, duration: 400.ms),
          ),
        ],
      ),
    );
  }

  Widget _initials() {
    final letter = fullName.trim().isNotEmpty
        ? fullName.trim().substring(0, 1).toUpperCase()
        : 'C';
    return Center(
      child: Text(
        letter,
        style: const TextStyle(
          color: AppColors.champagne,
          fontSize: 32,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

// ================= NOUVEAU MODULE : ROUE DES PRIVILÈGES & DÉFIS =================
class _VoucherPrize {
  final String title;
  final String code;
  final String condition;
  final double wheelAngle;

  const _VoucherPrize({
    required this.title,
    required this.code,
    required this.condition,
    required this.wheelAngle,
  });
}

class _PrivilegesAndChallengesSection extends StatefulWidget {
  const _PrivilegesAndChallengesSection();

  @override
  State<_PrivilegesAndChallengesSection> createState() =>
      _PrivilegesAndChallengesSectionState();
}

class _PrivilegesAndChallengesSectionState
    extends State<_PrivilegesAndChallengesSection>
    with SingleTickerProviderStateMixin {
  static const _dateKey = 'cox_wheel_last_date';
  static const _prizeKey = 'cox_wheel_last_prize';

  static const _prizes = [
    _VoucherPrize(
      title: '-10% sur la commande',
      code: 'COX10',
      condition: 'Dès 5 000 FCFA d’achat',
      wheelAngle: 0,
    ),
    _VoucherPrize(
      title: 'Livraison offerte',
      code: 'LIVRAISON',
      condition: 'Dès 8 000 FCFA d’achat',
      wheelAngle: math.pi / 3,
    ),
    _VoucherPrize(
      title: 'Boisson offerte',
      code: 'BOISSON',
      condition: 'Dès 7 000 FCFA d’achat',
      wheelAngle: 2 * math.pi / 3,
    ),
    _VoucherPrize(
      title: 'Frites offertes',
      code: 'FRITES',
      condition: 'Dès 6 000 FCFA d’achat',
      wheelAngle: math.pi,
    ),
    _VoucherPrize(
      title: '-15% sur la commande',
      code: 'COX15',
      condition: 'Dès 12 000 FCFA d’achat',
      wheelAngle: 4 * math.pi / 3,
    ),
    _VoucherPrize(
      title: 'Dessert offert',
      code: 'DESSERT',
      condition: 'Dès 9 000 FCFA d’achat',
      wheelAngle: 5 * math.pi / 3,
    ),
  ];

  late AnimationController _wheelCtrl;
  double _currentAngle = 0;
  bool _spinning = false;
  _VoucherPrize? _activePrize;
  int _memoryScore = 0;
  int _activeTarget = 1;

  @override
  void initState() {
    super.initState();
    _wheelCtrl =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 2600),
        )..addListener(() {
          setState(() => _currentAngle = _wheelCtrl.value);
        });
    _loadSavedPrize();
  }

  @override
  void dispose() {
    _wheelCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSavedPrize() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString(_dateKey);
    if (savedDate == today) {
      final code = prefs.getString(_prizeKey);
      final found = _prizes.where((p) => p.code == code).toList();
      if (found.isNotEmpty && mounted) {
        setState(() => _activePrize = found.first);
      }
    }
  }

  Future<void> _spinWheel() async {
    if (_spinning) return;

    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString(_dateKey);

    if (savedDate == today && _activePrize != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Vous avez déjà débloqué votre privilège du jour. Revenez demain.',
            ),
            backgroundColor: AppColors.surfaceLight,
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    setState(() => _spinning = true);

    final idx = math.Random().nextInt(_prizes.length);
    final target = _prizes[idx];

    // Calcul de l'angle final pour tomber sur le segment choisi
    final segmentAngle = 2 * math.pi / _prizes.length;
    final baseTurns = 5 * 2 * math.pi;
    final targetRotation =
        baseTurns +
        (2 * math.pi - (idx * segmentAngle + segmentAngle / 2)) -
        (_currentAngle % (2 * math.pi));

    final start = _currentAngle;
    final end = start + targetRotation;

    _wheelCtrl.reset();
    final anim = Tween<double>(
      begin: start,
      end: end,
    ).animate(CurvedAnimation(parent: _wheelCtrl, curve: Curves.easeOutQuart));
    anim.addListener(() {
      setState(() => _currentAngle = anim.value);
    });

    await _wheelCtrl.forward();
    if (!mounted) return;

    await prefs.setString(_dateKey, today);
    await prefs.setString(_prizeKey, target.code);

    setState(() {
      _spinning = false;
      _activePrize = target;
    });
  }

  void _tapChallengeTarget(int idx) {
    setState(() {
      _activeTarget = (idx + math.Random().nextInt(3) + 1) % 3;
      _memoryScore += 10;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Privilèges & Défis Cox',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          radius: 24,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ---- ROUE DES PRIVILÈGES (1 tirage / jour, bons conditionnés) ----
              Row(
                children: [
                  SizedBox(
                    width: 104,
                    height: 104,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.rotate(
                          angle: _currentAngle,
                          child: CustomPaint(
                            size: const Size(96, 96),
                            painter: _WheelPainter(),
                          ),
                        ),
                        // Aiguille fixe en haut
                        Positioned(
                          top: 0,
                          child: Icon(
                            Icons.arrow_drop_down_rounded,
                            color: AppColors.champagne,
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Roue des Privilèges',
                          style: TextStyle(
                            color: AppColors.champagne,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _activePrize != null
                              ? '${_activePrize!.title} — ${_activePrize!.condition}'
                              : 'Tournez la roue pour débloquer un avantage conditionné (1 fois par jour).',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        if (_activePrize != null) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.champagne.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.champagne.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                            child: Text(
                              'CODE : ${_activePrize!.code}',
                              style: const TextStyle(
                                color: AppColors.champagne,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: _spinning ? null : _spinWheel,
                          icon: const Icon(Icons.casino_rounded, size: 16),
                          label: Text(
                            _activePrize != null
                                ? 'Privilège du jour actif'
                                : 'Tourner la roue',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(color: Colors.white12, height: 1),
              ),

              // ---- DÉFI DU CONNAISSEUR (Points fidélité, sans crédit FCFA direct) ----
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Défi du Connaisseur',
                    style: TextStyle(
                      color: AppColors.champagne,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Points : $_memoryScore',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Sélectionnez les spécialités signatures pour cumuler des points de fidélité (non convertibles en espèces).',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 112,
                child: Stack(
                  alignment: Alignment.center,
                  children: List.generate(3, (i) {
                    final active = _activeTarget == i;
                    final dx = (i - 1) * 92.0;
                    final dy = active ? -6.0 : 14.0;
                    return AnimatedPositioned(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      left: MediaQuery.of(context).size.width / 2 - 78 + dx,
                      top: 38 + dy,
                      child: GestureDetector(
                        onTap: () => _tapChallengeTarget(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: active ? 68 : 56,
                          height: active ? 68 : 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: active
                                ? AppColors.primary
                                : AppColors.surfaceLight,
                            boxShadow: active
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.45,
                                      ),
                                      blurRadius: 14,
                                    ),
                                  ]
                                : [],
                          ),
                          child: Icon(
                            [
                              Icons.lunch_dining_rounded,
                              Icons.local_pizza_rounded,
                              Icons.fastfood_rounded,
                            ][i],
                            color: AppColors.white,
                            size: active ? 30 : 24,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WheelPainter extends CustomPainter {
  static const _colors = [
    Color(0xFFF16B3F),
    Color(0xFF2E1418),
    Color(0xFFF5C27A),
    Color(0xFF3A221C),
    Color(0xFFB9472B),
    Color(0xFF493B35),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final sweep = 2 * math.pi / _colors.length;

    for (int i = 0; i < _colors.length; i++) {
      final paint = Paint()..color = _colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep,
        true,
        paint,
      );
    }

    // Anneau extérieur doré
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFF5C27A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(center, 10, Paint()..color = const Color(0xFF1A1408));
    canvas.drawCircle(center, 6, Paint()..color = const Color(0xFFF5C27A));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ================= JOURNAL DU MONDE EN DIRECT (RFI AFRIQUE) =================
class _LiveWorldNewsSection extends StatefulWidget {
  const _LiveWorldNewsSection();

  @override
  State<_LiveWorldNewsSection> createState() => _LiveWorldNewsSectionState();
}

class _LiveWorldNewsSectionState extends State<_LiveWorldNewsSection> {
  List<NewsItem> _news = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await NewsService.fetchWorldNews();
    if (!mounted) return;
    setState(() {
      _news = items.take(4).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Annonces & Journal du Monde',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            GestureDetector(
              onTap: _load,
              child: const Icon(
                Icons.refresh_rounded,
                color: AppColors.champagne,
                size: 22,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.champagne,
              ),
            ),
          )
        else if (_news.isEmpty)
          const Text(
            'Impossible de charger les actualités pour le moment.',
            style: TextStyle(color: AppColors.textSecondary),
          )
        else
          ..._news.asMap().entries.map((entry) {
            final idx = entry.key;
            final n = entry.value;
            return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: AppColors.backgroundSecondary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                          title: Text(
                            n.title,
                            style: const TextStyle(
                              color: AppColors.champagne,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          content: Text(
                            n.description,
                            style: const TextStyle(
                              color: AppColors.white,
                              height: 1.45,
                            ),
                          ),
                          actions: [
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                              ),
                              child: const Text('Fermer'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: GlassCard(
                      radius: 18,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.title,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            n.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .animate()
                .fadeIn(duration: 400.ms, delay: (idx * 70).ms)
                .slideX(
                  begin: -0.08,
                  end: 0,
                  duration: 450.ms,
                  curve: Curves.easeOutCubic,
                );
          }),
      ],
    );
  }
}
