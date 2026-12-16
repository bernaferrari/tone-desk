import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:material_color_utilities/material_color_utilities.dart';

import 'rgb.dart';

/// Material's six tonal palettes. [label] is what the studio calls them;
/// [spec] is Material's own name.
enum Channel(final String label, final String spec, final double maxChroma) {
  primary('Primary', 'primary', 120),
  secondary('Secondary', 'secondary', 120),
  tertiary('Tertiary', 'tertiary', 120),
  neutral('Surfaces', 'neutral', 40),
  neutralVariant('Outlines', 'neutral variant', 40),
  error('Error', 'error', 120);

  String get key => name;
}

/// How a channel departs from what the style would generate.
///
/// Null [hue] or [chroma] means "unity": the style's own value. [chroma] is
/// stored as it would be at a scale of 1, so Vivid and Surface tint keep
/// scaling a mixed palette just like the style's own.
class const ChannelMix({final double? hue, final double? chroma, final bool muted = false}) extends Equatable {
  static const unity = ChannelMix();

  bool get isUnity => hue == null && chroma == null && !muted;

  ChannelMix withHue(double? value) => ChannelMix(hue: value, chroma: chroma, muted: muted);

  ChannelMix withChroma(double? value) => ChannelMix(hue: hue, chroma: value, muted: muted);

  ChannelMix withMuted(bool value) => ChannelMix(hue: hue, chroma: chroma, muted: value);

  Map<String, Object?> toJson() => {
    if (hue != null) 'hue': hue,
    if (chroma != null) 'chroma': chroma,
    if (muted) 'muted': true,
  };

  factory fromJson(Map<String, Object?> json) => ChannelMix(
    hue: (json['hue'] as num?)?.toDouble(),
    chroma: (json['chroma'] as num?)?.toDouble(),
    muted: json['muted'] == true,
  );

  @override
  List<Object?> get props => [hue, chroma, muted];
}

/// Everything needed to rebuild a theme, in both brightnesses.
class const ThemeRecipe({
  required final int seedArgb,
  final Variant variant = Variant.tonalSpot,
  final double contrast = 0,

  /// Scales the chroma of primary, secondary, and tertiary. 1 is the style's own.
  final double vivid = 1,

  /// Scales the chroma of the two neutral palettes. 1 is the style's own.
  final double tint = 1,
  final Map<Channel, ChannelMix> mix = const {},
  final String? name,
}) extends Equatable {
  static const vividRange = (0.0, 2.0);
  static const tintRange = (0.0, 4.0);

  ChannelMix mixOf(Channel channel) => mix[channel] ?? ChannelMix.unity;

  /// How much a channel's chroma is scaled, whether the style's or the mix's.
  double scaleOf(Channel channel) => switch (channel) {
    Channel.neutral || Channel.neutralVariant => tint,
    Channel.error => 1,
    _ => vivid,
  };

  /// True when Flutter's `ColorScheme.fromSeed` reproduces this theme.
  bool get isUnmixed => vivid == 1 && tint == 1 && mix.values.every((m) => m.isUnity);

  ThemeRecipe copyWith({
    int? seedArgb,
    Variant? variant,
    double? contrast,
    double? vivid,
    double? tint,
    Map<Channel, ChannelMix>? mix,
    String? Function()? name,
  }) => ThemeRecipe(
    seedArgb: seedArgb ?? this.seedArgb,
    variant: variant ?? this.variant,
    contrast: contrast ?? this.contrast,
    vivid: vivid ?? this.vivid,
    tint: tint ?? this.tint,
    mix: mix ?? this.mix,
    name: name != null ? name() : this.name,
  );

  ThemeRecipe withMix(Channel channel, ChannelMix value) {
    final next = Map.of(mix);
    if (value.isUnity) {
      next.remove(channel);
    } else {
      next[channel] = value;
    }
    return copyWith(mix: next);
  }

  Map<String, Object?> toJson() => {
    'seed': seedArgb.hex,
    'variant': variant.name,
    'contrast': contrast,
    if (vivid != 1) 'vivid': vivid,
    if (tint != 1) 'tint': tint,
    if (name != null) 'name': name,
    'mix': {for (final e in mix.entries) e.key.key: e.value.toJson()},
  };

  static ThemeRecipe? fromJson(Map<String, Object?> json) {
    try {
      return parseRecipe(json);
    } on FormatException {
      return null;
    }
  }

  @override
  List<Object?> get props => [seedArgb, variant, contrast, vivid, tint, mix, name];
}

/// Material's styles from the calmest to the most colorful.
const styles = [
  Variant.monochrome,
  Variant.neutral,
  Variant.tonalSpot,
  Variant.content,
  Variant.fidelity,
  Variant.vibrant,
  Variant.expressive,
  Variant.rainbow,
  Variant.fruitSalad,
];

extension StyleText on Variant {
  /// What the style feels like, in plain words.
  String get mood => switch (this) {
    Variant.monochrome => 'Gray',
    Variant.neutral => 'Quiet',
    Variant.tonalSpot => 'Balanced',
    Variant.content => 'Natural',
    Variant.fidelity => 'Faithful',
    Variant.vibrant => 'Bold',
    Variant.expressive => 'Expressive',
    Variant.rainbow => 'Playful',
    Variant.fruitSalad => 'Wild',
  };

  /// Material's name for the style.
  String get title => switch (this) {
    Variant.tonalSpot => 'Tonal spot',
    Variant.vibrant => 'Vibrant',
    Variant.expressive => 'Expressive',
    Variant.fidelity => 'Fidelity',
    Variant.content => 'Content',
    Variant.neutral => 'Neutral',
    Variant.monochrome => 'Monochrome',
    Variant.rainbow => 'Rainbow',
    Variant.fruitSalad => 'Fruit salad',
  };

  String get blurb => switch (this) {
    Variant.tonalSpot => 'Soft buttons and a gentle accent. Android’s default.',
    Variant.vibrant => 'Turns up the saturation on buttons in your chosen hue.',
    Variant.expressive => 'Changes the button hue and adds contrasting accents.',
    Variant.fidelity => 'Builds around your color and adds a complementary accent.',
    Variant.content => 'Builds around your color and adds a nearby accent.',
    Variant.neutral => 'Almost gray, with a hint of your color.',
    Variant.monochrome => 'Gray buttons, accents, and backgrounds.',
    Variant.rainbow => 'Colorful buttons and accents on gray backgrounds.',
    Variant.fruitSalad => 'Shifts the button hue and keeps your hue in the accent.',
  };

  String get dartName => 'DynamicSchemeVariant.$name';
}

/// Hand-picked starting points.
const starters = [
  ThemeRecipe(
    name: 'Classic',
    seedArgb: 0xFFF4A78B,
    variant: Variant.tonalSpot,
    mix: {
      Channel.neutral: ChannelMix(hue: 345, chroma: 18),
      Channel.neutralVariant: ChannelMix(hue: 345, chroma: 22),
      Channel.secondary: ChannelMix(hue: 190, chroma: 40),
    },
  ),
  ThemeRecipe(name: 'Ultraviolet', seedArgb: 0xFF7048FD, variant: Variant.vibrant),
  ThemeRecipe(name: 'Matcha', seedArgb: 0xFF6E8B3D, variant: Variant.content),
  ThemeRecipe(name: 'Tangerine', seedArgb: 0xFFFF6A13, variant: Variant.fidelity),
  ThemeRecipe(
    name: 'Fjord',
    seedArgb: 0xFF2B7A8C,
    variant: Variant.tonalSpot,
    mix: {Channel.tertiary: ChannelMix(hue: 40, chroma: 34)},
  ),
  ThemeRecipe(name: 'Bubblegum', seedArgb: 0xFFFF5FA2, variant: Variant.fruitSalad),
  ThemeRecipe(name: 'Terminal', seedArgb: 0xFF19C37D, variant: Variant.vibrant, tint: 0),
  ThemeRecipe(
    name: 'Graphite',
    seedArgb: 0xFF4F5B66,
    variant: Variant.monochrome,
    mix: {Channel.tertiary: ChannelMix(hue: 250, chroma: 14)},
  ),
];

typedef Json = Map<String, Object?>;

Json object(Object? value, String label) {
  if (value is! Json) throw FormatException('$label must be an object');
  return value;
}

void checkKeys(Json data, Iterable<String> allowed) {
  for (final key in data.keys) {
    if (!allowed.contains(key)) throw FormatException('Unknown field "$key". Expected ${allowed.join(', ')}');
  }
}

const ranges = {'contrast': (-1.0, 1.0), 'vivid': ThemeRecipe.vividRange, 'tint': ThemeRecipe.tintRange};
const seedPattern = r'^#?[0-9a-fA-F]{6}$';

double _number(Object? value, String key, (double, double) range) {
  final (low, high) = range;
  if (value is! num || !value.isFinite || value < low || value > high) {
    throw FormatException('$key must be between $low and $high');
  }
  return value.toDouble();
}

ThemeRecipe parseRecipe(Json json) {
  checkKeys(json, ['seed', 'variant', 'name', 'mix', ...ranges.keys]);
  final seed = json['seed'];
  if (seed is! String || !RegExp(seedPattern).hasMatch(seed)) {
    throw const FormatException('Expected a six-digit hex seed, e.g. E8A317');
  }
  final variant = json.containsKey('variant') ? json['variant'] : 'tonalSpot';
  final style = styles.firstWhere(
    (v) => v.name == variant,
    orElse: () => throw FormatException('Unknown variant "$variant". Choose ${styles.map((v) => v.name).join(', ')}'),
  );
  final name = json['name'];
  if (json.containsKey('name') &&
      (name is! String || name.length > 100 || RegExp(r'[\x00-\x1f\u2028\u2029<>]|\*/').hasMatch(name))) {
    throw const FormatException('Use a short, single-line theme name without markup');
  }
  final mix = <Channel, ChannelMix>{};
  if (json.containsKey('mix')) {
    final channels = object(json['mix'], 'mix');
    checkKeys(channels, Channel.values.map((c) => c.name));
    for (final entry in channels.entries) {
      final values = object(entry.value, entry.key);
      checkKeys(values, ['hue', 'chroma', 'muted']);
      if (values.containsKey('hue')) _number(values['hue'], 'hue', (0, 360));
      if (values.containsKey('chroma')) _number(values['chroma'], 'chroma', (0, 1000000));
      if (values.containsKey('muted') && values['muted'] is! bool) throw const FormatException('muted must be boolean');
      mix[Channel.values.byName(entry.key)] = ChannelMix.fromJson(values);
    }
  }
  double value(String key, double fallback) => json.containsKey(key) ? _number(json[key], key, ranges[key]!) : fallback;
  return ThemeRecipe(
    seedArgb: 0xff000000 | int.parse(seed.replaceFirst('#', ''), radix: 16),
    variant: style,
    name: name as String?,
    mix: mix,
    contrast: value('contrast', 0),
    vivid: value('vivid', 1),
    tint: value('tint', 1),
  );
}

Uri previewUrl(ThemeRecipe recipe) => Uri.https('bernaferrari.github.io', '/tone-desk/', {
  'seed': recipe.seedArgb.hex.substring(1),
  if (recipe.variant != Variant.tonalSpot) 'variant': recipe.variant.name,
  if (recipe.contrast != 0) 'contrast': recipe.contrast.toString(),
  if (recipe.vivid != 1) 'vivid': recipe.vivid.toString(),
  if (recipe.tint != 1) 'tint': recipe.tint.toString(),
  if (recipe.name != null) 'name': recipe.name!,
  if (recipe.mix.isNotEmpty) 'mix': jsonEncode(recipe.toJson()['mix']),
});

ThemeRecipe recipeFromUrl(Uri uri) {
  final json = <String, Object?>{};
  for (final entry in uri.queryParametersAll.entries) {
    if (entry.value.length != 1) throw FormatException('Duplicate parameter ${entry.key}');
    final value = entry.value.single;
    json[entry.key] = ranges.containsKey(entry.key)
        ? double.tryParse(value)
        : entry.key == 'mix'
        ? jsonDecode(value)
        : value;
  }
  return parseRecipe(json);
}

ThemeRecipe importRecipe(String text) {
  final input = text.trim();
  if (input.startsWith('https://') || input.startsWith('http://')) return recipeFromUrl(Uri.parse(input));
  final data = object(jsonDecode(input), 'Recipe');
  if (data.containsKey(r'$extensions')) {
    return parseRecipe(object(object(data[r'$extensions'], 'Extensions')['studio.color.recipe'], 'Tone Desk recipe'));
  }
  return parseRecipe(data.containsKey('recipe') ? object(data['recipe'], 'recipe') : data);
}
