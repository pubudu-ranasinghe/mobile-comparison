import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

class Palette {
  const Palette(
    this.brightness,
    this.background,
    this.surface,
    this.text,
    this.secondary,
    this.chip,
    this.barIdle,
    this.accent,
    this.danger,
  );

  final Brightness brightness;
  final Color background, surface, text, secondary, chip, barIdle, accent, danger;

  static const light = Palette(
    Brightness.light,
    Color(0xFFF7F6F3),
    Color(0xFFFFFFFF),
    Color(0xFF161618),
    Color(0xFF6E6E76),
    Color(0xFFECEAE5),
    Color(0xFFD9D6CF),
    Color(0xFF4F5DFF),
    Color(0xFFE5484D),
  );
  static const dark = Palette(
    Brightness.dark,
    Color(0xFF101012),
    Color(0xFF1C1C1F),
    Color(0xFFF4F4F5),
    Color(0xFF9A9AA3),
    Color(0xFF2A2A2F),
    Color(0xFF3A3A41),
    Color(0xFF7C86FF),
    Color(0xFFF2555A),
  );

  static Palette of(BuildContext context) => MediaQuery.platformBrightnessOf(context) == Brightness.dark ? dark : light;
}

const white = Color(0xFFFFFFFF);

/// The one spring used everywhere.
final pocketSpring = SpringDescription.withDampingRatio(mass: 1, stiffness: 300, ratio: 0.8);

/// Springs [controller] to [target]. [precision] is how close counts as arrived, in the value's units.
TickerFuture springTo(AnimationController controller, double target, {double precision = 0.001}) {
  return controller.animateWith(
    SpringSimulation(
      pocketSpring,
      controller.value,
      target,
      controller.velocity,
      tolerance: Tolerance(distance: precision, velocity: precision * 10),
      snapToEnd: true,
    ),
  );
}

/// One line of the system font.
class Label extends StatelessWidget {
  const Label(
    this.text, {
    super.key,
    this.size = 16,
    this.color,
    this.weight = FontWeight.w400,
    this.align,
    this.tabular = false,
  });

  final String text;
  final double size;
  final Color? color;
  final FontWeight weight;
  final TextAlign? align;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final apple = defaultTargetPlatform == TargetPlatform.iOS;
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: align,
      style: TextStyle(
        color: color ?? Palette.of(context).text,
        fontSize: size,
        fontWeight: weight,
        fontFamily: apple ? (size < 20 ? 'CupertinoSystemText' : 'CupertinoSystemDisplay') : null,
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      ),
    );
  }
}
