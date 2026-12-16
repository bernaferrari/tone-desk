import 'dart:convert';

import 'package:material_color_utilities/material_color_utilities.dart';

import 'rgb.dart';
import 'recipe.dart';
import 'engine.dart';

enum ExportFormat(final String label, final String language) {
  flutter('Flutter', 'dart'),
  css('CSS', 'css'),
  tailwind('Tailwind v4', 'css'),
  tokens('Design tokens', 'json'),
}

/// Tailwind stop → Material tone.
const tailwindTones = {
  50: 95, 100: 90, 200: 80, 300: 70, 400: 60, 500: 50, //
  600: 40, 700: 30, 800: 20, 900: 10, 950: 5,
};

const paletteTones = [0, 5, 10, 20, 30, 40, 50, 60, 70, 80, 90, 95, 98, 99, 100];

String exportTheme(ThemeRecipe recipe, ExportFormat format, {bool full = false}) {
  final light = ResolvedTheme(recipe, false);
  final dark = ResolvedTheme(recipe, true);
  return switch (format) {
    ExportFormat.flutter => _flutter(recipe, light, dark, full: full),
    ExportFormat.css => _css(recipe, light, dark),
    ExportFormat.tailwind => _tailwind(recipe, light, dark),
    ExportFormat.tokens => _tokens(recipe, light, dark),
  };
}

String themeTitle(ThemeRecipe recipe) => recipe.name ?? recipe.seedArgb.hex;

String _flutter(ThemeRecipe recipe, ResolvedTheme light, ResolvedTheme dark, {required bool full}) {
  final b = StringBuffer('// ${themeTitle(recipe)} · made in Tone Desk\n');
  if (recipe.isUnmixed && !full) {
    b.writeln("// Nothing is mixed, so Flutter can rebuild the whole theme from the seed.");
    for (final (name, brightness) in [('lightTheme', null), ('darkTheme', 'Brightness.dark')]) {
      b
        ..writeln()
        ..writeln('final $name = ThemeData(')
        ..writeln('  colorScheme: ColorScheme.fromSeed(')
        ..writeln('    seedColor: const ${recipe.seedArgb.dartLiteral},');
      if (recipe.variant != Variant.tonalSpot) {
        b.writeln('    dynamicSchemeVariant: ${recipe.variant.dartName},');
      }
      if (recipe.contrast != 0) b.writeln('    contrastLevel: ${recipe.contrast},');
      final colors = brightness == null ? light.colors : dark.colors;
      if (colors['surfaceTint']! != colors['primary']!) {
        b.writeln('    surfaceTint: const ${colors['surfaceTint']!.dartLiteral},');
      }
      if (brightness != null) b.writeln('    brightness: $brightness,');
      b
        ..writeln('  ),')
        ..writeln(');');
    }
    return b.toString();
  }

  for (final scheme in [light, dark]) {
    final name = scheme.isDark ? 'darkColorScheme' : 'lightColorScheme';
    b
      ..writeln()
      ..writeln('const $name = ColorScheme(')
      ..writeln('  brightness: Brightness.${scheme.isDark ? 'dark' : 'light'},');
    for (final role in light.colors.keys) {
      b.writeln('  $role: ${scheme.colors[role]!.dartLiteral},');
    }
    b.writeln(');');
  }
  b
    ..writeln()
    ..writeln('final lightTheme = ThemeData(colorScheme: lightColorScheme);')
    ..writeln('final darkTheme = ThemeData(colorScheme: darkColorScheme);');
  return b.toString();
}

String _css(ThemeRecipe recipe, ResolvedTheme light, ResolvedTheme dark) {
  final b = StringBuffer()
    ..writeln('/* ${themeTitle(recipe)} · made in Tone Desk */')
    ..writeln('/* Follows `color-scheme`: set it to light or dark on <html> to force a mode. */')
    ..writeln(':root {')
    ..writeln('  color-scheme: light dark;');
  for (final role in light.colors.keys) {
    b.writeln('  --${_kebab(role)}: light-dark(${light.colors[role]!.oklchCss}, ${dark.colors[role]!.oklchCss});');
  }
  b.writeln('}');
  return b.toString();
}

String _tailwind(ThemeRecipe recipe, ResolvedTheme light, ResolvedTheme dark) {
  final b = StringBuffer()
    ..writeln('/* ${themeTitle(recipe)} · made in Tone Desk */')
    ..writeln('@import "tailwindcss";')
    ..writeln()
    ..writeln('@custom-variant dark (&:where(.dark, .dark *));')
    ..writeln();
  for (final (selector, scheme) in [(':root', light), ('.dark', dark)]) {
    b.writeln('$selector {');
    for (final role in light.colors.keys) {
      b.writeln('  --${_kebab(role)}: ${scheme.colors[role]!.oklchCss};');
    }
    b
      ..writeln('}')
      ..writeln();
  }
  b
    ..writeln('/* bg-primary, text-on-primary, border-outline-variant, … */')
    ..writeln('/* plus a scale per palette: bg-primary-600, bg-neutral-50, … */')
    ..writeln('@theme inline {');
  for (final role in light.colors.keys) {
    b.writeln('  --color-${_kebab(role)}: var(--${_kebab(role)});');
  }
  for (final channel in Channel.values) {
    final palette = light.palettes[channel]!;
    final name = _kebab(channel.key);
    b.writeln();
    for (final MapEntry(key: stop, value: tone) in tailwindTones.entries) {
      b.writeln('  --color-$name-$stop: ${palette.get(tone).oklchCss};');
    }
  }
  b.writeln('}');
  return b.toString();
}

String _tokens(ThemeRecipe recipe, ResolvedTheme light, ResolvedTheme dark) {
  Map<String, Object> token(int color) => {
    r'$type': 'color',
    r'$value': {
      'colorSpace': 'srgb',
      'components': [
        for (final v in [color.r, color.g, color.b]) double.parse(v.toStringAsFixed(4)),
      ],
      'hex': color.hex.toLowerCase(),
    },
  };

  Map<String, Object> palette(TonalPalette p) => {for (final tone in paletteTones) '$tone': token(p.get(tone))};

  final doc = {
    r'$description': '${themeTitle(recipe)} · made in Tone Desk (W3C design tokens format)',
    r'$extensions': {'studio.color.recipe': recipe.toJson()},
    'light': {for (final role in light.colors.keys) role: token(light.colors[role]!)},
    'dark': {for (final role in light.colors.keys) role: token(dark.colors[role]!)},
    'palette': {for (final c in Channel.values) c.key: palette(light.palettes[c]!)},
  };
  return const JsonEncoder.withIndent('  ').convert(doc);
}

String _kebab(String camel) => camel.replaceAllMapped(RegExp('[A-Z]'), (m) => '-${m[0]!.toLowerCase()}');
