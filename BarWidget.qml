import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "io.github.kiloniner.kino"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  // Both come from the state file, so the shortcut and the bar always agree.
  property bool effectOn: false
  property real strength: 0.5
  property bool popupOpen: false

  readonly property string script: decodeURIComponent(String(Qt.resolvedUrl("kino-screen")).replace(/^file:\/\//, ""))
  readonly property string stateHome: Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")

  // One command runs at a time; while it does, only the newest strength is kept.
  property var queue: []

  function close() { popupOpen = false }

  function send(args) {
    var next = queue.filter(function(q) { return !(args[0] === "set" && q[0] === "set") })
    next.push(args)
    queue = next
    pump()
  }

  function pump() {
    if (command.running || queue.length === 0) return
    var args = queue[0]
    queue = queue.slice(1)
    command.command = [root.script].concat(args)
    command.running = true
  }

  function readState(text) {
    var match = /^(on|off) ([01]\.\d\d)\s*$/.exec(String(text || ""))
    if (!match) return
    effectOn = match[1] === "on"
    strength = Math.max(0.1, Math.min(1, Number(match[2])))
  }

  Component.onCompleted: send(["sync"])

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Process {
    id: command
    onExited: {
      stateFile.reload()
      root.pump()
    }
    stderr: StdioCollector {
      onStreamFinished: if (text.trim() !== "") console.warn("kino", text.trim())
    }
  }

  FileView {
    id: stateFile
    path: root.stateHome + "/kino-screen/state"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.readState(text())
  }

  // Reloading Hyprland's config drops the shader, so check what is really showing.
  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event && String(event.name) === "configreloaded") root.send(["sync"])
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.effectOn ? "󰻂" : "󰻃"
    tooltipText: strings.t(root.effectOn ? "tooltip.on" : "tooltip.off")
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) root.popupOpen = !root.popupOpen
      else if (mouseButton === Qt.LeftButton) root.send(["toggle"])
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(280))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(12)

      Item {
        width: parent.width
        height: Math.max(title.implicitHeight, power.implicitHeight)

        Text {
          id: title
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: strings.t("title")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.subtitle
          font.bold: true
        }
        ToggleSwitch {
          id: power
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          checked: root.effectOn
          onToggled: root.send(["toggle"])
        }
      }

      Item {
        width: parent.width
        height: label.implicitHeight

        Text {
          id: label
          anchors.left: parent.left
          textFormat: Text.PlainText
          text: strings.t("strength")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.body
        }
        Text {
          anchors.right: parent.right
          textFormat: Text.PlainText
          text: strings.t("percent").arg(Commons.I18n.formatNumber(Math.round(slider.liveValue * 100)))
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.body
        }
      }

      PanelSlider {
        id: slider
        width: parent.width
        bar: root.bar
        minimum: 0.1
        maximum: 1
        step: 0.05
        value: root.strength
        onMoved: function(v) { root.send(["set", v.toFixed(2)]) }
        onReleased: function(v) {
          root.strength = Number(v.toFixed(2))
          root.send(["set", v.toFixed(2)])
        }
      }
    }
  }
}
