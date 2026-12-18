import QtQuick
import qs.Commons
import qs.Commons as Commons

// The notifications of one app: a header with its icon, name and count
// (fold it, or close them all), then its cards. Folded, only the newest
// shows.
Column {
  id: root

  required property var island
  required property var group
  property bool folded: false
  property real now: Date.now()
  signal foldToggled()

  readonly property int count: group ? group.rows.length : 0
  readonly property color textColor: Commons.Color.bar.text

  function recordVisible(top, height) {
    for (let i = 0; i < cards.count; i++) {
      const card = cards.itemAt(i)
      if (!card || card.row.read) continue
      const overlap = Math.min(card.y + card.height, top + height) - Math.max(card.y, top)
      if (overlap >= Math.min(card.height, height) / 2) island.notify.seen[card.row.key] = true
    }
  }

  spacing: Style.spacing.sm

  Item {
    width: parent.width
    height: Style.space(22)
    visible: root.count > 1

    Row {
      anchors.left: parent.left
      anchors.right: buttons.left
      spacing: Style.spacing.md
      anchors.verticalCenter: parent.verticalCenter
      NotificationIcon {
        anchors.verticalCenter: parent.verticalCenter
        row: root.group.rows[0]
        size: Style.space(16)
      }
      Text {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, parent.width - Style.space(16) - parent.spacing)
        textFormat: Text.PlainText
        elide: Text.ElideRight
        text: root.group.app + "  ·  " + root.count
          + (root.group.unread ? "  ·  " + root.island.tr("nt_unread", root.group.unread) : "")
        color: Util.alpha(root.textColor, 0.72)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        font.bold: true
      }
    }
    Row {
      id: buttons
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.spacing.xs
      IslandButton {
        glyph: root.folded ? "󰅀" : "󰅃"
        label: root.island.tr(root.folded ? "a11y_unfold" : "a11y_fold")
        size: Style.space(22)
        glyphSize: Style.font.bodySmall
        onClicked: root.foldToggled()
      }
      IslandButton {
        visible: root.group.rows.some(r => r.live)
        glyph: "󰅖"
        label: root.island.tr("a11y_closeGroup")
        size: Style.space(22)
        glyphSize: Style.font.bodySmall
        onClicked: root.island.notify.dismissGroup(root.group.key)
      }
    }
  }

  Repeater {
    id: cards
    model: root.folded ? root.group.rows.slice(0, 1) : root.group.rows
    NotificationCard {
      required property var modelData
      island: root.island
      row: modelData
      now: root.now
      showApp: root.count === 1
      width: root.width
    }
  }

  Text {
    visible: root.folded && root.count > 1
    text: root.island.tr("nt_more", root.count - 1)
    color: Util.alpha(root.textColor, 0.6)
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
    leftPadding: Style.spacing.lg
  }
}
