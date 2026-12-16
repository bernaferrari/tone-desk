import 'dart:math' as math;

import 'engine.dart';
import 'exporters.dart';
import 'recipe.dart';
import 'rgb.dart';

enum Operation(final String tool, final String description) {
  generate('generate_theme', 'Resolve all Material color roles in light and dark modes.'),
  compare('compare_themes', 'Compare accent colors, surfaces and contrast failures across styles.'),
  audit('audit_contrast', 'Check normal text at 4.5:1 on common Material backgrounds in both modes.'),
  export('export_theme', 'Render Flutter, CSS, Tailwind v4 or design tokens.'),
  preview('create_preview_url', 'Create a shareable, editable Tone Desk link without uploading a theme.');

  Json get schema => _object(
    {
      'seed': {'type': 'string', 'pattern': seedPattern, 'description': 'Six hex digits with optional #'},
      'variant': {'type': 'string', 'enum': styles.map((v) => v.name).toList(), 'default': 'tonalSpot'},
      'name': {'type': 'string', 'maxLength': 100},
      for (final entry in ranges.entries) entry.key: _range(entry.value.$1, entry.value.$2),
      'mix': _object({
        for (final c in Channel.values)
          c.name: _object({
            'hue': _range(0, 360),
            'chroma': _range(0, 1000000),
            'muted': {'type': 'boolean'},
          }),
      }),
      if (this == export) ...{
        'format': {'type': 'string', 'enum': ExportFormat.values.map((f) => f.name).toList(), 'default': 'flutter'},
        'full': {'type': 'boolean', 'description': 'Spell out every Flutter role'},
      },
      if (this == compare)
        'variants': {
          'type': 'array',
          'minItems': 1,
          'uniqueItems': true,
          'items': {'type': 'string', 'enum': styles.map((v) => v.name).toList()},
        },
    },
    required: ['seed'],
  );

  Json run(Json input) {
    final data = Json.of(input);
    checkKeys(data, object(schema['properties'], 'properties').keys);
    for (final key in data.keys) {
      if (data[key] == null) throw FormatException('Expected a value for $key');
    }
    final format = data.remove('format') ?? 'flutter';
    final full = data.remove('full') ?? false;
    final variants = data.remove('variants') ?? styles.map((v) => v.name).toList();
    final recipe = parseRecipe(data);
    final result = <String, Object?>{'recipe': recipe.toJson(), 'url': previewUrl(recipe).toString()};
    switch (this) {
      case preview:
        return result;
      case generate:
        return {
          ...result,
          for (final dark in [false, true]) dark ? 'dark' : 'light': _colors(ResolvedTheme(recipe, dark)),
        };
      case audit:
        final checks = [
          for (final dark in [false, true]) ..._checks(ResolvedTheme(recipe, dark)),
        ];
        return {...result, 'passed': checks.every((c) => c['pass'] == true), 'checks': checks};
      case compare:
        if (variants is! List ||
            variants.isEmpty ||
            variants.toSet().length != variants.length ||
            !variants.every((name) => styles.any((v) => v.name == name))) {
          throw const FormatException('Expected unique, known style names in variants');
        }
        return {
          'themes': [for (final name in variants) _summary(recipe.copyWith(variant: styles.byName(name as String)))],
        };
      case export:
        final target = ExportFormat.values.firstWhere(
          (f) => f.name == format,
          orElse: () => throw FormatException('Unknown format "$format"'),
        );
        if (full is! bool || (full && target != ExportFormat.flutter)) {
          throw const FormatException('full is a boolean for Flutter exports');
        }
        return {...result, 'format': format, 'content': exportTheme(recipe, target, full: full)};
    }
  }
}

Json _object(Json properties, {List<String> required = const []}) => {
  'type': 'object',
  'properties': properties,
  'additionalProperties': false,
  if (required.isNotEmpty) 'required': required,
};
Json _range(num min, num max) => {'type': 'number', 'minimum': min, 'maximum': max};

Json _colors(ResolvedTheme theme) => theme.colors.map((key, value) => MapEntry(key, value.hex));

Json _summary(ThemeRecipe recipe) {
  final modes = [ResolvedTheme(recipe, false), ResolvedTheme(recipe, true)];
  return {
    'recipe': recipe.toJson(),
    'url': previewUrl(recipe).toString(),
    for (final mode in modes)
      mode.isDark ? 'dark' : 'light': {
        for (final key in ['primary', 'secondary', 'tertiary', 'surface']) key: mode.colors[key]!.hex,
        'failedChecks': _checks(mode).where((c) => c['pass'] == false).length,
      },
  };
}

Iterable<Json> _checks(ResolvedTheme mode) sync* {
  final colors = mode.colors;
  for (final fg in colors.keys.where((k) => k.startsWith('on'))) {
    final base = fg[2].toLowerCase() + fg.substring(3);
    final backgrounds = switch (base) {
      'surface' || 'surfaceVariant' => colors.keys.where((k) => k.startsWith('surface') && k != 'surfaceTint'),
      _ when base.contains('Fixed') => [base.replaceFirst('Variant', ''), '${base.replaceFirst('Variant', '')}Dim'],
      _ => [base],
    };
    for (final bg in backgrounds) {
      final a = colors[fg]!.luminance;
      final b = colors[bg]!.luminance;
      final ratio = (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
      yield {
        'mode': mode.isDark ? 'dark' : 'light',
        'foreground': fg,
        'background': bg,
        'ratio': ratio,
        'minimum': 4.5,
        'pass': ratio >= 4.5,
      };
    }
  }
}

Json manifest() => {
  'version': 1,
  'styles': {for (final style in styles) style.name: style.blurb},
  'commands': {
    for (final op in Operation.values)
      op.name: {'tool': op.tool, 'description': op.description, 'inputSchema': op.schema},
  },
};
