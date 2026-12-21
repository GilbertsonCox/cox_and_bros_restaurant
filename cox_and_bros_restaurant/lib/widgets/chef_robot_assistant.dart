import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/app_models.dart';
import '../models/fast_food_dishes.dart';
import '../screens/checkout_flow.dart';
import '../screens/pizza_builder.dart';
import '../services/ai_service.dart';
import '../theme/app_colors.dart';
import '../services/auto_learning_brain.dart';

class ChefRobotAssistant extends StatefulWidget {
  final VoidCallback? onOpenMenu;
  const ChefRobotAssistant({super.key, this.onOpenMenu});

  @override
  State<ChefRobotAssistant> createState() => _ChefRobotAssistantState();
}

class _ChefRobotAssistantState extends State<ChefRobotAssistant> {
  void _openAssistant() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ChefChatSheet(onOpenMenu: widget.onOpenMenu),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _openAssistant,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.champagne.withValues(alpha: 0.45),
                  ),
                ),
                child: const Text(
                  'Chef Cox IA 🤖',
                  style: TextStyle(
                    color: AppColors.champagne,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: _openAssistant,
          child:
              Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.surfaceLight,
                          AppColors.backgroundSecondary,
                        ],
                      ),
                      border: Border.all(
                        color: AppColors.champagne,
                        width: 1.6,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.45),
                          blurRadius: 18,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: CustomPaint(painter: _ChefRobotPainter()),
                    ),
                  )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .moveY(
                    begin: -3,
                    end: 3,
                    duration: 1800.ms,
                    curve: Curves.easeInOut,
                  ),
        ),
      ],
    );
  }
}

class _ChefRobotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;

    final bgPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.35),
              AppColors.backgroundSecondary,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(cx, size.height / 2),
              radius: size.width / 2,
            ),
          );
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Toque de chef
    final hatPaint = Paint()..color = const Color(0xFFF8F4F0);
    final hatPath = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx - 10, 17), radius: 9))
      ..addOval(Rect.fromCircle(center: Offset(cx, 13), radius: 10))
      ..addOval(Rect.fromCircle(center: Offset(cx + 10, 17), radius: 9))
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 12, 18, 24, 7),
          const Radius.circular(3),
        ),
      );
    canvas.drawPath(hatPath, hatPaint);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 12, 23, 24, 4),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors.champagne,
    );

    // Tête
    final headRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 18, 28, 36, 24),
      const Radius.circular(10),
    );
    canvas.drawRRect(headRect, Paint()..color = const Color(0xFF222028));
    canvas.drawRRect(
      headRect,
      Paint()
        ..color = AppColors.champagne.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Antenne
    canvas.drawLine(
      Offset(cx, 28),
      Offset(cx, 23),
      Paint()
        ..color = AppColors.champagne
        ..strokeWidth = 2,
    );
    canvas.drawCircle(Offset(cx, 22), 2.5, Paint()..color = AppColors.primary);

    // Yeux
    final eyePaint = Paint()..color = AppColors.champagne;
    canvas.drawCircle(Offset(cx - 7, 39), 3.2, eyePaint);
    canvas.drawCircle(Offset(cx + 7, 39), 3.2, eyePaint);

    // Sourire
    final smilePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, 43), width: 12, height: 7),
      0.15,
      math.pi - 0.3,
      false,
      smilePaint,
    );

    // Joues
    canvas.drawCircle(
      Offset(cx - 11, 43),
      2,
      Paint()..color = AppColors.primary.withValues(alpha: 0.55),
    );
    canvas.drawCircle(
      Offset(cx + 11, 43),
      2,
      Paint()..color = AppColors.primary.withValues(alpha: 0.55),
    );

    // Corps
    final bodyPath = Path()
      ..moveTo(cx - 14, 52)
      ..lineTo(cx + 14, 52)
      ..lineTo(cx + 18, 62)
      ..lineTo(cx - 18, 62)
      ..close();
    canvas.drawPath(bodyPath, Paint()..color = AppColors.surfaceLight);

    canvas.drawCircle(Offset(cx - 4, 52), 2.2, eyePaint);
    canvas.drawCircle(Offset(cx + 4, 52), 2.2, eyePaint);
    canvas.drawCircle(Offset(cx, 52), 2, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ================= FEUILLE DE CONVERSATION =================
class _ChatMsg {
  final bool isUser;
  final String text;
  final String? action;
  final String? actionLabel;

  const _ChatMsg({
    required this.isUser,
    required this.text,
    this.action,
    this.actionLabel,
  });
}

class _ChefChatSheet extends StatefulWidget {
  final VoidCallback? onOpenMenu;
  const _ChefChatSheet({this.onOpenMenu});

  @override
  State<_ChefChatSheet> createState() => _ChefChatSheetState();
}

class _ChefChatSheetState extends State<_ChefChatSheet> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMsg> _messages = [];
  bool _thinking = false;

  @override
  void initState() {
    super.initState();
    final profile = AuthManager.instance.profile;
    final first = (profile?.fullName.trim().isNotEmpty ?? false)
        ? profile!.fullName.trim().split(RegExp(r'\s+')).first
        : '';
    final wallet = profile?.walletCfa ?? 0;
    final greeting = first.isEmpty
        ? 'Bonjour ! Je suis Chef Cox 🤖, votre assistant culinaire. Envie d’une pizza sur mesure, d’un burger signature ou d’une promo du jour ?'
        : 'Bonjour $first ! 👋 Je suis Chef Cox 🤖. Votre portefeuille : ${ChefAiEngine.formatCfa(wallet.toInt())} FCFA. Envie d’une pizza sur mesure ou d’un conseil du chef ?';
    _messages.add(_ChatMsg(isUser: false, text: greeting));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String text) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty || _thinking) return;

    final history = _messages
        .where((m) => !m.isUser)
        .map((m) => m.text)
        .toList();

    setState(() {
      _messages.add(_ChatMsg(isUser: true, text: cleaned));
      _thinking = true;
    });
    _ctrl.clear();
    _scrollToEnd();

    final reply = await ChefAiEngine.answer(cleaned, history: history);
    if (!mounted) return;

    setState(() {
      _thinking = false;
      _messages.add(
        _ChatMsg(
          isUser: false,
          text: reply.text,
          action: reply.action,
          actionLabel: reply.actionLabel,
        ),
      );
    });
    _scrollToEnd();
  }

  Future<void> _handleAction(_ChatMsg m) async {
    final action = m.action;
    if (action == null) return;

    if (action.startsWith('add:')) {
      final id = action.substring(4);
      FastDish? dish;
      for (final d in FastFoodDishes.all) {
        if (d.id == id) {
          dish = d;
          break;
        }
      }
      if (dish == null) return;
      final cat = categoryById(dish.categoryId);
      await AutoLearningBrain.instance.reinforce(
        query: dish.name,
        targetId: dish.id,
        isCategory: false,
      );

      CartManager.instance.addItem(
        id: dish.id,
        title: dish.name,
        subtitle: cat?.name ?? 'Menu',
        unitPriceCfa: dish.priceCfa,
        imageAsset: dish.imageAsset,
      );
      setState(() {
        _messages.add(
          _ChatMsg(
            isUser: false,
            text:
                '✅ ${dish!.name} ajouté au panier. Total : ${ChefAiEngine.formatCfa(CartManager.instance.totalCfa)} FCFA.',
            action: 'checkout',
            actionLabel: 'Finaliser la commande',
          ),
        );
      });
      _scrollToEnd();
      return;
    }

    final nav = Navigator.of(context, rootNavigator: true);
    nav.pop();

    if (action == 'menu') {
      widget.onOpenMenu?.call();
    } else if (action == 'pizza') {
      nav.push(MaterialPageRoute(builder: (_) => const PizzaBuilderScreen()));
    } else if (action == 'checkout') {
      nav.push(
        MaterialPageRoute(
          builder: (_) => CheckoutScreen(
            totalPrice: CartManager.instance.totalCfa.toDouble(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.78,
            decoration: BoxDecoration(
              color: AppColors.backgroundSecondary.withValues(alpha: 0.96),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border(
                top: BorderSide(
                  color: AppColors.champagne.withValues(alpha: 0.45),
                  width: 1.3,
                ),
              ),
            ),
            child: Column(
              children: [
                // En-tête
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 14, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surface,
                          border: Border.all(
                            color: AppColors.champagne,
                            width: 1.3,
                          ),
                        ),
                        child: ClipOval(
                          child: CustomPaint(painter: _ChefRobotPainter()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Chef Cox — Assistant Virtuel',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'En ligne · Prêt à vous conseiller',
                              style: TextStyle(
                                color: Colors.greenAccent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),

                // Messages
                Expanded(
                  child: ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _messages.length + (_thinking ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i == _messages.length) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.champagne,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Chef Cox réfléchit…',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final m = _messages[i];
                      return Align(
                        alignment: m.isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          constraints: const BoxConstraints(maxWidth: 292),
                          decoration: BoxDecoration(
                            color: m.isUser
                                ? AppColors.primary
                                : AppColors.surface,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(m.isUser ? 18 : 4),
                              bottomRight: Radius.circular(m.isUser ? 4 : 18),
                            ),
                            border: m.isUser
                                ? null
                                : Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.text,
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                              if (m.action != null &&
                                  m.actionLabel != null) ...[
                                const SizedBox(height: 10),
                                GestureDetector(
                                  onTap: () => _handleAction(m),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.28,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.champagne.withValues(
                                          alpha: 0.55,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          color: AppColors.champagne,
                                          size: 15,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            m.actionLabel!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.champagne,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Actions rapides
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    children: [
                      _chip('Conseil du chef', () => _send('Conseil du chef')),
                      _chip('Pizza sur mesure', () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PizzaBuilderScreen(),
                          ),
                        );
                      }),
                      _chip('Promo du jour', () => _send('Promo du jour')),
                      _chip('Mon panier', () {
                        if (CartManager.instance.isEmpty) {
                          _send('Mon panier');
                        } else {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CheckoutScreen(
                                totalPrice: CartManager.instance.totalCfa
                                    .toDouble(),
                              ),
                            ),
                          );
                        }
                      }),
                      _chip('Livraison', () => _send('Infos livraison')),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Saisie texte
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          onSubmitted: _send,
                          style: const TextStyle(color: AppColors.white),
                          decoration: InputDecoration(
                            hintText: 'Posez votre question au Chef Cox...',
                            hintStyle: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                            filled: true,
                            fillColor: AppColors.surface,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _send(_ctrl.text),
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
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
  }

  Widget _chip(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.champagne.withValues(alpha: 0.4),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.champagne,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
