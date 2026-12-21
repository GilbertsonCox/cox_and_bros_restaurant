import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class PremiumBackground extends StatelessWidget {
  final Widget child;

  const PremiumBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: Container(color: AppColors.background)),
        Positioned(
          top: -100,
          left: -100,
          child: _glow(AppColors.primary.withValues(alpha: 0.15), 260),
        ),
        Positioned(
          top: 300,
          right: -130,
          child: _glow(AppColors.champagne.withValues(alpha: 0.09), 280),
        ),
        Positioned(
          bottom: -120,
          left: 20,
          child: _glow(const Color(0xFF8E302C).withValues(alpha: 0.13), 300),
        ),
        Positioned.fill(child: child),
      ],
    );
  }

  Widget _glow(Color color, double size) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: color, blurRadius: 100, spreadRadius: 35),
          ],
        ),
      ),
    );
  }
}
