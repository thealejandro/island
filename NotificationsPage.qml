import QtQuick
import QtQuick.Controls as Controls
import qs.Commons
import qs.Commons as Commons
import "NotificationModel.js" as NM

// Live and retained messages share one newest-first timeline per sender.
// Silence, mark read, close all and clear the history along the top.
Column {
  id: root

  required property var island
  required property real viewportHeight
  readonly property var notify: island.notify
  readonly property var live: notify ? notify.liveRows : []
  readonly property var earlier: notify ? notify.historyRows : []
  readonly property var groups: NM.groupByApp(notify ? notify.rows : [])
  readonly property color textColor: Commons.Color.bar.text
  readonly property color dimColor: Util.alpha(Commons.Color.bar.text, 0.72)
  // Groups folded by hand; big groups start folded.
  property var folds: ({})
  property real now: Date.now()
  readonly property var order: NM.keyboardOrder(groups, folds, [])
  onOrderChanged: island.keyboardOrder = order
  Component.onCompleted: island.keyboardOrder = order

  spacing: Style.spacing.lg

  Timer {
    interval: 30000
    repeat: true
    running: root.visible && root.island.isOpen
    onTriggered: root.now = Date.now()
  }

  // Off, or standing by: say so instead of an empty list.
  Text {
    width: parent.width
    visible: !root.notify
    wrapMode: Text.WordWrap
    text: root.island.tr(root.island.notificationsStandby ? "note_notifyStandby" : "note_notifyOff")
    color: root.dimColor
    font.family: Style.font.family
    font.pixelSize: Style.font.bodySmall
  }

  Flow {
    id: actions
    width: parent.width
    visible: !!root.notify
    spacing: Style.spacing.sm
    IslandPill {
      glyph: "󰂛"
      label: root.island.tr("nt_dnd")
      on: !!root.notify && root.notify.doNotDisturb
      onClicked: root.island.toggleDoNotDisturb()
    }
    IslandPill {
      visible: !!root.notify && root.notify.unread > 0
      label: root.island.tr("nt_markRead")
      onClicked: root.notify.markAllRead()
    }
    IslandPill {
      visible: root.live.length > 0
      label: root.island.tr("nt_dismissAll")
      onClicked: root.notify.dismissAll()
    }
    IslandPill {
      visible: root.earlier.length > 0
      label: root.island.tr("nt_clear")
      onClicked: root.notify.clearHistory()
    }
  }

  // Nothing at all.
  Column {
    width: parent.width
    visible: !!root.notify && root.live.length === 0 && root.earlier.length === 0
    spacing: Style.spacing.sm
    topPadding: Style.spacing.lg
    bottomPadding: Style.spacing.lg
    Glyph {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.island.doNotDisturb ? "󰂛" : "󰂚"
      color: Util.alpha(Commons.Color.accent, 0.8)
      font.family: Style.font.family
      font.pixelSize: Style.font.icon + Style.space(10)
    }
    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.island.tr("nt_empty")
      color: root.textColor
      font.family: Style.font.family
      font.pixelSize: Style.font.body
      font.bold: true
    }
    Text {
      width: parent.width
      horizontalAlignment: Text.AlignHCenter
      wrapMode: Text.WordWrap
      text: root.island.tr("nt_emptyHint")
      color: root.dimColor
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
    }
  }

  ListView {
    id: list
    visible: root.groups.length > 0
    width: root.width
    height: Math.max(0, root.viewportHeight - actions.height - root.spacing)
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.VerticalFlick
    spacing: Style.spacing.lg
    model: root.groups
    Controls.ScrollBar.vertical: Controls.ScrollBar {
      policy: list.contentHeight > list.height ? Controls.ScrollBar.AlwaysOn : Controls.ScrollBar.AlwaysOff
    }

    delegate: NotificationGroup {
      required property var modelData
      island: root.island
      group: modelData
      width: list.width - Style.space(12)
      now: root.now
      folded: NM.isFolded(root.folds, modelData)
      onFoldToggled: {
        const next = Object.assign({}, root.folds)
        next[modelData.key] = !folded
        root.folds = next
      }
    }

    // Only account for cards actually visible after scrolling settles.
    function collect() {
      if (!root.notify?.reading || !visible || moving) return
      for (const item of contentItem.children) {
        if (item.recordVisible && item.y < contentY + height && item.y + item.height > contentY)
          item.recordVisible(contentY - item.y, height)
      }
    }
    onContentYChanged: settle.restart()
    onContentHeightChanged: settle.restart()
    onMovementEnded: settle.restart()
    onModelChanged: settle.restart()
    Timer { id: settle; interval: 250; onTriggered: list.collect() }

    Connections {
      target: root.island
      function onKeyboardKeyChanged() { Qt.callLater(list.revealSelection) }
      function onIsOpenChanged() {
        if (root.island.isOpen) {
          list.positionViewAtBeginning()
          settle.restart()
        }
      }
    }
    function revealSelection() {
      if (!root.island.keyboardMode) return
      const key = root.island.keyboardKey
      const index = root.groups.findIndex(g => g.rows.some(r => r.key === key))
      if (index >= 0 && !itemAtIndex(index)) positionViewAtIndex(index, ListView.Beginning)
    }
    Component.onCompleted: { settle.restart(); Qt.callLater(revealSelection) }
  }
}
