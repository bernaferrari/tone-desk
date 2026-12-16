import 'dart:convert';

import 'package:args/args.dart';

import 'recipe.dart';
import 'tools.dart';

String runCli(List<String> args, String Function(String path) read, {bool mcp = false}) {
  final parser = ArgParser()
    ..addFlag('help', abbr: 'h', negatable: false)
    ..addFlag('json', negatable: false, help: 'Return structured JSON, including for preview and export.')
    ..addOption('input', help: 'Recipe, generated JSON, token file or preview URL. Use - for stdin.')
    ..addOption('seed', help: 'Six hex digits')
    ..addOption('variant', help: 'Material style, default tonalSpot')
    ..addOption('name')
    ..addOption('mix', help: 'JSON object keyed by channel')
    ..addOption('variants', help: 'Comma-separated styles or all for compare')
    ..addOption('format', help: 'flutter, css, tailwind or tokens')
    ..addFlag('full', negatable: false, help: 'Expand every Flutter role');
  for (final entry in ranges.entries) {
    parser.addOption(entry.key, help: 'Range ${entry.value}');
  }
  final options = parser.parse(args);
  if (options.flag('help') || args.isEmpty) {
    final help = StringBuffer('tone-desk <command> [options]\n');
    for (final op in Operation.values) {
      help.writeln(op.name.padRight(12) + op.description);
    }
    help.writeln('manifest    List commands and schemas');
    if (mcp) help.writeln('mcp         Serve tools over standard I/O');
    help.writeln();
    help.write(parser.usage);
    return help.toString();
  }
  if (options.rest.isEmpty || options.rest.length > 2) {
    throw const FormatException('Expected a command and optional input file');
  }
  final command = options.rest.first;
  if (command == 'manifest' && args.every((a) => a == 'manifest' || a == '--json')) {
    return jsonEncode(manifest());
  }
  final op = Operation.values.firstWhere(
    (o) => o.name == command,
    orElse: () => throw FormatException('Unknown command "$command". See --help'),
  );
  if (options.rest.length == 2 && options.wasParsed('input')) throw const FormatException('Supply only one input');
  final input = options.option('input') ?? options.rest.elementAtOrNull(1);
  final data = <String, Object?>{};
  if (input != null) {
    final source = input.startsWith('https://') || input.startsWith('http://') ? input : read(input);
    data.addAll(importRecipe(source).toJson());
  }
  for (final key in options.options.where(options.wasParsed)) {
    final value = options[key];
    switch (key) {
      case 'json' || 'input' || 'help':
        continue;
      case 'mix':
        data[key] = jsonDecode(value as String);
      case 'variants':
        if (value != 'all') {
          data[key] = (value as String).split(',');
        } else if (op != Operation.compare) {
          throw const FormatException('Use --variants with compare');
        }
      default:
        data[key] = ranges.containsKey(key) ? double.parse(value as String) : value;
    }
  }
  final result = op.run(data);
  if (options.flag('json')) return jsonEncode(result);
  return switch (op) {
    Operation.export => result['content'] as String,
    Operation.preview => result['url'] as String,
    _ => const JsonEncoder.withIndent('  ').convert(result),
  };
}
