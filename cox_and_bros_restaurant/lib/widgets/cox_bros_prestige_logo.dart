import 'package:material_ui/material_ui.dart';

class CoxBrosPrestigeLogo extends StatelessWidget {
  final double size;
  final bool showMotto;

  const CoxBrosPrestigeLogo({
    super.key,
    this.size = 220,
    this.showMotto = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: size * 0.14,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: ClipOval(
        child: Transform.scale(
          // Zoom léger (1.08) pour rogner le fond blanc autour du cercle
          scale: 1.08,
          child: Image.asset(
            'assets/logo/cox_bros_logo.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: const Color(0xFF14100E),
              alignment: Alignment.center,
              child: Icon(
                Icons.restaurant_rounded,
                color: const Color(0xFFD4AF37),
                size: size * 0.45,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
