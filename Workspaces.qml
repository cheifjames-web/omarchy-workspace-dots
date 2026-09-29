import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "james.workspace-dots"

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
    root.bar.run("hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ workspace = \"" + id + "\" })"))
  }

  readonly property real trailingGap: root.vertical ? 0 : Style.spaceReal(1.5)

  implicitWidth: grid.implicitWidth + trailingGap
  implicitHeight: grid.implicitHeight

  GridLayout {
    id: grid
    anchors.fill: parent
    anchors.rightMargin: root.trailingGap
    columns: root.vertical ? 1 : root.workspaceIds().length
    columnSpacing: root.vertical ? 0 : Style.space(1)
    rowSpacing: root.vertical ? Style.space(2) : 0

    Repeater {
      model: root.workspaceIds()

      WidgetButton {
        id: workspaceButton
        required property int modelData

        readonly property var workspace: root.workspaceById(modelData)
        readonly property int windowCount: workspace !== null ? workspace.toplevels.values.length : 0
        readonly property bool occupied: windowCount > 0
        readonly property bool focused: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === modelData

        bar: root.bar
        text: String(modelData)
        labelVisible: false
        tooltipText: "Workspace " + modelData + ": " + windowCount + (windowCount === 1 ? " window" : " windows") + (windowCount > 8 ? " (showing 8 dots)" : "")
        opacity: occupied || focused ? 1 : 0.5
        horizontalMargin: 6
        verticalPadding: 6
        fixedWidth: root.vertical ? root.barSize : Math.max(Style.space(20), numberLabel.implicitWidth + Style.spaceReal(12))
        fixedHeight: root.barSize
        onPressed: function() { root.focusWorkspace(modelData) }

        Text {
          id: numberLabel
          anchors.centerIn: parent
          text: workspaceButton.text
          color: workspaceButton.focused ? Color.accent : workspaceButton.foreground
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
              color: workspaceButton.focused ? Color.accent : workspaceButton.foreground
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
              color: workspaceButton.focused ? Color.accent : workspaceButton.foreground
            }
          }
        }
      }
    }
  }
}
