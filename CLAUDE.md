# Kino for Omarchy

An Omarchy shell bar widget that toggles a Hyprland screen shader imitating the Kino footage in Stargate Universe.

## Files

- `BarWidget.qml`: bar icon, pop-up, strength slider. Holds no truth of its own; it shows what the state file says.
- `kino-screen`: the only thing that talks to Hyprland. Also what a keyboard shortcut calls.
- `kino-screen.frag`: the shader. `STRENGTH = 1.0;` is a placeholder that `kino-screen` replaces with sed, so keep that text exact.
- `i18n/`: strings, one flat JSON file per language. `en.json` is the fallback.
- `preview.png`: required by the marketplace. Must contain no Stargate footage or other people's images.

## How state works

`~/.local/state/kino-screen/state` holds one line, `on|off strength` (for example `off 0.50`). The script writes it and the widget watches it, so clicks and shortcuts stay in step. Hyprland drops the shader on a config reload; the widget listens for `configreloaded` and runs `kino-screen sync`.

Generated shaders go in `$XDG_RUNTIME_DIR/kino-screen/`, with the strength in the file name. A new name makes Hyprland swap shaders in one step; reusing the name would need a blank frame between.

## Rules

- Don't use a `time` uniform in the shader. It forces constant redraws on an idle screen.
- Keep the clean centre of the frame cheap: the noise and smear run only near the edges.
- Shader noise must be computed. Hyprland screen shaders can't load textures.
- The edge numbers are measured from real footage: brightness falls to about 20% at the left and right edges and 70% at top and bottom.
- The plugin ID `io.github.kiloniner.kino` is permanent in the marketplace. Never change it.
- Write files only through `replace` in `kino-screen`, inside directories checked by `private_dir`. A plain `>` follows a planted symbolic link and overwrites whatever it points to.
- Never edit the user's Hyprland config from the plugin.
- Bump `version` in `manifest.json` for each release. The marketplace then needs a verification request for the new commit.

## Check a change

```bash
bash -n kino-screen
glslangValidator -S frag kino-screen.frag
/usr/lib/qt6/bin/qmllint -I "$OMARCHY_PATH/shell" BarWidget.qml
omarchy plugin validate .
omarchy agent look plugin .
```

qmllint warns about types from `qs.*` that it cannot resolve; built-in plugins get many of the same warnings. Look for errors and anything new after your change.

The preview tool shows the real state, so run `./kino-screen on` first to see the "on" icon. It doesn't show the pop-up.
