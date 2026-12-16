---
name: tone-desk
description: Generate, compare, preview, audit and integrate Material 3 color themes with Tone Desk. Use for Tone Desk links or recipes and brand palettes targeting Flutter, CSS, Tailwind v4 or design tokens.
---

# Tone Desk

Use the connected Tone Desk MCP tools if present. Otherwise run the CLI with Node and npm, or use an installed `tone-desk`. The hosted package runs locally.

```sh
npx --yes https://bernaferrari.github.io/tone-desk/tone-desk.tgz compare --seed E8A317 --variants content,tonalSpot,expressive --json
```

For a preview alone, build a link directly. The seed is six hex digits without a hash.

https://bernaferrari.github.io/tone-desk/?seed=E8A317&variant=content&vivid=0.85&tint=0.6

## Choose and review

- For an existing link or export, pass it as a quoted positional URL or local file to the CLI. Keep the full recipe, including mixer fields. Never infer it from the resolved primary color.
- Start with `content` for nearby accents, `fidelity` for complementary accents or `tonalSpot` for soft color. Try `neutral` or `monochrome` for quiet themes, `rainbow` for gray surfaces, and `vibrant` for strong accents. Both `expressive` and `fruitSalad` shift the button hue.
- Use `compare_themes` or `compare` for alternatives. Return the preview links with a short explanation of visible differences. Respect an existing choice.
- Adjust vivid (0–2) for accents and tint (0–4) for backgrounds independently. Both default to 1. Mixer hue and chroma use HCT. Material sets tone separately for each role, so verify exact brand colors with `generate_theme` or `generate`.
- Use `audit_contrast` or `audit` on the chosen recipe. Report failing role pairs and mode. Try increasing contrast from 0 toward 1 when needed. Check actual foregrounds, opacity and states in the target app separately.

## Integrate

Use `export_theme` or `export --format` with the chosen recipe. Flutter exports need the Material import and supply lightTheme and darkTheme for MaterialApp. Preserve unrelated typography and component overrides. CSS uses light-dark() with color-scheme. Tailwind v4 uses a .dark ancestor. For editable design tokens keep the studio.color.recipe extension. Apply semantic role pairs together and test both modes.

Use `manifest --json` for schemas or read https://bernaferrari.github.io/tone-desk/agents.md for setup and examples.
