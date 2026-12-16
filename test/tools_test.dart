import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tone_desk/model/recipe.dart';
import 'package:tone_desk/model/roles.dart';
import 'package:tone_desk/model/scheme_engine.dart';
import 'package:tone_desk_core/exporters.dart';
import 'package:tone_desk_core/tools.dart';

void main() {
  test('links, generated themes and design tokens preserve every recipe field', () {
    for (final recipe in [
      ...starters,
      starters.first
          .copyWith(name: () => 'Mélange & gold + 1', contrast: .321, vivid: .55, tint: 2.7)
          .withMix(Channel.error, const ChannelMix(muted: true)),
    ]) {
      expect(importRecipe(previewUrl(recipe).toString()), recipe);
      expect(importRecipe(exportTheme(recipe, ExportFormat.tokens)), recipe);
      expect(importRecipe(jsonEncode(Operation.generate.run(recipe.toJson()))), recipe);
    }
  });
  test('all styles resolve exactly the Flutter roles for mixed and plain seeds', () {
    for (final style in styles) {
      for (final source in starters.take(2)) {
        final recipe = source.copyWith(variant: style, contrast: .12345);
        final generated = Operation.generate.run(recipe.toJson());
        for (final mode in Brightness.values) {
          final colors = resolveScheme(recipe, mode).colors;
          final values = generated[mode.name] as Map;
          expect(values.keys, unorderedEquals(Role.values.map((r) => r.label)));
          for (final role in Role.values) {
            expect(
              int.parse((values[role.label] as String).substring(1), radix: 16),
              role.of(colors).toARGB32() & 0xffffff,
              reason: '$style $mode $role',
            );
          }
        }
      }
    }
  });
  test('invalid inputs never silently switch style or clamp knobs', () {
    for (final patch in <Json>[
      {'seed': 'red'},
      {'variant': 'unknown'},
      {'tint': -1},
      {'vivid': double.nan},
      {
        'mix': {
          'primary': {'muted': 1},
        },
      },
      {
        'mix': {'typo': {}},
      },
      {'name': '*/'},
      {'unrecognized': true},
    ]) {
      expect(() => Operation.generate.run({'seed': '123456', ...patch}), throwsFormatException);
    }
    expect(() => importRecipe('https://example.org/?seed=123456&seed=654321'), throwsFormatException);
  });
  test('audit flags low contrast and checks fixed and surface pairs in both modes', () {
    final report = Operation.audit.run({'seed': 'E8A317', 'contrast': -1});
    expect(report['passed'], false);
    final checks = report['checks'] as List<Json>;
    for (final mode in ['light', 'dark']) {
      final rows = checks.where((r) => r['mode'] == mode);
      expect(rows.any((r) => r['foreground'] == 'onPrimaryFixedVariant' && r['background'] == 'primaryFixedDim'), true);
      expect(rows.any((r) => r['foreground'] == 'onSurface' && r['background'] == 'surfaceContainerHighest'), true);
      expect(rows.any((r) => r['pass'] == false), true);
    }
    for (final row in checks) {
      expect(row['pass'], (row['ratio'] as double) >= 4.5);
    }
  });
}
