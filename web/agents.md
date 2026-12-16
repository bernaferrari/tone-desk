# Tone Desk for agents

[Open an editable example](https://bernaferrari.github.io/tone-desk/?seed=E8A317&variant=content&vivid=0.85&tint=0.6) or change the six hex digits after `seed=`. Use **Export → Copy link** to send an edited theme back. **Export → Import** accepts a link, recipe JSON, generated theme or Tone Desk token export. Undo restores the previous theme.

## Run without Flutter

With Node and npm, use the package built by this repository's GitHub Pages workflow.

```sh
npx --yes https://bernaferrari.github.io/tone-desk/tone-desk.tgz compare --seed E8A317 --variants content,tonalSpot,expressive --json
```

To install the CLI locally in a Node project, run `npm install --save-dev https://bernaferrari.github.io/tone-desk/tone-desk.tgz` and use `npx tone-desk` in that project. For the native CLI and MCP server, use the Dart SDK with primary constructor support (tested with Dart 3.15 dev).

```sh
git clone https://github.com/bernaferrari/tone-desk.git
cd tone-desk/core
dart pub get
dart compile exe bin/tone_desk.dart -o tone-desk
./tone-desk --help
```

## Commands

Use the executable path in place of `tone-desk` if it isn't on PATH.

```sh
tone-desk manifest --json
tone-desk generate --seed E8A317 --variant content --vivid 0.85 --tint 0.6 --json > theme.json
tone-desk preview theme.json
tone-desk compare theme.json --variants all --json
tone-desk audit theme.json --json
tone-desk export theme.json --format flutter --full
tone-desk export theme.json --format css
tone-desk export theme.json --format tailwind
tone-desk export theme.json --format tokens > tokens.json
tone-desk preview tokens.json --contrast 0.25
tone-desk generate 'https://bernaferrari.github.io/tone-desk/?seed=E8A317&variant=content'
```

Input can also come from stdin with `--input -`. Flags override the corresponding recipe fields. Use `--json` for compact JSON on stdout and structured input errors on stderr with exit code 64. Preview returns a URL and export returns source text by default. With JSON, use the url and content fields respectively. Audit reports 74 normal-text checks across both modes using the 4.5 to 1 threshold. Inspect `passed` and each check's `pass` field. A failed contrast check still produces a successful command. The audit covers role colors before compositing or CSS rounding.

## Recipes

```json
{"seed":"#E8A317","variant":"content","contrast":0,"vivid":0.85,"tint":0.6,"mix":{"tertiary":{"hue":190,"chroma":36},"secondary":{"muted":true}}}
```

The seed is required. Variant defaults to tonalSpot. Contrast ranges from −1 to 1, vivid from 0 to 2 and tint from 0 to 4. Both multipliers default to 1. Mixer chroma is stored before scaling. Hue is in degrees. URLs use the same keys, with mix encoded as URL-escaped JSON. Links include any theme name. The tokens format stores the recipe under `$extensions` → `studio.color.recipe`. Import rebuilds colors from that recipe and ignores manual edits to resolved roles.

## MCP over standard I/O

Use the native executable built above. The server runs locally and accepts inline recipe fields, without reading files or connecting to a website.

```json
{"mcpServers":{"tone-desk":{"command":"/absolute/path/to/tone-desk/core/tone-desk","args":["mcp"]}}}
```

| Tool | Result |
| --- | --- |
| generate_theme | Light and dark role maps, recipe and URL |
| compare_themes | Selected styles with key colors, failure counts and links. Pass variants as a string array |
| audit_contrast | Ratios and pass flags by foreground, background and mode |
| export_theme | Code in content. Set format to flutter, css, tailwind or tokens |
| create_preview_url | Canonical recipe and editable URL |

[Input schemas](https://bernaferrari.github.io/tone-desk/agent-manifest.json) · [Installable skill](https://github.com/bernaferrari/tone-desk/tree/main/skills/tone-desk)
