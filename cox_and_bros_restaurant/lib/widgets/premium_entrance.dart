import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

class PremiumEntrance extends StatelessWidget {
  final Widget child;
  final int delay;
  final double distance;

  const PremiumEntrance({
    super.key,
    required this.child,
    this.delay = 0,
    this.distance = 20,
  });

  @override
  Widget build(BuildContext context) {
    return child
        .animate()
        .fadeIn(
          duration: 450.ms,
          delay: Duration(milliseconds: delay),
        )
        .slideY(
          begin: distance / 100,
          end: 0,
          duration: 450.ms,
          delay: Duration(milliseconds: delay),
          curve: Curves.easeOutCubic,
        );
  }
}
