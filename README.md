# Workspace Dots

Workspace Dots is an Omarchy Quattro bar widget that shows workspace numbers and a dot for each open window. It always shows workspaces 1–5 and adds every existing positive numbered workspace, including IDs above 10. Hyprland scratchpads and other nonpositive special workspace IDs are excluded. Numbers stay centered as windows open or close; empty workspaces are dimmed and the active number is bold and accented.

Each workspace shows up to eight dots: the first four below the number and the next four above it. Empty workspaces show no dots. Hovering shows the exact window count, with `(showing 8 dots)` when the count exceeds eight. The widget supports horizontal and vertical bars.

![Workspace Dots preview](preview.png)

## Requirements

Use the Omarchy shell with Hyprland, Quickshell and Omarchy’s Lua workspace focus dispatcher. Version 1.0.1 was tested on Omarchy 4.6.1 with Qt 6.12. It uses the shell’s Translations, PopupCard and bar APIs. Older shells without those components and Waybar are unsupported. It adds no runtime packages, network calls, services, or polling. Node.js is needed only to run development tests.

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

Omarchy replaces its built-in Workspaces widget in place. If you already use another custom workspace clone, disable that clone before enabling Workspace Dots.

## Update

For Git installations, review and apply the update without adding a second widget.

```sh
omarchy plugin update james.workspace-dots
```

## If workspace numbers appear twice

A saved layout can contain both Workspace Dots and Omarchy’s built-in Workspaces widget. In that case, Workspace Dots displays a **layers icon** in its own slot and leaves the built-in numbers available. Click the icon and choose **Keep Workspace Dots** to remove the built-in row and show the dots in their original position. Cancel leaves the layout alone. The button runs `omarchy plugin disable omarchy.workspaces` only after confirmation.

If the layout contains two copies of Workspace Dots itself, only one appears per bar. The widget never rewrites your layout on startup. It leaves unrelated third-party workspace widgets alone.

## Install from a local archive

Extract the archive, then from its extracted root copy the runtime and attribution files into a new plugin folder. Do not overwrite an existing installation with these first-install commands; back it up and review the changes first. The archive contains `Workspaces.qml` and `manifest.json` at its root.

```sh
mkdir -p ~/.config/omarchy/plugins
mkdir ~/.config/omarchy/plugins/james.workspace-dots && \
  cp -r Workspaces.qml manifest.json i18n LICENSE NOTICE.md ~/.config/omarchy/plugins/james.workspace-dots/
omarchy-shell shell rescanPlugins
cp ~/.config/omarchy/shell.json ~/.config/omarchy/shell.json.workspace-dots.bak
omarchy plugin enable james.workspace-dots
```

If the widget is not detected, run `omarchy-shell shell rescanPlugins` again. If it still does not load, run `omarchy restart shell`. No configuration reset is needed.

## Restore and remove

```sh
omarchy plugin disable james.workspace-dots
omarchy plugin remove james.workspace-dots
```

To inspect the original configuration, compare it with `~/.config/omarchy/shell.json.workspace-dots.bak`; restore only the settings you intend to change.

## Development and attribution

Run `node --test tests/*.test.mjs` and `omarchy plugin validate .` from the repository root. The widget derives from [Omarchy](https://github.com/omacom/omarchy)'s `Workspaces.qml` and is distributed under the **MIT license**, preserving upstream attribution. See [LICENSE](LICENSE), [NOTICE.md](NOTICE.md), and [TESTING.md](TESTING.md) for verification and compatibility details.
