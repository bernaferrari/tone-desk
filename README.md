<p align="center">
  <img src="docs/brand/app-icon.svg" width="80" height="80" alt="Tone Desk app icon">
</p>

<h1 align="center">Tone Desk</h1>

<p align="center"><strong>Make a Material 3 theme in three steps.</strong></p>

<p align="center">Pick a color, choose how colorful it gets, and turn three knobs. Every screen in the preview wears your theme while you do it.</p>

<p align="center"><a href="https://bernaferrari.github.io/tone-desk/"><strong>Open Tone Desk ↗</strong></a></p>

<p align="center">
  <img src="docs/screenshots/how-colorful.webp" width="100%" alt="A left-to-right drag across the How colorful? strip changes the light and dark phone previews from Gray to Wild using the same gold seed">
</p>

## Three steps, no manual

1. **Pick a color.** Tap one of twelve presets, type a hex, or pull a color from a photo.
2. **How colorful?** Drag across nine Material color styles, from *Gray* to *Wild*. The light and dark previews update as you drag.
3. **Adjust.** Turn **Vivid** for more or less color, **Surface tint** for how much of it reaches the backgrounds, and **Contrast** from soft to high.

The preview is real Material 3 widgets on five screens: a music recap, a profile, a trip planner, a chat and a sheet of components. Turn on the inspector (**I**) and hover anything to see which color role paints it.

## The mixer, for brand colors

<p align="center">
  <img src="docs/screenshots/mixer.webp" width="100%" alt="Tone Desk in light mode with a yellow seed and the Expressive style. Each of the six mixer channels shows hue below the knob and chroma below the fader.">
</p>

Open **More options** when a brand needs its own colors. Each of the six tonal palettes (primary, secondary, tertiary, surfaces, outlines and error) gets its own channel strip, like a mixing desk:

- **Turn the knob** to shift its hue, and **slide the fader** for more or less color.
- **Tap the knob** to type a brand color or dial one in. Its hue and colorfulness set the palette, and each role keeps Material's lightness, so text on it stays readable.
- **Tap the eye** to turn a palette gray and see what it paints.
- **Lay the strips down** as rows, from the button beside Done, for longer faders.

A palette drives a family of roles: primary also sets `onPrimary`, `primaryContainer`, `inversePrimary` and the fixed colors. Hover a strip's name to see them all.

## Take it with you

**Export** (**E**) writes the theme for Flutter (`ThemeData` for light and dark), CSS custom properties with `light-dark()` in OKLCH, Tailwind v4, or W3C design tokens. When nothing is mixed, the Flutter export is the one-line `ColorScheme.fromSeed` call that rebuilds it.

Press **Space** to roll a new seed (your style and knobs stay), **D** to flip the studio between light and dark, **C** to see every color role, and **⌘Z** to undo.

## Use with an agent

[Open a gold theme](https://bernaferrari.github.io/tone-desk/?seed=E8A317&variant=content&tint=0.6), adjust it and choose **Export → Copy link**. **Export → Import** opens a link, a JSON recipe or a Tone Desk design-token export.

Compare themes from the terminal with Node and npm. The CLI runs locally and uses the same Dart color engine as the app.

```sh
npx --yes https://bernaferrari.github.io/tone-desk/tone-desk.tgz compare --seed E8A317 --variants content,tonalSpot,expressive --json
```

For Codex, copy [skills/tone-desk](skills/tone-desk) to `~/.codex/skills/tone-desk`. The [agent guide](web/agents.md) covers the native Dart CLI, contrast checks, export formats and MCP setup. Tools can discover the [JSON schemas](https://bernaferrari.github.io/tone-desk/agent-manifest.json) and [llms.txt](https://bernaferrari.github.io/tone-desk/llms.txt) directly.

## Run from source

Tone Desk uses Dart's primary constructors, so it needs Flutter's `main` channel (the CI pins the exact revision in [`.github/workflows/pages.yml`](.github/workflows/pages.yml)).

```sh
git clone https://github.com/bernaferrari/tone-desk.git
cd tone-desk
flutter channel main && flutter upgrade
flutter pub get
flutter run -d chrome
```

It also runs on macOS, Android and iOS. Check changes with `flutter analyze` and `flutter test`; every push to `main` deploys the web app to GitHub Pages. The icons are drawn once in [`docs/brand`](docs/brand) and generated for every platform with `npx screenshot-studio icons docs/brand/icon.json`.

## History

<p align="center">
  <img src="docs/screenshots/color-studio-2020.webp" width="80%" alt="Color Studio in 2020: color scheme rows, contrast ratio rings, color blindness swatches and a preview with “Here's your 2020, wrapped.”">
  <br><sub>Color Studio in 2020. The wrapped card is still there.</sub>
</p>

Tone Desk started in 2019 as Color Studio. Material Design Components for Android had just shipped [dark theme support](https://github.com/material-components/material-components-android/releases/tag/1.1.0-alpha06), with a twist: surfaces got a white overlay as they rose, which broke half of [ChangeDetection](https://github.com/bernaferrari/ChangeDetection) overnight. Picking colors that worked in light and dark became trial and error, so I built a tool that wore the theme while you made it.

Material has since moved to dynamic color, where one seed grows a whole scheme. Tone Desk is the rewrite for that world: fewer panels, plainer words, and the same idea of seeing your colors on real screens. The faders in its icon are Color Studio's, now in color.

## Feedback

Design suggestions, bug reports and pull requests are welcome in [issues](https://github.com/bernaferrari/tone-desk/issues). Tone Desk keeps everything on your device; see the [privacy policy](privacy_policy.md).

[Apache License 2.0](LICENSE)
