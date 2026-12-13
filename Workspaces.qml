import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "james.workspace-dots"

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  // Each monitor gets its own instances. Hide only extra copies on this bar.
  readonly property var barWindow: root.QsWindow.window
  function firstOnBar() {
    if (!barWindow || !bar || typeof bar.moduleWidgets !== "function") return true
    var peers = bar.moduleWidgets(moduleName)
    for (var i = 0; i < peers.length; i++) {
      if (peers[i] && peers[i].barWindow === barWindow) return peers[i] === root
    }
    return true
  }
  visible: firstOnBar()

  // A saved layout can contain both the clone and its original. Keep the
  // stock row usable until the user explicitly chooses to replace it.
  function hasStockWidget(layout) {
    if (!layout) return false
    for (var section in layout) {
      var entries = layout[section]
      if (!Array.isArray(entries)) continue
      for (var i = 0; i < entries.length; i++) {
        var entry = entries[i]
        if (entry === "omarchy.workspaces" || (entry && entry.id === "omarchy.workspaces")) return true
      }
    }
    return false
  }

  readonly property bool conflict: hasStockWidget(bar && bar.layoutConfig)
  property bool choosing: false
  function close() { choosing = false }
  onConflictChanged: close()
  function keepDots() {
    if (!choosing || !conflict || !bar) return
    close()
    bar.run("omarchy plugin disable omarchy.workspaces")
  }

  function windowTooltip(id, count) {
    var message = count > 8 ? strings.t("overflow") : strings.tn("windows", count)
    return message.arg(Commons.I18n.formatNumber(id)).arg(Commons.I18n.formatNumber(count))
  }

  function validWorkspaceId(id) {
    return typeof id === "number" && isFinite(id) && id > 0 && Math.floor(id) === id
  }

  function workspaceById(id) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (values[i].id === id) return values[i]
    }

    return null
  }

  function workspaceIds() {
    var ids = [1, 2, 3, 4, 5]
    var values = Hyprland.workspaces.values

    for (var i = 0; i < values.length; i++) {
      var id = values[i].id
      if (validWorkspaceId(id) && ids.indexOf(id) === -1) ids.push(id)
    }

    ids.sort(function(left, right) { return left - right })
    return ids
  }

  function focusWorkspace(id) {
    if (!root.bar || !validWorkspaceId(id)) return
    Hyprland.dispatch('hl.dsp.focus({ workspace = "' + id + '" })')
  }

  readonly property real trailingGap: root.vertical ? 0 : Style.spaceReal(1.5)

  implicitWidth: conflict ? resolveButton.implicitWidth : grid.implicitWidth + trailingGap
  implicitHeight: conflict ? resolveButton.implicitHeight : grid.implicitHeight

  WidgetButton {
    id: resolveButton
    anchors.fill: parent
    visible: root.conflict
    bar: root.bar
    text: "󰌨"
    tooltipText: strings.t("duplicate.tooltip")
    onPressed: function(button) {
      if (button === Qt.LeftButton) root.choosing = !root.choosing
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.choosing && root.conflict
    contentWidth: popup.fittedContentWidth(Style.space(270))
    contentHeight: popup.fittedContentHeight(options.implicitHeight)

    Column {
      id: options
      width: parent.width
      spacing: Style.space(6)

      Text {
        width: parent.width
        textFormat: Text.PlainText
        wrapMode: Text.WordWrap
        text: strings.t("duplicate.question")
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }
      Button {
        width: parent.width
        text: strings.t("duplicate.confirm")
        bordered: true
        onClicked: root.keepDots()
      }
      Button {
        width: parent.width
        text: strings.t("duplicate.cancel")
        onClicked: root.close()
      }
    }
  }

  GridLayout {
    id: grid
    visible: !root.conflict
    anchors.fill: parent
    anchors.rightMargin: root.trailingGap
    columns: root.vertical ? 1 : root.workspaceIds().length
    columnSpacing: root.vertical ? 0 : Style.space(1)
    rowSpacing: root.vertical ? Style.space(2) : 0

    Repeater {
      model: root.conflict ? [] : root.workspaceIds()

      WidgetButton {
        id: workspaceButton
        required property int modelData

        readonly property var workspace: root.workspaceById(modelData)
        readonly property int windowCount: workspace !== null ? workspace.toplevels.values.length : 0
        readonly property color ink: focused ? Commons.Color.accent : foreground
        readonly property bool occupied: windowCount > 0
        readonly property bool focused: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === modelData

        bar: root.bar
        text: Commons.I18n.formatNumber(modelData)
        labelVisible: false
        tooltipText: root.windowTooltip(modelData, windowCount)
        opacity: occupied || focused ? 1 : 0.5
        horizontalMargin: 6
        verticalPadding: 6
        fixedWidth: root.vertical ? root.barSize : Math.max(Style.space(20), numberLabel.implicitWidth + Style.spaceReal(12))
        fixedHeight: root.barSize
        onPressed: function() { root.focusWorkspace(modelData) }

        Text {
          id: numberLabel
          anchors.centerIn: parent
          textFormat: Text.PlainText
          text: workspaceButton.text
          color: workspaceButton.ink
          font.family: workspaceButton.fontFamily
          font.pixelSize: workspaceButton.fontSize
          font.bold: workspaceButton.focused
          renderType: Text.NativeRendering
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
        }

        Row {
          anchors.horizontalCenter: parent.horizontalCenter
          y: Style.spaceReal(2)
          spacing: Style.spaceReal(2)

          Repeater {
            model: Math.max(0, Math.min(4, workspaceButton.windowCount - 4))
            Rectangle {
              width: Style.spaceReal(2)
              height: Style.spaceReal(2)
              radius: Style.spaceReal(1)
              color: workspaceButton.ink
            }
          }
        }

        Row {
          anchors.horizontalCenter: parent.horizontalCenter
          y: parent.height - height - Style.spaceReal(2)
          spacing: Style.spaceReal(2)

          Repeater {
            model: Math.min(4, workspaceButton.windowCount)
            Rectangle {
              width: Style.spaceReal(2)
              height: Style.spaceReal(2)
              radius: Style.spaceReal(1)
              color: workspaceButton.ink
            }
          }
        }
      }
    }
  }
}
