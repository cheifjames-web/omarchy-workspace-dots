# Workspace Dots

Workspace Dots is an Omarchy Quattro bar widget that shows workspace numbers and a dot for each open window. It always shows workspaces 1–5 and adds every existing positive numbered workspace, including IDs above 10. Hyprland scratchpads and other nonpositive special workspace IDs are excluded. Numbers stay centered as windows open or close; empty workspaces are dimmed and the active number is bold and accented.

Each workspace shows up to eight dots: the first four below the number and the next four above it. Empty workspaces show no dots. Hovering shows the exact window count, with `(showing 8 dots)` when the count exceeds eight. The QML supports horizontal and vertical bars; only the horizontal layout has been live tested.

![Workspace Dots preview](preview.png)

## Requirements

Omarchy Quattro shell and Hyprland with Omarchy's Lua workspace focus dispatcher. Qt Quick and Quickshell are provided by Omarchy. This is not a Waybar widget or a plugin for older Omarchy versions. It adds no runtime packages, network calls, services, or polling. Node.js is needed only to run development tests.

## Install from a public Git repository

Review the source, then install from the public repository:

```sh
omarchy plugin add https://github.com/cheifjames-web/omarchy-workspace-dots.git
```

Before enabling, back up your shell configuration:

```sh
cp ~/.config/omarchy/shell.json ~/.config/omarchy/shell.json.workspace-dots.bak
omarchy plugin enable james.workspace-dots
```

The manifest's `clonedFrom: omarchy.workspaces` makes explicit enable replace the stock workspace slot. If another custom clone of `omarchy.workspaces` is enabled, disable that clone explicitly before enabling Workspace Dots to avoid duplicate widgets. The plugin itself never writes shell configuration automatically.

## Install from a local archive

Extract the archive, then from its extracted root copy the runtime and attribution files into a new plugin folder. Do not overwrite an existing installation with these first-install commands; back it up and review the changes first. The archive contains `Workspaces.qml` and `manifest.json` at its root.

```sh
mkdir -p ~/.config/omarchy/plugins
mkdir ~/.config/omarchy/plugins/james.workspace-dots && \
  cp Workspaces.qml manifest.json LICENSE NOTICE.md ~/.config/omarchy/plugins/james.workspace-dots/
omarchy-shell shell rescanPlugins
cp ~/.config/omarchy/shell.json ~/.config/omarchy/shell.json.workspace-dots.bak
omarchy plugin enable james.workspace-dots
```

If the widget is not detected, run `omarchy-shell shell rescanPlugins` again. If it still does not load, run `omarchy restart shell`. No configuration reset is needed.

## Restore and remove

```sh
omarchy plugin enable omarchy.workspaces
omarchy plugin remove james.workspace-dots --yes
```

To inspect the original configuration, compare it with `~/.config/omarchy/shell.json.workspace-dots.bak`; restore only the settings you intend to change.

## Development and attribution

Run `node --test tests/*.test.mjs` and `omarchy plugin validate .` from the repository root. The widget derives from [Omarchy](https://github.com/omacom/omarchy)'s `Workspaces.qml` and is distributed under the **MIT license**, preserving upstream attribution. See [LICENSE](LICENSE), [NOTICE.md](NOTICE.md), and [TESTING.md](TESTING.md) for verification and compatibility details.
