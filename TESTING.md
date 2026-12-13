# Verification and compatibility

## 1.0.1 · December 12, 2026

Tested with Omarchy 4.6.1, Qt 6.12.1, Hyprland 0.57.2 and Quickshell 0.3.2.

- Run `node --test tests/*.test.mjs`, `omarchy plugin validate .` and `omarchy agent look plugin .`. All ten tests passed. The preview reproduced the undefined QColor error on 1.0.0 and rendered the updated accent without QML errors on 1.0.1.
- In a separate Quickshell window, load the widget twice with a test bar API and the stock workspace widget listed after the clock. Confirm one layers button appears. Cancel must send no command. Confirming must request removal of only the stock entry. After the layout updates, check the number row, overflow tooltip, vertical sizing and removal of the first copy. This passed with the command intercepted.
- Exercised the installed Omarchy plugin registry functions on in-memory layouts. Enabling twice retained a single widget and disabling restored the original slot. Removing the built-in duplicate preserved all other widgets in two saved layouts.
- The marketplace compatibility checker reported no errors or warnings. Multiple monitors were simulated in unit tests. Physical multi-monitor and mouse input tests remain unverified.

## 1.0.0 · Historical checks

Verified locally on September 28, 2026 (PDT): Omarchy 4.0.4-1 / Quattro, Hyprland 0.56.2 with Lua dispatchers, and Quickshell 0.3.1.

### Automated checks

```sh
node --test tests/*.test.mjs
omarchy plugin validate .
```

The original six Node tests execute the shipped QML's JavaScript expressions/functions, rather than a second implementation. They cover positive workspace IDs (including 6, 10, 11, 12, and 100), deduplication, sorting, creation/removal inputs, excluding special/invalid IDs, validated focus commands, numeric labels, zero through eight dots, overflow, and exact tooltips. They do not substitute for a real QML load or mouse-interaction test.

The initial regression test reproduced the old widget's omission of IDs above 10, then passed after removing that upper bound.

### Live desktop checks

- Installed the two runtime files as `james.workspace-dots`; validated its manifest and explicitly enabled it in place of the old widget.
- Opened temporary test windows on workspaces 6, 7, 8, 9, 10, 11, 12, and 100 simultaneously, leaving the original active workspace unchanged.
- Inspected actual bar screenshots: all those numbered workspaces appeared; two- and three-digit labels were not clipped.
- Increased workspace 12 from one to nine windows. Inspected the five-window and eight/nine-window states: four dots below then dots above, with eight visible dots maximum and stable number placement.
- Closed all test-owned windows, verified their removal with Hyprland, and inspected the settled bar after the asynchronous update: only the original workspace labels/windows remained.
- Checked shell logs: no errors from Workspace Dots. Unrelated pre-existing portal and AI Usage plugin warnings were present.
- `preview.png` is a cropped real eight-window-state bar screenshot, enlarged and captioned. It contains only workspace indicators, not application contents.

### Boundaries

- Horizontal top bar tested. Vertical layout, multiple monitors, alternate themes/fonts, and unusual scaling have not been live-tested.
- Focus command validation and tooltip text are covered by automated tests. Physical clicking and hovering were not separately automated in this release check.
- No artificial upper workspace-ID limit is applied; IDs must be positive integers supplied by Hyprland. The physical bar width still limits how many labels fit on screen; the widget does not scroll.
- Workspaces 1–5 stay visible. Additional labels follow existing Hyprland workspaces, not a configured permanent row of every possible workspace number.
- Requires the Quattro shell interfaces and Lua dispatchers described in README.md; older Waybar-based Omarchy releases are not supported.
- These local checks do not establish marketplace approval or security certification. Consult the marketplace submission issue for its current automated checks and maintainer decision.
