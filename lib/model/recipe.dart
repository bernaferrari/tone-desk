import 'package:material_ui/material_ui.dart';
import 'package:tone_desk_core/recipe.dart';
export 'package:tone_desk_core/recipe.dart';

extension FlutterSeed on ThemeRecipe {
  Color get seed => Color(seedArgb);
}

/// One-tap seeds, 30° apart on the OKLCH wheel at matched lightness and chroma.
const swatches = [
  Color(0xFFF14445),
  Color(0xFFF57404),
  Color(0xFFF4B00C),
  Color(0xFFAFCE0C),
  Color(0xFF28BC5E),
  Color(0xFF08B7A1),
  Color(0xFF05AEDC),
  Color(0xFF2778FA),
  Color(0xFF7048FD),
  Color(0xFFBC40EA),
  Color(0xFFEB37B0),
  Color(0xFFEB3067),
];
