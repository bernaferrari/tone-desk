import 'dart:math' as math;

extension Rgb on int {
  double get r => ((this >> 16) & 255) / 255;
  double get g => ((this >> 8) & 255) / 255;
  double get b => (this & 255) / 255;
  String get hex => '#${(this & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  String get dartLiteral => 'Color(0xFF${hex.substring(1)})';
  String get oklchCss => Oklch.fromColor(this).toCss();
  double get luminance => .2126 * Oklch._toLinear(r) + .7152 * Oklch._toLinear(g) + .0722 * Oklch._toLinear(b);
}

/// OKLCH, the cylindrical form of Björn Ottosson's OKLab.
class const Oklch(
  final double l, // 0 .. 1
  final double c, // 0 .. ~0.37
  final double h, // 0 .. 360
) {
  factory fromColor(int color) {
    final r = _toLinear(color.r);
    final g = _toLinear(color.g);
    final b = _toLinear(color.b);

    final l_ = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    final m_ = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    final s_ = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);

    final okL = 0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_;
    final okA = 1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_;
    final okB = 0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_;

    var hue = math.atan2(okB, okA) * 180 / math.pi;
    if (hue < 0) hue += 360;
    return Oklch(okL.clamp(0.0, 1.0), math.sqrt(okA * okA + okB * okB), hue);
  }

  /// Gamut-maps by reducing chroma, so the hue never drifts.
  (double, double, double) toRgb() {
    final safeC = math.min(c, maxChroma(l, h));
    final (r, g, b) = _toLinearSrgb(l, safeC, h);
    return (_toGamma(r.clamp(0.0, 1.0)), _toGamma(g.clamp(0.0, 1.0)), _toGamma(b.clamp(0.0, 1.0)));
  }

  String toCss() {
    // Achromatic colors carry no meaningful hue.
    final hue = c < 0.0005 ? 0.0 : h;
    return 'oklch(${_trim(l * 100, 1)}% ${_trim(c, 3)} ${_trim(hue, 1)})';
  }

  static double maxChroma(double l, double h) {
    if (l <= 0.0005 || l >= 0.9995) return 0;
    var low = 0.0;
    var high = 0.37;
    for (var i = 0; i < 16; i++) {
      final mid = (low + high) / 2;
      final (r, g, b) = _toLinearSrgb(l, mid, h);
      const eps = 1e-4;
      final inside = r >= -eps && r <= 1 + eps && g >= -eps && g <= 1 + eps && b >= -eps && b <= 1 + eps;
      if (inside) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return low;
  }

  static (double, double, double) _toLinearSrgb(double l, double c, double h) {
    final rad = h * math.pi / 180;
    final a = c * math.cos(rad);
    final b = c * math.sin(rad);
    final l_ = l + 0.3963377774 * a + 0.2158037573 * b;
    final m_ = l - 0.1055613458 * a - 0.0638541728 * b;
    final s_ = l - 0.0894841775 * a - 1.2914855480 * b;
    final l3 = l_ * l_ * l_;
    final m3 = m_ * m_ * m_;
    final s3 = s_ * s_ * s_;
    return (
      4.0767416621 * l3 - 3.3077115913 * m3 + 0.2309699292 * s3,
      -1.2684380046 * l3 + 2.6097574011 * m3 - 0.3413193965 * s3,
      -0.0041960863 * l3 - 0.7034186147 * m3 + 1.7076147010 * s3,
    );
  }

  static double _toLinear(double c) => c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

  static double _toGamma(double c) => c <= 0.0031308 ? 12.92 * c : 1.055 * math.pow(c, 1 / 2.4).toDouble() - 0.055;

  static double _cbrt(double x) => x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();
}

String _trim(double value, int digits) {
  var text = value.toStringAsFixed(digits);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return text == '-0' ? '0' : text;
}
