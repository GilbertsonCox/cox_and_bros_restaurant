import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class LiquidGlassCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? glowColor;
  final VoidCallback? onTap;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding = const EdgeInsets.all(16),
    this.glowColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.14),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            // Plus de bordure épaisse : simple reflet spéculaire très fin
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.09),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, child: content);
  }
}

class SmartAssetImage extends StatelessWidget {
  final List<String> candidatePaths;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? fallback;

  const SmartAssetImage({
    super.key,
    required this.candidatePaths,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (candidatePaths.isEmpty) {
      return fallback ?? _defaultFallback();
    }
    return Image.asset(
      candidatePaths.first,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) {
        if (candidatePaths.length > 1) {
          return SmartAssetImage(
            candidatePaths: candidatePaths.sublist(1),
            width: width,
            height: height,
            fit: fit,
            fallback: fallback,
          );
        }
        return fallback ?? _defaultFallback();
      },
    );
  }

  Widget _defaultFallback() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF1F1614),
      alignment: Alignment.center,
      child: const Icon(Icons.restaurant, color: AppColors.gold),
    );
  }
}

class AppBackground extends StatelessWidget {
  final List<String> candidatePaths;
  final double overlayOpacity;
  final Widget child;

  const AppBackground({
    super.key,
    required this.candidatePaths,
    this.overlayOpacity = 0.5,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        SmartAssetImage(candidatePaths: candidatePaths, fit: BoxFit.cover),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: overlayOpacity * 0.55),
                const Color(0xFF0D0809).withValues(alpha: overlayOpacity),
                const Color(0xFF0D0809).withValues(alpha: 0.96),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
