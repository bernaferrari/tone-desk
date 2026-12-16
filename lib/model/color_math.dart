import 'dart:math' as math;

import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tone_desk_core/rgb.dart';

extension on Oklch {
  Color toColor() {
    final (r, g, b) = toRgb();
    return Color.from(alpha: 1, red: r, green: g, blue: b);
  }
}

extension ColorText on Color {
  String get hex => '#${toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

  String get hexBare => hex.substring(1);

  String get dartLiteral => 'Color(0xFF$hexBare)';

  String get oklchCss => Oklch.fromColor(toARGB32()).toCss();

  Hct get hct => Hct.fromInt(toARGB32());

  int get tone => hct.tone.round();

  /// Ink that reads on top of this color.
  Color get ink => computeLuminance() > 0.36 ? const Color(0xFF111114) : Colors.white;
}

/// WCAG 2 contrast ratio.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Parses hex (`#RGB`, `#RRGGBB`), `rgb()`, `hsl()`, and `oklch()`.
Color? parseColor(String raw) {
  final input = raw.trim().toLowerCase();
  if (input.isEmpty) return null;

  final hex = RegExp(r'^#?([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$').firstMatch(input);
  if (hex != null) {
    var digits = hex.group(1)!;
    if (digits.length == 3) digits = digits.split('').map((d) => '$d$d').join();
    if (digits.length == 8) digits = digits.substring(0, 6);
    return Color(int.parse('FF$digits', radix: 16));
  }

  final number = r'(-?[\d.]+)';
  final sep = r'\s*[,\s]\s*';

  final rgb = RegExp('^rgba?\\(\\s*$number$sep$number$sep$number').firstMatch(input);
  if (rgb != null) {
    int channel(int i) => double.parse(rgb.group(i)!).round().clamp(0, 255);
    return Color.fromARGB(255, channel(1), channel(2), channel(3));
  }

  final hsl = RegExp('^hsla?\\(\\s*$number(?:deg)?$sep$number%?$sep$number%?').firstMatch(input);
  if (hsl != null) {
    final h = double.parse(hsl.group(1)!) % 360;
    final s = (double.parse(hsl.group(2)!) / 100).clamp(0.0, 1.0);
    final l = (double.parse(hsl.group(3)!) / 100).clamp(0.0, 1.0);
    return HSLColor.fromAHSL(1, h, s, l).toColor();
  }

  final oklch = RegExp('^oklch\\(\\s*$number(%?)\\s+$number\\s+$number').firstMatch(input);
  if (oklch != null) {
    var l = double.parse(oklch.group(1)!);
    if (oklch.group(2) == '%' || l > 1) l /= 100;
    return Oklch(
      l.clamp(0.0, 1.0),
      double.parse(oklch.group(3)!).clamp(0.0, 0.37),
      double.parse(oklch.group(4)!) % 360,
    ).toColor();
  }
  return null;
}

/// A vivid, never-muddy seed for shuffling.
Color randomSeed(math.Random rng) {
  final hue = rng.nextDouble() * 360;
  // Yellows and greens need more tone to stay clean.
  final yellowish = hue > 60 && hue < 140;
  final tone = yellowish ? 62 + rng.nextDouble() * 14 : 42 + rng.nextDouble() * 20;
  final chroma = 40 + rng.nextDouble() * 50;
  return Color(Hct.from(hue, chroma, tone).toInt());
}
