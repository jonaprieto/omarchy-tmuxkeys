# Omarchy Tmux Keys

[![Omarchy plugin](https://badgen.net/badge/Omarchy/plugin/orange)](https://omarchy.org)
[![Built with QML](https://badgen.net/badge/built%20with/QML/green)](https://doc.qt.io/qt-6/qtqml-index.html)
[![Test](https://github.com/jonaprieto/omarchy-tmuxkeys/actions/workflows/test.yml/badge.svg)](https://github.com/jonaprieto/omarchy-tmuxkeys/actions/workflows/test.yml)
[![License: MIT](https://badgen.net/badge/license/MIT/blue)](LICENSE)

Learn tmux while you use it. A menu for [Omarchy](https://omarchy.org) shows the main tmux keys and presses the one you choose, like which-key in Emacs.

<img src="preview.png" alt="The menu, with the keys for panes, windows and sessions in three columns" width="800">

## Install

```bash
omarchy plugin add https://github.com/jonaprieto/omarchy-tmuxkeys.git --enable
```

It uses tmux, which comes with Omarchy.

Then open it with a shortcut. Add this line to `~/.config/hypr/bindings.lua` to use `Super+Alt+K`, which normally opens Omarchy's list of tmux keys:

```lua
o.rebind("SUPER + ALT + K", "Tmux keys", { panel = "jonaprieto.tmuxkeys" })
```

## Use

1. Press **Super+Alt+K**. If tmux isn't open, press Enter to open it.
2. Press a key from the menu, or click it. **Esc** closes the menu.

The keys are the real tmux keys. To use one without the menu, press **Ctrl+Space**, let go, then press the key.

- `k` and `K` close a window or a session, and ask first. `x` closes a pane right away.
- `d` leaves tmux with your programs still running. Open tmux again to return to them.
- `?` shows every tmux key.

With tmux open in several terminals, the menu acts on the one you used last. Its session name is at the top right.

## Your own tmux keys

The menu describes the keys in Omarchy's `~/.config/tmux/tmux.conf`. It finds a changed prefix by itself. If you change other keys, change them in `KeyMap.js` too: the menu presses the key it shows, whatever tmux does with it.

## Update

```bash
omarchy plugin update jonaprieto.tmuxkeys
```

## Remove

Delete the line you added to `~/.config/hypr/bindings.lua`, then run:

```bash
omarchy plugin remove jonaprieto.tmuxkeys
```

## Languages

English and Spanish. To add another, copy `i18n/en.json` to a file named after its language code and translate the values.

## Test

```bash
node test_keys.mjs
omarchy plugin validate "$PWD"
```

## License

[MIT](LICENSE), the same as Omarchy.
