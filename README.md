# Workspace Dots for Omarchy

Find an empty workspace or see which one has the most windows. Each number shows up to eight dots, one per open window. **Click a number to switch. Hover for the exact count.**

[![Workspace Dots on an illustrated sunset. In this example workspace 2 is empty and workspace 3 is active with six open windows.](preview.png)](https://plugins.omarchy.org/plugin.html?id=james.workspace-dots)

[Omarchy marketplace](https://plugins.omarchy.org/plugin.html?id=james.workspace-dots) · [Latest release](https://github.com/cheifjames-web/omarchy-workspace-dots/releases/latest) · [Update](#update) · [Troubleshooting](#troubleshooting)

## Read the dots

In the preview, **2** is dim because it’s empty. **3** is active, so it takes the theme’s accent color. The four dots below it and two above add up to six windows.

- The first four dots sit below the number. The next four go above it, so the number stays centered.
- Nine or more windows still show eight dots. Hover to see the total.
- Workspaces 1–5 stay visible. Other numbered workspaces appear when they exist, including 12 in the example. Scratchpads stay out of the row.

The preview shows the widget enlarged with sample counts. Your bar supplies the font, colors, and orientation.

## Install

Designed for Omarchy’s Quickshell bar and Hyprland. Tested on **Omarchy 4.6.1 with Qt 6.12.1**. The widget uses the shell’s built-in components and Lua workspace dispatcher. It needs no extra packages, network access, polling or background service. Waybar and older shells without these components are unsupported.

Review [the widget](Workspaces.qml), then run the following commands. The first line saves your bar layout.

```sh
cp -p ~/.config/omarchy/shell.json ~/.config/omarchy/shell.json.bak.$(date +%s)
omarchy plugin add https://github.com/cheifjames-web/omarchy-workspace-dots.git
omarchy plugin enable james.workspace-dots
```

Omarchy replaces its built-in Workspaces widget in place. If you use another custom workspace clone, disable that clone first.

## Update

If you installed from Git, run this once and review the changes.

```sh
omarchy plugin update james.workspace-dots
```

[Version 1.0.1](https://github.com/cheifjames-web/omarchy-workspace-dots/releases/tag/v1.0.1) fixes active colors on Qt 6.12 and prevents duplicate workspace rows.

## Troubleshooting

**A layers icon appeared instead of dots.** Your layout also contains Omarchy’s built-in workspace numbers. Click the layers icon and choose **Keep Workspace Dots**. The widget runs `omarchy plugin disable omarchy.workspaces` to remove the built-in row and show the dots in their original slot. **Cancel** leaves the layout unchanged.

**I still see two rows.** Workspace Dots shows only one copy of itself per bar. Check for a different third-party workspace widget with `omarchy plugin list`. Disable that widget if you only want the dots.

**The widget didn’t appear.** Run `omarchy-shell shell rescanPlugins` and check that Workspace Dots is enabled. If necessary, run `omarchy restart shell`.

<details>
<summary>Install from a ZIP archive</summary>

Extract the [release ZIP](https://github.com/cheifjames-web/omarchy-workspace-dots/releases/latest) and open a terminal in the extracted folder. These commands are for a new install. Archive installs require manual updates, including the `i18n` folder.

```sh
cp -p ~/.config/omarchy/shell.json ~/.config/omarchy/shell.json.bak.$(date +%s)
mkdir -p ~/.config/omarchy/plugins
mkdir ~/.config/omarchy/plugins/james.workspace-dots && \
  cp -r Workspaces.qml manifest.json i18n LICENSE NOTICE.md ~/.config/omarchy/plugins/james.workspace-dots/
omarchy-shell shell rescanPlugins
omarchy plugin enable james.workspace-dots
```

</details>

## Restore and remove

Disabling Workspace Dots restores Omarchy’s built-in widget. Run the second command to remove the plugin files as well.

```sh
omarchy plugin disable james.workspace-dots
omarchy plugin remove james.workspace-dots
```

## Development

Run `node --test tests/*.test.mjs` and `omarchy plugin validate .` from the repository root. Node.js is only needed for tests. See [test coverage](TESTING.md) and the [changelog](CHANGELOG.md).

Derived from [Omarchy’s workspace widget](https://github.com/omacom/omarchy). Distributed under the [MIT license](LICENSE) with [upstream attribution](NOTICE.md).
