import 'package:tone_desk_core/engine.dart';
import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:material_ui/material_ui.dart';

import 'recipe.dart';

/// A recipe resolved for one brightness.
class StudioScheme({
  required final ThemeRecipe recipe,
  required final Brightness brightness,
  required final DynamicScheme scheme,
  required final ColorScheme colors,

  /// The palettes after mixing.
  required final Map<Channel, TonalPalette> palettes,

  /// The palettes the style generates on its own: the desk's unity marks.
  required final Map<Channel, TonalPalette> stylePalettes,
}) {
  bool get isDark => brightness == Brightness.dark;

  /// The color that best represents a channel on this brightness.
  Color keyOf(Channel channel) => switch (channel) {
    Channel.primary => colors.primary,
    Channel.secondary => colors.secondary,
    Channel.tertiary => colors.tertiary,
    Channel.error => colors.error,
    Channel.neutral => Color(palettes[channel]!.get(isDark ? 70 : 40)),
    Channel.neutralVariant => Color(palettes[channel]!.get(isDark ? 70 : 40)),
  };
}

final _cache = <(ThemeRecipe, Brightness), StudioScheme>{};
final _paletteCache = <(ThemeRecipe, Brightness), Map<Channel, TonalPalette>>{};

/// Resolves only the tonal palettes for [recipe], skipping the 45-role
/// [ColorScheme] contrast lookups when a caller only needs palette swatches.
Map<Channel, TonalPalette> resolvePalettes(ThemeRecipe recipe, Brightness brightness) {
  final key = (recipe, brightness);
  if (_cache[key] case final hit?) return hit.palettes;
  if (_paletteCache.remove(key) case final hit?) return _paletteCache[key] = hit;

  final palettes = ResolvedTheme(recipe, brightness == Brightness.dark).palettes;
  _paletteCache[key] = palettes;
  if (_paletteCache.length > 128) _paletteCache.remove(_paletteCache.keys.first);
  return palettes;
}

/// Resolves [recipe] for [brightness].
StudioScheme resolveScheme(ThemeRecipe recipe, Brightness brightness) {
  final key = (recipe, brightness);
  if (_cache.remove(key) case final hit?) return _cache[key] = hit;

  final resolved = ResolvedTheme(recipe, brightness == Brightness.dark);
  final scheme = resolved.scheme;
  final result = StudioScheme(
    recipe: recipe,
    brightness: brightness,
    scheme: scheme,
    colors: colorSchemeOf(scheme, brightness),
    palettes: resolved.palettes,
    stylePalettes: resolved.stylePalettes,
  );
  _cache[key] = result;
  if (_cache.length > 96) _cache.remove(_cache.keys.first);
  return result;
}

ColorScheme colorSchemeOf(DynamicScheme s, Brightness brightness) {
  Color c(int argb) => Color(argb);
  return ColorScheme(
    brightness: brightness,
    primary: c(s.primary),
    onPrimary: c(s.onPrimary),
    primaryContainer: c(s.primaryContainer),
    onPrimaryContainer: c(s.onPrimaryContainer),
    primaryFixed: c(s.primaryFixed),
    primaryFixedDim: c(s.primaryFixedDim),
    onPrimaryFixed: c(s.onPrimaryFixed),
    onPrimaryFixedVariant: c(s.onPrimaryFixedVariant),
    secondary: c(s.secondary),
    onSecondary: c(s.onSecondary),
    secondaryContainer: c(s.secondaryContainer),
    onSecondaryContainer: c(s.onSecondaryContainer),
    secondaryFixed: c(s.secondaryFixed),
    secondaryFixedDim: c(s.secondaryFixedDim),
    onSecondaryFixed: c(s.onSecondaryFixed),
    onSecondaryFixedVariant: c(s.onSecondaryFixedVariant),
    tertiary: c(s.tertiary),
    onTertiary: c(s.onTertiary),
    tertiaryContainer: c(s.tertiaryContainer),
    onTertiaryContainer: c(s.onTertiaryContainer),
    tertiaryFixed: c(s.tertiaryFixed),
    tertiaryFixedDim: c(s.tertiaryFixedDim),
    onTertiaryFixed: c(s.onTertiaryFixed),
    onTertiaryFixedVariant: c(s.onTertiaryFixedVariant),
    error: c(s.error),
    onError: c(s.onError),
    errorContainer: c(s.errorContainer),
    onErrorContainer: c(s.onErrorContainer),
    surface: c(s.surface),
    onSurface: c(s.onSurface),
    surfaceDim: c(s.surfaceDim),
    surfaceBright: c(s.surfaceBright),
    surfaceContainerLowest: c(s.surfaceContainerLowest),
    surfaceContainerLow: c(s.surfaceContainerLow),
    surfaceContainer: c(s.surfaceContainer),
    surfaceContainerHigh: c(s.surfaceContainerHigh),
    surfaceContainerHighest: c(s.surfaceContainerHighest),
    onSurfaceVariant: c(s.onSurfaceVariant),
    outline: c(s.outline),
    outlineVariant: c(s.outlineVariant),
    shadow: c(s.shadow),
    scrim: c(s.scrim),
    inverseSurface: c(s.inverseSurface),
    onInverseSurface: c(s.inverseOnSurface),
    inversePrimary: c(s.inversePrimary),
    surfaceTint: c(s.surfaceTint),
  );
}
