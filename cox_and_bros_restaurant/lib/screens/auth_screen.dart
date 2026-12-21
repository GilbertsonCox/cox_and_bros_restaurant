import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/app_models.dart';
import '../theme/app_colors.dart';
import '../widgets/cox_bros_prestige_logo.dart';
import '../widgets/glass_card.dart';
import '../widgets/premium_background.dart';
import '../widgets/premium_button.dart';
import '../widgets/premium_entrance.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isRegister = false;
  bool _obscure = true;
  bool _accepted = false;
  bool _busy = false;
  String? _error;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    final phone = _phoneCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    final name = _nameCtrl.text.trim();

    if (!_accepted) {
      setState(() => _error = 'Veuillez accepter les conditions.');
      return;
    }
    if (_isRegister && name.length < 2) {
      setState(() => _error = 'Entrez votre nom complet.');
      return;
    }
    if (phone.length < 8) {
      setState(() => _error = 'Numéro de téléphone invalide.');
      return;
    }
    if (pass.length < 4) {
      setState(() => _error = 'Mot de passe trop court.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      if (_isRegister) {
        await AuthManager.instance.register(
          fullName: name,
          phone: phone,
          password: pass,
        );
      } else {
        await AuthManager.instance.login(phone: phone, password: pass);
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Erreur : $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: PremiumBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ---- LOGO FLOTTANT ANIMÉ ----
                  PremiumEntrance(
                    child: CoxBrosPrestigeLogo(size: 92, showMotto: false)
                        .animate(
                          onPlay: (controller) =>
                              controller.repeat(reverse: true),
                        )
                        .moveY(
                          begin: -4,
                          end: 4,
                          duration: 2400.ms,
                          curve: Curves.easeInOut,
                        ),
                  ),

                  const SizedBox(height: 18),

                  // ---- CARTE GLASS ANIMÉE ----
                  PremiumEntrance(
                    delay: 120,
                    child: GlassCard(
                      radius: 28,
                      padding: const EdgeInsets.all(22),
                      blur: 18,
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Icône + titres animés au changement de mode
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, anim) =>
                                  FadeTransition(
                                    opacity: anim,
                                    child: ScaleTransition(
                                      scale: Tween(
                                        begin: 0.94,
                                        end: 1.0,
                                      ).animate(anim),
                                      child: child,
                                    ),
                                  ),
                              child: Column(
                                key: ValueKey(_isRegister),
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.16,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.restaurant_rounded,
                                      color: AppColors.primary,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    _isRegister
                                        ? 'Créer un compte'
                                        : 'Restaurant Cox & Bros',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.champagne,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _isRegister
                                        ? 'Rejoignez le cercle Cox & Bros'
                                        : 'Connectez-vous pour commander',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 20),

                            // ---- CHAMP NOM (mode inscription) ----
                            AnimatedSize(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              child: _isRegister
                                  ? Column(
                                      children: [
                                        PremiumEntrance(
                                          delay: 40,
                                          child: TextField(
                                            controller: _nameCtrl,
                                            textInputAction:
                                                TextInputAction.next,
                                            style: const TextStyle(
                                              color: AppColors.white,
                                            ),
                                            decoration: const InputDecoration(
                                              hintText: 'Nom complet',
                                              prefixIcon: Icon(
                                                Icons.person_outline_rounded,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                      ],
                                    )
                                  : const SizedBox.shrink(),
                            ),

                            // ---- TÉLÉPHONE ----
                            PremiumEntrance(
                              delay: 80,
                              child: TextField(
                                controller: _phoneCtrl,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                style: const TextStyle(color: AppColors.white),
                                decoration: const InputDecoration(
                                  hintText: 'Numéro de téléphone',
                                  prefixIcon: Icon(
                                    Icons.phone_iphone_rounded,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // ---- MOT DE PASSE ----
                            PremiumEntrance(
                              delay: 140,
                              child: TextField(
                                controller: _passCtrl,
                                obscureText: _obscure,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _submit(),
                                style: const TextStyle(color: AppColors.white),
                                decoration: InputDecoration(
                                  hintText: 'Mot de passe',
                                  prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                    color: AppColors.primary,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      child: Icon(
                                        _obscure
                                            ? Icons.visibility_off_rounded
                                            : Icons.visibility_rounded,
                                        key: ValueKey(_obscure),
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            // ---- CONDITIONS ANIMÉES ----
                            PremiumEntrance(
                              delay: 190,
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _accepted = !_accepted),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: _accepted
                                            ? AppColors.primary
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: _accepted
                                              ? AppColors.primary
                                              : AppColors.textSecondary,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: _accepted
                                          ? const Icon(
                                              Icons.check_rounded,
                                              size: 15,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    const Expanded(
                                      child: Text(
                                        'J’accepte les Termes, Conditions & Politique cookies',
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 11.5,
                                          height: 1.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // ---- ERREUR ANIMÉE ----
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.error.withValues(
                                        alpha: 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _error!,
                                      style: const TextStyle(
                                        color: AppColors.error,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  )
                                  .animate()
                                  .fadeIn(duration: 200.ms)
                                  .shakeX(amount: 4, duration: 300.ms),
                            ],

                            const SizedBox(height: 18),

                            // ---- BOUTON PREMIUM ----
                            PremiumEntrance(
                              delay: 230,
                              child: PremiumButton(
                                label: _isRegister
                                    ? 'Créer mon compte'
                                    : 'Se connecter',
                                icon: _isRegister
                                    ? Icons.person_add_alt_1_rounded
                                    : Icons.login_rounded,
                                loading: _busy,
                                onPressed: _submit,
                              ),
                            ),

                            const SizedBox(height: 14),

                            // ---- BASCULE CONNEXION / INSCRIPTION ----
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () => setState(() {
                                      _isRegister = !_isRegister;
                                      _error = null;
                                    }),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: Text(
                                  _isRegister
                                      ? 'Déjà un compte ? Se connecter'
                                      : 'Pas encore de compte ? S’inscrire',
                                  key: ValueKey(_isRegister),
                                  style: const TextStyle(
                                    color: AppColors.champagne,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
