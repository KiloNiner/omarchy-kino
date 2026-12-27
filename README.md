# Kino for Omarchy

Makes your whole screen look like the feed from a Kino, the flying camera ball in *Stargate Universe*: dark, grimy edges, smeared ghosting towards the sides, and washed-out, slightly warm colours.

![A drawn desktop scene with the Kino effect on](preview.png)

*A drawn demo scene, rendered with the plugin's shader at 80% strength.*

- **Left-click** the round bar icon to turn the effect on or off. It's filled when the effect is on.
- **Right-click** for a switch and a strength slider (10–100%). The default is 50%, and your setting is remembered.

## Install

```bash
omarchy plugin add https://github.com/KiloNiner/omarchy-kino --enable
```

To move the icon:

```bash
omarchy bar move io.github.kiloniner.kino --section right
```

### Keyboard shortcut (optional)

The plugin doesn't touch your keybindings. To add one, put this in `~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER + CTRL + SHIFT + K", "Kino screen effect", "~/.config/omarchy/plugins/io.github.kiloniner.kino/kino-screen toggle")
```

### Command line

```
kino-screen [toggle|on|off|set|sync] [strength 0.1..1]
```

`set` saves a strength without turning the effect on.

## Requirements

Omarchy with the Omarchy shell and Hyprland's Lua configuration, which provides `hyprctl eval`. Nothing else to install: the script uses only Bash, coreutils, awk, sed and flock, and there is no network access.

Tested on one machine: Hyprland 0.57.2 with Intel UHD 630 graphics at 2560×1440.

## Good to know

- The effect covers everything on screen, including the bar. Hyprland's screen shader can't target one window.
- It uses the GPU. On the test machine, load with the whole screen constantly redrawing went from 39% to 63%.
- Screenshots taken with `grim` don't include it.
- Hyprland has one screen shader slot. If you use another shader, Kino replaces it while on, and turning Kino off leaves the slot empty until Hyprland reloads its config.
- Reloading Hyprland's config or restarting turns the effect off. The icon follows.

## Remove

Turn the effect off first, then:

```bash
omarchy plugin remove io.github.kiloniner.kino
```

Delete the shortcut from `bindings.lua` if you added one. The saved strength is in `~/.local/state/kino-screen/` and can be deleted too. If the effect is still showing, run `hyprctl reload`.

## Licence

[MIT](LICENSE). An unofficial fan project, not affiliated with or endorsed by the owners of Stargate. It contains no footage or artwork from the show.
