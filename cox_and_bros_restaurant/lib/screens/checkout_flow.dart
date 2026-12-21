import 'dart:convert';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:kkiapay_flutter_sdk/kkiapay_flutter_sdk.dart';

import '../models/app_models.dart';
import '../models/fast_food_dishes.dart' as catalog;
import '../theme/app_colors.dart';
import '../widgets/cox_bros_prestige_logo.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/glass_card.dart';

class CheckoutScreen extends StatefulWidget {
  final double totalPrice;
  const CheckoutScreen({super.key, required this.totalPrice});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _delivery = 'livraison';
  String _payment = 'mixx';
  double _distance = 0;
  double _fee = 0;
  final _phone = TextEditingController();
  final LatLng _restaurant = const LatLng(6.1867, 1.2061);

  bool _isProcessingPayment = false;

  double get _subtotal => CartManager.instance.isEmpty
      ? widget.totalPrice
      : CartManager.instance.totalCfa.toDouble();

  double get _grandTotal => _subtotal + (_delivery == 'livraison' ? _fee : 0);

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _updateFee() {
    if (_delivery == 'retrait' || _distance == 0) {
      _fee = 0;
    } else if (_distance <= 3) {
      _fee = 500;
    } else {
      _fee = 500 + ((_distance - 3).ceil() * 200);
    }
  }

  String _formatPhone(String raw) {
    var c = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (c.startsWith('0')) c = c.substring(1);
    if (!c.startsWith('228')) c = '228$c';
    return c;
  }

  /// Ouvre la fiche de modification ("Changer") d'un article du panier
  Future<void> _openEditItemSheet(CartItem item) async {
    int qty = item.quantity;
    final dish = catalog.FastFoodDishes.all
        .where((d) => d.id == item.id)
        .cast<catalog.FastDish?>()
        .firstWhere((d) => d != null, orElse: () => null);
    String selectedOptionLabel = '';
    int optionExtra = 0;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final unitTotal = item.unitPriceCfa + optionExtra;
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSecondary.withValues(
                        alpha: 0.95,
                      ),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: AppColors.champagne.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: SmartAssetImage(
                                candidatePaths: [item.imageAsset],
                                width: 56,
                                height: 56,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    item.subtitle,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(ctx),
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Choix de taille / garniture si le plat possède des options
                        if (dish != null && dish.optionGroups.isNotEmpty) ...[
                          const Text(
                            'Personnaliser',
                            style: TextStyle(
                              color: AppColors.champagne,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...dish.optionGroups.map((group) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  group.title,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: group.options.map((opt) {
                                    final active =
                                        selectedOptionLabel == opt.label;
                                    return GestureDetector(
                                      onTap: () => setModalState(() {
                                        selectedOptionLabel = opt.label;
                                        optionExtra = opt.extraPriceCfa;
                                      }),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 7,
                                        ),
                                        decoration: BoxDecoration(
                                          color: active
                                              ? AppColors.primary.withValues(
                                                  alpha: 0.28,
                                                )
                                              : AppColors.surface,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: active
                                                ? AppColors.champagne
                                                : AppColors.border,
                                          ),
                                        ),
                                        child: Text(
                                          opt.extraPriceCfa > 0
                                              ? '${opt.label} (+${opt.extraPriceCfa} F)'
                                              : opt.label,
                                          style: TextStyle(
                                            color: active
                                                ? AppColors.champagne
                                                : AppColors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 10),
                              ],
                            );
                          }),
                        ],

                        // Quantité
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Quantité',
                              style: TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            Row(
                              children: [
                                _qtyBtn(
                                  icon: Icons.remove_rounded,
                                  onTap: () => setModalState(() {
                                    if (qty > 1) qty--;
                                  }),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: Text(
                                    '$qty',
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                _qtyBtn(
                                  icon: Icons.add_rounded,
                                  onTap: () => setModalState(() => qty++),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // Actions : Retirer / Enregistrer
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  CartManager.instance.removeItem(
                                    item.id,
                                    item.subtitle,
                                  );
                                  Navigator.pop(ctx);
                                },
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.error,
                                  size: 18,
                                ),
                                label: const Text(
                                  'Retirer',
                                  style: TextStyle(
                                    color: AppColors.error,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: AppColors.error,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                onPressed: () {
                                  final newSubtitle =
                                      selectedOptionLabel.isEmpty
                                      ? item.subtitle
                                      : '${item.subtitle} · $selectedOptionLabel';
                                  CartManager.instance.updateItem(
                                    oldId: item.id,
                                    oldSubtitle: item.subtitle,
                                    newId: item.id,
                                    newTitle: item.title,
                                    newSubtitle: newSubtitle,
                                    newUnitPriceCfa: unitTotal,
                                    newImageAsset: item.imageAsset,
                                    newQuantity: qty,
                                  );
                                  Navigator.pop(ctx);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  'Changer · ${(unitTotal * qty)} F',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _qtyBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: AppColors.champagne, size: 18),
      ),
    );
  }

  Future<void> _processPayment() async {
    if (_isProcessingPayment) return;
    setState(() => _isProcessingPayment = true);

    try {
      final kkiapay = KKiaPay(
        amount: _grandTotal.toInt(),
        apikey: '920199d0f70d11f19f38dd9ec16fb98a',
        sandbox: true,
        phone: _formatPhone(_phone.text),
        name: 'Client Restaurant Cox & Bros',
        email: 'client@coxandbros.tg',
        countries: const ['BJ', 'TG', 'CI', 'SN', 'BF', 'ML', 'NE', 'GN', 'CM'],
        callback: (response, ctx) {
          if (ctx.mounted) {
            Navigator.of(ctx, rootNavigator: true).maybePop();
          }
          if (mounted) setState(() => _isProcessingPayment = false);

          final status = response['status']?.toString().toUpperCase();

          if (status == 'SUCCESS') {
            _saveOrderAndGoTracking();
          } else if (status == 'FAILED') {
            _showPaymentError(
              'Le paiement a échoué. Vérifiez votre solde ou réessayez.',
            );
          } else if (status == 'DISMISSED' || status == 'CANCELLED') {
            _showPaymentError('Paiement annulé.');
          } else {
            _showPaymentError('Le paiement n\'a pas abouti. Réessayez.');
          }
        },
      );

      await Navigator.push(context, MaterialPageRoute(builder: (_) => kkiapay));

      if (mounted) setState(() => _isProcessingPayment = false);
    } catch (e) {
      if (mounted) setState(() => _isProcessingPayment = false);
      _showPaymentError('Erreur de paiement : $e');
    }
  }

  void _showPaymentError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  void _saveOrderAndGoTracking() {
    final summary = CartManager.instance.items
        .map((e) => '${e.title} x${e.quantity}')
        .join(', ');
    final orderId = 'CB-${DateTime.now().millisecondsSinceEpoch % 100000}';

    OrderHistoryManager.instance.addOrder(
      ClientOrder(
        id: orderId,
        createdAt: DateTime.now(),
        productSummary: summary.isEmpty
            ? 'Commande Restaurant Cox & Bros'
            : summary,
        totalCfa: _grandTotal.toInt(),
        deliveryMode: _delivery == 'livraison'
            ? 'Livraison à domicile'
            : 'Retrait sur place',
        location: _delivery == 'livraison'
            ? 'Livraison · ${_distance.toStringAsFixed(1)} km'
            : 'Restaurant Cox & Bros, Agoè-Nyivé',
        managerName: 'Gilbert K. SESSOU',
        delivererName: _delivery == 'livraison' ? 'Kossi A.' : '—',
        delivererId: _delivery == 'livraison' ? 'LIV-001' : '—',
        status: 'Confirmée',
      ),
    );
    CartManager.instance.clear();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrderTrackingScreen(
          totalCfa: _grandTotal.toInt(),
          mode: _delivery,
          orderId: orderId,
        ),
      ),
    );
  }

  Future<void> _onPayPressed() async {
    if (_delivery == 'livraison' && _distance == 0) {
      _showPaymentError('Veuillez sélectionner une adresse sur la carte.');
      return;
    }

    if ((_payment == 'mixx' || _payment == 'moov') &&
        _phone.text.trim().length < 8) {
      _showPaymentError('Veuillez entrer un numéro de mobile money valide.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Confirmer la commande ?',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w900),
        ),
        content: Text(
          'Total à régler : ${_grandTotal.toInt()} FCFA\n'
          'Mode : ${_delivery == 'livraison' ? 'Livraison à domicile' : 'Retrait sur place'}',
          style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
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
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Payer maintenant',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _processPayment();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: CartManager.instance,
        builder: (context, _) {
          final items = CartManager.instance.items;

          return Stack(
            children: [
              const Positioned.fill(child: _CheckoutBackground()),

              SafeArea(
                child: Column(
                  children: [
                    // En-tête
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const GlassCard(
                              radius: 21,
                              padding: EdgeInsets.all(10),
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: AppColors.white,
                                size: 17,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const CoxBrosPrestigeLogo(size: 40, showMotto: false),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Finaliser la commande',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  'Paiement sécurisé Cox & Bros',
                                  style: TextStyle(
                                    color: AppColors.champagne,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Corps défilable
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                        physics: const BouncingScrollPhysics(),
                        children: [
                          // 1. VOTRE COMMANDE AVEC BOUTONS RETIRER & CHANGER
                          _sectionTitle(
                            'Votre commande',
                            Icons.receipt_long_rounded,
                          ),
                          const SizedBox(height: 10),
                          if (items.isEmpty)
                            LiquidGlassCard(
                              radius: 22,
                              padding: const EdgeInsets.all(18),
                              child: const Column(
                                children: [
                                  Icon(
                                    Icons.shopping_bag_outlined,
                                    color: AppColors.champagne,
                                    size: 34,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Votre panier est vide',
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Ajoutez des plats depuis le menu.',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            LiquidGlassCard(
                              radius: 22,
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                children: items.map((e) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface.withValues(
                                          alpha: 0.65,
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: AppColors.border.withValues(
                                            alpha: 0.6,
                                          ),
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                child: SmartAssetImage(
                                                  candidatePaths: [
                                                    e.imageAsset,
                                                  ],
                                                  width: 50,
                                                  height: 50,
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      e.title,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        color: AppColors.white,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        fontSize: 13.5,
                                                      ),
                                                    ),
                                                    Text(
                                                      '${e.subtitle} · x${e.quantity}',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        color: AppColors
                                                            .textSecondary,
                                                        fontSize: 11.5,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                '${e.totalCfa} F',
                                                style: const TextStyle(
                                                  color: AppColors.champagne,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 13.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          // Boutons d'action : Retirer & Changer + Ajustement rapide
                                          Row(
                                            children: [
                                              // Stepper -
                                              _miniActionBtn(
                                                icon: Icons.remove_rounded,
                                                label: '',
                                                color: Colors.white70,
                                                onTap: () => CartManager
                                                    .instance
                                                    .decrement(
                                                      e.id,
                                                      e.subtitle,
                                                    ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                '${e.quantity}',
                                                style: const TextStyle(
                                                  color: AppColors.white,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              // Stepper +
                                              _miniActionBtn(
                                                icon: Icons.add_rounded,
                                                label: '',
                                                color: AppColors.champagne,
                                                onTap: () => CartManager
                                                    .instance
                                                    .increment(
                                                      e.id,
                                                      e.subtitle,
                                                    ),
                                              ),
                                              const Spacer(),
                                              // Bouton Changer
                                              _miniActionBtn(
                                                icon: Icons.tune_rounded,
                                                label: 'Changer',
                                                color: AppColors.champagne,
                                                onTap: () =>
                                                    _openEditItemSheet(e),
                                              ),
                                              const SizedBox(width: 8),
                                              // Bouton Retirer
                                              _miniActionBtn(
                                                icon: Icons
                                                    .delete_outline_rounded,
                                                label: 'Retirer',
                                                color: AppColors.error,
                                                onTap: () => CartManager
                                                    .instance
                                                    .removeItem(
                                                      e.id,
                                                      e.subtitle,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          const SizedBox(height: 18),

                          // 2. MODE DE RÉCEPTION
                          _sectionTitle(
                            'Mode de réception',
                            Icons.delivery_dining_rounded,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _deliveryCard(
                                  id: 'livraison',
                                  title: 'Livraison',
                                  subtitle: 'À domicile',
                                  icon: Icons.delivery_dining_rounded,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _deliveryCard(
                                  id: 'retrait',
                                  title: 'Retrait',
                                  subtitle: 'Sur place',
                                  icon: Icons.storefront_rounded,
                                ),
                              ),
                            ],
                          ),

                          if (_delivery == 'livraison') ...[
                            const SizedBox(height: 12),
                            GestureDetector(
                              onTap: () async {
                                final result = await Navigator.push<double>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MapLocationScreen(
                                      restaurant: _restaurant,
                                    ),
                                  ),
                                );
                                if (result != null) {
                                  setState(() => _distance = result);
                                  _updateFee();
                                }
                              },
                              child: LiquidGlassCard(
                                radius: 18,
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(9),
                                      decoration: BoxDecoration(
                                        color: Colors.blueAccent.withValues(
                                          alpha: 0.18,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.map_rounded,
                                        color: Colors.lightBlueAccent,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _distance == 0
                                                ? 'Choisir l’adresse sur la carte'
                                                : 'Distance : ${_distance.toStringAsFixed(1)} km',
                                            style: const TextStyle(
                                              color: AppColors.white,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _distance == 0
                                                ? 'Appuyez pour indiquer votre position'
                                                : 'Frais de livraison : ${_fee.toInt()} FCFA',
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: Colors.white54,
                                      size: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 20),

                          // 3. MOYEN DE PAIEMENT
                          _sectionTitle(
                            'Moyen de paiement',
                            Icons.account_balance_wallet_rounded,
                          ),
                          const SizedBox(height: 10),
                          _payOption(
                            'mixx',
                            'Mixx By Yas',
                            'Paiement mobile rapide',
                            Icons.phone_android_rounded,
                            Colors.lightBlueAccent,
                          ),
                          _payOption(
                            'moov',
                            'Moov Money',
                            'Paiement mobile',
                            Icons.phone_android_rounded,
                            Colors.greenAccent,
                          ),
                          _payOption(
                            'carte',
                            'Carte bancaire',
                            'Visa / Mastercard',
                            Icons.credit_card_rounded,
                            Colors.orangeAccent,
                          ),

                          if (_payment == 'mixx' || _payment == 'moov') ...[
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 14,
                                  sigmaY: 14,
                                ),
                                child: TextField(
                                  controller: _phone,
                                  keyboardType: TextInputType.phone,
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Numéro Mobile Money',
                                    hintStyle: const TextStyle(
                                      color: Colors.white38,
                                    ),
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Icon(
                                            Icons.phone_rounded,
                                            color: AppColors.champagne,
                                            size: 18,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            '+228',
                                            style: TextStyle(
                                              color: AppColors.champagne,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withValues(
                                      alpha: 0.07,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 15,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.lock_rounded,
                                color: Colors.greenAccent,
                                size: 15,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Transaction cryptée et sécurisée par Kkiapay',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ---- BARRE DE PAIEMENT EN BAS ----
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundSecondary.withValues(
                              alpha: 0.92,
                            ),
                          ),
                          child: SafeArea(
                            top: false,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Sous-total',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    Text(
                                      '${_subtotal.toInt()} FCFA',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                if (_delivery == 'livraison') ...[
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Frais de livraison',
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                      Text(
                                        '${_fee.toInt()} FCFA',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 10),
                                  child: Divider(
                                    color: Colors.white12,
                                    height: 1,
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Total à payer',
                                      style: TextStyle(
                                        color: AppColors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      '${_grandTotal.toInt()} FCFA',
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton.icon(
                                    onPressed:
                                        (_isProcessingPayment || items.isEmpty)
                                        ? null
                                        : _onPayPressed,
                                    icon: const Icon(
                                      Icons.lock_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      'Payer ${_grandTotal.toInt()} FCFA',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      elevation: 0,
                                    ),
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
              ),

              // ---- LOADER INTERNE ----
              if (_isProcessingPayment)
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.65),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundSecondary,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 42,
                                height: 42,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3.2,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Initialisation du paiement...',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _miniActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: label.isEmpty ? 7 : 10,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 15),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.champagne, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 15.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _deliveryCard({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final active = _delivery == id;
    return GestureDetector(
      onTap: () => setState(() {
        _delivery = id;
        _updateFee();
      }),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: active
                  ? AppColors.primary.withValues(alpha: 0.22)
                  : AppColors.surface.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      icon,
                      color: active ? AppColors.champagne : Colors.white60,
                      size: 22,
                    ),
                    Icon(
                      active
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked,
                      color: active ? AppColors.champagne : Colors.white24,
                      size: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: TextStyle(
                    color: active ? AppColors.white : Colors.white70,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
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
          ),
        ),
      ),
    );
  }

  Widget _payOption(
    String id,
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    final active = _payment == id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => setState(() => _payment = id),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: active
                    ? Colors.white.withValues(alpha: 0.13)
                    : AppColors.surface.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: active ? 0.22 : 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: active ? color : Colors.white54,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: active ? AppColors.white : Colors.white70,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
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
                  ),
                  Icon(
                    active
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: active ? color : Colors.white24,
                    size: 20,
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

class _CheckoutBackground extends StatelessWidget {
  const _CheckoutBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1C0E0B), Color(0xFF100D0C), Color(0xFF170B12)],
            ),
          ),
        ),
        Positioned(
          top: -60,
          right: -60,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.28),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 120,
          left: -70,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFE63946).withValues(alpha: 0.24),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class MapLocationScreen extends StatefulWidget {
  final LatLng restaurant;
  const MapLocationScreen({super.key, required this.restaurant});

  @override
  State<MapLocationScreen> createState() => _MapLocationScreenState();
}

class _MapLocationScreenState extends State<MapLocationScreen> {
  final _mapController = MapController();
  LatLng? _selected;
  double _distance = 0;
  bool _loadingRoute = false;

  Future<void> _getMyLocation() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    final p = LatLng(pos.latitude, pos.longitude);
    _mapController.move(p, 15);
    _calculateRoute(p);
  }

  Future<void> _calculateRoute(LatLng dest) async {
    setState(() {
      _selected = dest;
      _loadingRoute = true;
    });
    try {
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${widget.restaurant.longitude},${widget.restaurant.latitude};'
        '${dest.longitude},${dest.latitude}?overview=false',
      );
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final meters = data['routes'][0]['distance'] as double;
        setState(() => _distance = meters / 1000);
      } else {
        throw Exception('OSRM');
      }
    } catch (_) {
      const d = Distance();
      setState(
        () => _distance = d.as(LengthUnit.Kilometer, widget.restaurant, dest),
      );
    } finally {
      if (mounted) setState(() => _loadingRoute = false);
    }
  }

  Future<void> _openMaps() async {
    if (_selected == null) return;
    final geo = Uri.parse(
      'geo:${_selected!.latitude},${_selected!.longitude}'
      '?q=${_selected!.latitude},${_selected!.longitude}',
    );
    if (await canLaunchUrl(geo)) {
      await launchUrl(geo, mode: LaunchMode.externalApplication);
    } else {
      final web = Uri.parse(
        'https://www.google.com/maps/dir/?api=1'
        '&destination=${_selected!.latitude},${_selected!.longitude}'
        '&travelmode=driving',
      );
      await launchUrl(web, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text(
          'Adresse de livraison',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w800),
        ),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.restaurant,
              initialZoom: 13,
              onTap: (_, p) => _calculateRoute(p),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'cox_bros_restaurant',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: widget.restaurant,
                    width: 50,
                    height: 50,
                    child: const Icon(
                      Icons.store_rounded,
                      color: AppColors.primary,
                      size: 40,
                    ),
                  ),
                  if (_selected != null)
                    Marker(
                      point: _selected!,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Colors.lightBlueAccent,
                        size: 40,
                      ),
                    ),
                ],
              ),
            ],
          ),
          Positioned(
            right: 16,
            bottom: 210,
            child: FloatingActionButton(
              backgroundColor: AppColors.white,
              onPressed: _getMyLocation,
              child: const Icon(
                Icons.my_location_rounded,
                color: AppColors.background,
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundSecondary.withValues(
                      alpha: 0.94,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Distance par la route',
                              style: TextStyle(color: Colors.white70),
                            ),
                            _loadingRoute
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.champagne,
                                    ),
                                  )
                                : Text(
                                    '${_distance.toStringAsFixed(1)} km',
                                    style: const TextStyle(
                                      color: AppColors.champagne,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                          ],
                        ),
                        if (_selected != null)
                          TextButton.icon(
                            onPressed: _openMaps,
                            icon: const Icon(
                              Icons.map_rounded,
                              color: Colors.greenAccent,
                            ),
                            label: const Text(
                              'Ouvrir dans Google Maps',
                              style: TextStyle(color: Colors.greenAccent),
                            ),
                          ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _selected == null || _distance == 0
                                ? null
                                : () => Navigator.pop(context, _distance),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Confirmer cette adresse',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderTrackingScreen extends StatefulWidget {
  final int totalCfa;
  final String mode;
  final String? orderId;

  const OrderTrackingScreen({
    super.key,
    required this.totalCfa,
    required this.mode,
    this.orderId,
  });

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  int _step = 1;
  int _food = 0;
  int _service = 0;
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text(
          'Suivi de commande',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w800),
        ),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.restaurant_menu_rounded,
                      color: AppColors.champagne,
                      size: 50,
                    ),
                    const SizedBox(height: 10),
                    if (widget.orderId != null) ...[
                      Text(
                        'Commande ${widget.orderId}',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      [
                        'Commande confirmée',
                        'En préparation',
                        widget.mode == 'livraison'
                            ? 'Livreur en route'
                            : 'Prête à retirer',
                        'Terminée',
                      ][_step],
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: List.generate(
                        4,
                        (i) => Expanded(
                          child: Container(
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: i <= _step
                                  ? AppColors.primary
                                  : Colors.white12,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Total payé : ${widget.totalCfa} FCFA',
                      style: const TextStyle(
                        color: AppColors.champagne,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_step < 3) ...[
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () => setState(() => _step++),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white12,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Simuler l\'étape suivante (test)'),
            ),
          ],
          if (_step == 3) ...[
            const SizedBox(height: 20),
            LiquidGlassCard(
              radius: 24,
              padding: const EdgeInsets.all(18),
              child: _sent
                  ? const Column(
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          color: Colors.greenAccent,
                          size: 50,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Merci pour votre avis !',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Appréciez votre expérience',
                          style: TextStyle(
                            color: AppColors.champagne,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Qualité du repas',
                          style: TextStyle(color: Colors.white70),
                        ),
                        _stars(_food, (v) => setState(() => _food = v)),
                        const SizedBox(height: 10),
                        const Text(
                          'Service & Livraison',
                          style: TextStyle(color: Colors.white70),
                        ),
                        _stars(_service, (v) => setState(() => _service = v)),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              if (_food == 0 || _service == 0) return;
                              setState(() => _sent = true);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Envoyer mon avis',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stars(int value, ValueChanged<int> onChanged) {
    return Row(
      children: List.generate(5, (i) {
        final idx = i + 1;
        return GestureDetector(
          onTap: () => onChanged(idx),
          child: Icon(
            idx <= value ? Icons.star_rounded : Icons.star_outline_rounded,
            color: idx <= value ? AppColors.champagne : Colors.white30,
            size: 34,
          ),
        );
      }),
    );
  }
}
