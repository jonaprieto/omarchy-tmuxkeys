import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "KeyMap.js" as KeyMap

Item {
  id: root

  property var shell: null
  property var manifest: null

  property bool opened: false
  property bool loaded: false
  property var client: null
  property var pending: null

  readonly property color foreground: Commons.Color.menu.text
  readonly property string fontFamily: Style.font.menuFamily

  function open(payloadJson) {
    root.loaded = false
    root.client = null
    root.pending = null
    root.opened = true
    clients.running = true
    Qt.callLater(function() { keyCatcher.forceActiveFocus() })
  }

  function close() {
    root.opened = false
  }

  function dismiss() {
    root.opened = false
    if (root.shell && typeof root.shell.hide === "function")
      root.shell.hide((root.manifest && root.manifest.id) || "jonaprieto.tmuxkeys")
  }

  function press(key) {
    var item = KeyMap.itemFor(key)
    if (!item) return
    if (item.confirm) root.pending = item
    else root.send(key)
  }

  function send(key) {
    Quickshell.execDetached(["tmux", "send-keys", "-K", "-c", root.client.name, root.client.prefix, key])
    root.dismiss()
  }

  function accept() {
    if (!root.client) {
      Quickshell.execDetached(["omarchy-launch-terminal-tmux"])
      root.dismiss()
    } else if (root.pending) {
      root.send(root.pending.key)
    }
  }

  function keyName(event) {
    if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return ""
    switch (event.key) {
    case Qt.Key_Left: return "Left"
    case Qt.Key_Right: return "Right"
    case Qt.Key_Up: return "Up"
    case Qt.Key_Down: return "Down"
    }
    return event.text
  }

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Process {
    id: clients
    command: ["tmux", "list-clients", "-F", "#{client_activity} #{prefix} #{client_name} #{client_session}"]
    stdout: StdioCollector { id: clientList }
    onExited: {
      root.client = KeyMap.latestClient(clientList.text)
      root.loaded = true
    }
  }

  component Label: Text {
    textFormat: Text.PlainText
    color: root.foreground
    font.family: root.fontFamily
    font.pixelSize: Style.font.title
    elide: Text.ElideRight
  }

  component KeyRow: Rectangle {
    id: row
    property string keyText
    property string description
    property bool pressable: true
    signal pressed()

    implicitWidth: cap.width + Style.spacing.xl + text.implicitWidth + Style.spacing.md * 2
    implicitHeight: cap.height + Style.spacing.md
    radius: Style.cornerRadius
    color: pressable && mouse.containsMouse ? Commons.Color.menu.selectedBackground : "transparent"

    Rectangle {
      id: cap
      anchors.left: parent.left
      anchors.leftMargin: Style.spacing.md
      anchors.verticalCenter: parent.verticalCenter
      width: Math.max(height, capText.implicitWidth + Style.spacing.lg * 2)
      height: Style.font.title + Style.spacing.md * 2
      radius: Math.min(Style.cornerRadius, Style.space(4))
      color: Util.alpha(root.foreground, 0.1)

      Label {
        id: capText
        anchors.centerIn: parent
        text: row.keyText
        font.bold: true
      }
    }

    Label {
      id: text
      anchors.left: cap.right
      anchors.leftMargin: Style.spacing.xl
      anchors.right: parent.right
      anchors.rightMargin: Style.spacing.md
      anchors.verticalCenter: parent.verticalCenter
      text: row.description
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      enabled: row.pressable
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: row.pressed()
    }
  }

  OverlayWindow {
    id: panel
    shown: root.opened
    WlrLayershell.namespace: "omarchy-tmuxkeys"

    Rectangle {
      anchors.fill: parent
      color: Commons.Color.menu.scrim
    }

    MouseArea {
      anchors.fill: parent
      onClicked: root.dismiss()
    }

    Item {
      id: keyCatcher
      focus: true
      Keys.onPressed: function(event) {
        event.accepted = true
        if (event.key === Qt.Key_Escape) root.dismiss()
        else if (!root.loaded) return
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.accept()
        else if (root.client && !root.pending) root.press(root.keyName(event))
      }
    }

    BorderSurface {
      id: card
      visible: root.loaded
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      anchors.bottomMargin: Style.space(48)
      width: Math.min(Style.space(800), panel.width - Style.gapsOut * 2)
      height: content.implicitHeight + contentTopInset + contentBottomInset
      radius: Style.cornerRadius
      color: Commons.Color.menu.background
      borderSpec: Border.surfaceSpec("menu", "border", Commons.Color.menu.border, Math.max(1, Style.space(2)))
      padding: Style.spacing.panelPadding

      MouseArea { anchors.fill: parent }

      Column {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: card.contentLeftInset
        anchors.rightMargin: card.contentRightInset
        anchors.topMargin: card.contentTopInset
        spacing: Style.spacing.panelGap

        Item {
          visible: !!root.client && !root.pending
          width: parent.width
          height: prefixText.implicitHeight

          Label {
            id: prefixText
            anchors.left: parent.left
            anchors.right: sessionText.left
            anchors.rightMargin: Style.spacing.xl
            text: root.client ? strings.t("prefix").arg(KeyMap.prefixLabel(root.client.prefix)) : ""
          }
          Label {
            id: sessionText
            anchors.right: parent.right
            width: Math.min(implicitWidth, parent.width / 3)
            text: root.client ? root.client.session : ""
            opacity: 0.6
          }
        }

        Row {
          id: columns
          visible: !!root.client && !root.pending
          width: parent.width
          spacing: Style.spacing.panelGap

          Repeater {
            model: KeyMap.groups

            Column {
              id: group
              required property var modelData
              width: (columns.width - columns.spacing * 2) / 3

              Label {
                leftPadding: Style.spacing.md
                bottomPadding: Style.spacing.md
                text: strings.t(group.modelData.id)
                color: Commons.Color.menu.selectedText
                font.bold: true
              }

              Repeater {
                model: group.modelData.items

                KeyRow {
                  required property var modelData
                  width: group.width
                  keyText: KeyMap.label(modelData.key)
                  description: strings.t(modelData.id)
                  pressable: KeyMap.pressable(modelData)
                  onPressed: root.press(modelData.key)
                }
              }
            }
          }
        }

        Label {
          visible: !root.client
          width: parent.width
          text: strings.t("start.title")
          font.pixelSize: Style.font.heading
          font.bold: true
          wrapMode: Text.Wrap
        }
        Label {
          visible: !root.client || !!root.pending
          width: parent.width
          text: root.pending ? strings.t("confirm." + root.pending.id).arg(root.client.session) : strings.t("start.body")
          wrapMode: Text.Wrap
        }

        Row {
          spacing: Style.spacing.panelGap

          KeyRow {
            visible: !root.client || !!root.pending
            keyText: "Enter"
            description: strings.t(root.pending ? "confirm" : "start.open")
            onPressed: root.accept()
          }
          KeyRow {
            keyText: "Esc"
            description: strings.t("cancel")
            onPressed: root.dismiss()
          }
          KeyRow {
            visible: !!root.client && !root.pending
            keyText: KeyMap.help.key
            description: strings.t(KeyMap.help.id)
            onPressed: root.press(KeyMap.help.key)
          }
        }
      }
    }
  }
}
