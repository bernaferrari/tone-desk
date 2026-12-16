import 'package:material_color_utilities/material_color_utilities.dart';

import 'recipe.dart';

DynamicScheme styleScheme(Variant variant, Hct source, bool isDark, double contrast) => switch (variant) {
  Variant.monochrome => SchemeMonochrome(sourceColorHct: source, isDark: isDark, contrastLevel: contrast),
  Variant.neutral => SchemeNeutral(sourceColorHct: source, isDark: isDark, contrastLevel: contrast),
  Variant.tonalSpot => SchemeTonalSpot(sourceColorHct: source, isDark: isDark, contrastLevel: contrast),
  Variant.vibrant => SchemeVibrant(sourceColorHct: source, isDark: isDark, contrastLevel: contrast),
  Variant.expressive => SchemeExpressive(sourceColorHct: source, isDark: isDark, contrastLevel: contrast),
  Variant.content => SchemeContent(sourceColorHct: source, isDark: isDark, contrastLevel: contrast),
  Variant.fidelity => SchemeFidelity(sourceColorHct: source, isDark: isDark, contrastLevel: contrast),
  Variant.rainbow => SchemeRainbow(sourceColorHct: source, isDark: isDark, contrastLevel: contrast),
  Variant.fruitSalad => SchemeFruitSalad(sourceColorHct: source, isDark: isDark, contrastLevel: contrast),
};

Map<Channel, TonalPalette> palettesOf(DynamicScheme s) => {
  Channel.primary: s.primaryPalette,
  Channel.secondary: s.secondaryPalette,
  Channel.tertiary: s.tertiaryPalette,
  Channel.neutral: s.neutralPalette,
  Channel.neutralVariant: s.neutralVariantPalette,
  Channel.error: s.errorPalette,
};

class ResolvedTheme(final ThemeRecipe recipe, final bool isDark) {
  late final source = Hct.fromInt(recipe.seedArgb);
  late final base = styleScheme(recipe.variant, source, isDark, recipe.contrast);
  late final stylePalettes = {
    for (final MapEntry(key: channel, value: p) in palettesOf(base).entries)
      channel: _scaled(p, recipe.scaleOf(channel)),
  };
  late final palettes = {for (final channel in Channel.values) channel: _mix(channel)};
  TonalPalette _mix(Channel channel) {
    final style = stylePalettes[channel]!;
    final mix = recipe.mixOf(channel);
    final chroma = switch (mix) {
      ChannelMix(muted: true) => 0.0,
      ChannelMix(chroma: final c?) => c * recipe.scaleOf(channel),
      _ => style.chroma,
    };
    return mix.isUnity ? style : TonalPalette.of(mix.hue ?? style.hue, chroma);
  }

  late final scheme = DynamicScheme(
    sourceColorHct: source,
    variant: recipe.variant,
    contrastLevel: recipe.contrast,
    isDark: isDark,
    primaryPalette: palettes[Channel.primary]!,
    secondaryPalette: palettes[Channel.secondary]!,
    tertiaryPalette: palettes[Channel.tertiary]!,
    neutralPalette: palettes[Channel.neutral]!,
    neutralVariantPalette: palettes[Channel.neutralVariant]!,
    errorPalette: palettes[Channel.error]!,
  );

  late final colors = <String, int>{
    'primary': scheme.primary,
    'onPrimary': scheme.onPrimary,
    'primaryContainer': scheme.primaryContainer,
    'onPrimaryContainer': scheme.onPrimaryContainer,
    'secondary': scheme.secondary,
    'onSecondary': scheme.onSecondary,
    'secondaryContainer': scheme.secondaryContainer,
    'onSecondaryContainer': scheme.onSecondaryContainer,
    'tertiary': scheme.tertiary,
    'onTertiary': scheme.onTertiary,
    'tertiaryContainer': scheme.tertiaryContainer,
    'onTertiaryContainer': scheme.onTertiaryContainer,
    'error': scheme.error,
    'onError': scheme.onError,
    'errorContainer': scheme.errorContainer,
    'onErrorContainer': scheme.onErrorContainer,
    'primaryFixed': scheme.primaryFixed,
    'primaryFixedDim': scheme.primaryFixedDim,
    'onPrimaryFixed': scheme.onPrimaryFixed,
    'onPrimaryFixedVariant': scheme.onPrimaryFixedVariant,
    'secondaryFixed': scheme.secondaryFixed,
    'secondaryFixedDim': scheme.secondaryFixedDim,
    'onSecondaryFixed': scheme.onSecondaryFixed,
    'onSecondaryFixedVariant': scheme.onSecondaryFixedVariant,
    'tertiaryFixed': scheme.tertiaryFixed,
    'tertiaryFixedDim': scheme.tertiaryFixedDim,
    'onTertiaryFixed': scheme.onTertiaryFixed,
    'onTertiaryFixedVariant': scheme.onTertiaryFixedVariant,
    'surfaceTint': scheme.surfaceTint,
    'surfaceDim': scheme.surfaceDim,
    'surface': scheme.surface,
    'surfaceBright': scheme.surfaceBright,
    'surfaceContainerLowest': scheme.surfaceContainerLowest,
    'surfaceContainerLow': scheme.surfaceContainerLow,
    'surfaceContainer': scheme.surfaceContainer,
    'surfaceContainerHigh': scheme.surfaceContainerHigh,
    'surfaceContainerHighest': scheme.surfaceContainerHighest,
    'onSurface': scheme.onSurface,
    'onSurfaceVariant': scheme.onSurfaceVariant,
    'outline': scheme.outline,
    'outlineVariant': scheme.outlineVariant,
    'inverseSurface': scheme.inverseSurface,
    'onInverseSurface': scheme.inverseOnSurface,
    'inversePrimary': scheme.inversePrimary,
    'scrim': scheme.scrim,
    'shadow': scheme.shadow,
  };
}

/// Scales a palette's chroma from what it actually reaches, since styles
/// like vibrant ask for far more chroma than any screen can show.
TonalPalette _scaled(TonalPalette p, double scale) {
  if (scale == 1) return p;
  final reached = p.chroma < p.keyColor.chroma ? p.chroma : p.keyColor.chroma;
  // Even a gray palette can be tinted, so give it something to scale.
  return TonalPalette.of(p.hue, (reached < 2 ? 8.0 * (scale - 1).clamp(0, 4) : reached * scale));
}
