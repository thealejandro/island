pragma ComponentBehavior: Bound
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs.Commons
import qs.Commons as Commons

Row {
  id: strip
  required property var island
  required property bool resting
  readonly property var cfg: island.cfg
  readonly property var order: cfg.statusOrder.slice(0, 256).split(/\s+/).filter((s, i, a) =>
    /^(wifi|speed|bluetooth|clock|alerts|volume|caps|battery)$/.test(s) && a.indexOf(s) === i)
  readonly property color ink: cfg.statusSurface === "black" ? "white" : Commons.Color.bar.text
  readonly property var devices: Networking.devices?.values ?? []
  readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi && d.connected)
    ?? devices.find(d => d.type === DeviceType.Wifi) ?? null
  readonly property bool joining: Networking.wifiEnabled && !wifi?.connected
    && (wifi?.networks?.values ?? []).some(n => n.stateChanging)
  readonly property var connectedNetwork: (wifi?.networks?.values ?? []).find(n => n.connected)
  readonly property bool bluetoothConnected: (Bluetooth.devices?.values ?? []).some(d => d.connected)
  readonly property var sink: order.includes("volume") ? Pipewire.defaultAudioSink : null
  readonly property var battery: UPower.displayDevice
  readonly property int level: battery?.isPresent ? Math.round(100 * battery.percentage) : -1
  readonly property bool charging: battery?.state === UPowerDeviceState.Charging
  readonly property bool motion: island.animate && resting && Style.duration(250) > 0
  // Each slot owns half its gap so a radio can enter without a spacing jump.
  spacing: 0

  required property bool nearby
  signal chosen()
  PwObjectTracker { objects: strip.sink ? [strip.sink] : [] }
  SystemClock { id: clock; precision: SystemClock.Minutes }

  // Sample only the selected link. Never compare counters across devices or suspend.
  readonly property string link: (wifi?.connected ? wifi : devices.find(d => d.type === DeviceType.Wired && d.connected))?.name ?? ""
  property real lastBytes: 0
  property real lastTime: 0
  property real rate: 0
  function resetRate() { rate = 0; lastTime = 0 }
  onLinkChanged: resetRate()
  FileView {
    id: counters
    path: "/proc/net/dev"
    printErrors: false
    preload: false
    onLoaded: {
      const line = text().split("\n").find(s => s.trim().startsWith(strip.link + ":"))
      if (!line) return strip.resetRate()
      const bytes = Number(line.slice(line.lastIndexOf(":") + 1).trim().split(/\s+/)[0])
      const now = Date.now()
      const dt = now - strip.lastTime
      strip.rate = dt > 0 && dt < 6000 && bytes >= strip.lastBytes ? 1000 * (bytes - strip.lastBytes) / dt : 0
      strip.lastTime = now
      strip.lastBytes = bytes
    }
    onLoadFailed: strip.resetRate()
  }
  Timer {
    running: strip.resting && strip.link !== "" && strip.order.includes("speed")
    interval: 1500
    triggeredOnStart: true
    repeat: true
    onTriggered: { counters.reload(); counters.text() }
    onRunningChanged: if (!running) strip.resetRate()
  }

  // The kernel exposes one LED per keyboard. No privileged input access.
  FolderListModel {
    id: leds
    folder: "file:///sys/class/leds"
    nameFilters: ["*::capslock"]
    showFiles: false
    showDirs: true
  }
  FileView {
    id: caps
    path: leds.count && strip.order.includes("caps") ? leds.get(0, "filePath") + "/brightness" : ""
    printErrors: false
    preload: false
  }
  Timer {
    running: strip.resting && caps.path !== ""
    interval: 750
    repeat: true
    triggeredOnStart: true
    onTriggered: caps.reload()
  }

  function label(key) {
    switch (key) {
    case "wifi":
      if (!Networking.wifiEnabled) return "󰤮"
      if (!wifi?.connected) return joining ? "󰤥" : "󰤯"
      const signalLevel = connectedNetwork?.signalStrength ?? 1
      return signalLevel < 0.25 ? "󰤟" : signalLevel < 0.45 ? "󰤢" : signalLevel < 0.6 ? "󰤥" : "󰤨"
    case "speed":
      if (!link || (cfg.statusSpeed === "hover" && !nearby) || (cfg.statusSpeed === "transfer" && rate < 1024)) return ""
      return "↓" + (rate >= 1048576 ? Commons.I18n.formatNumber(rate / 1048576, 1) + " MiB/s"
        : Commons.I18n.formatNumber(Math.round(rate / 1024)) + " KiB/s")
    case "bluetooth": return bluetoothConnected ? "󰂱" : Bluetooth.defaultAdapter?.enabled ? "󰂯" : ""
    case "clock": return Qt.locale(Commons.I18n.formatLocale).toString(clock.date, island.hour24 ? "HH:mm" : "h:mm AP")
    case "alerts": {
      if (!island.notificationsLive) return ""
      const bell = island.doNotDisturb ? "󰂛" : "󰂚"
      return island.unread ? bell + " " + Commons.I18n.formatNumber(island.unread) : bell
    }
    case "volume": return !sink?.audio ? "" : sink.audio.muted ? "󰝟" : sink.audio.volume < 0.5 ? "󰖀" : "󰕾"
    case "caps": return caps.text().trim() === "1" ? "⇪" : ""
    case "battery": return level < 0 ? "" : Commons.I18n.formatNumber(level) + "%"
    }
    return ""
  }

  Repeater {
    model: strip.order
    delegate: Row {
      id: slot
      required property string modelData
      readonly property bool radio: modelData === "bluetooth"
      readonly property string value: strip.label(modelData)
      readonly property bool present: value !== ""
      // A toggle made from the expanded controls should animate on return.
      property bool deferred: false
      onPresentChanged: deferred = radio && present && !strip.resting
      Connections {
        target: strip
        function onRestingChanged() {
          if (strip.resting && slot.deferred) Qt.callLater(() => { slot.deferred = false })
        }
      }
      property real reveal: present && !deferred ? 1 : 0
      Behavior on reveal {
        enabled: slot.radio && strip.motion
        NumberAnimation {
          duration: Style.duration(slot.present ? 240 : 145)
          easing.type: Easing.Bezier
          easing.bezierCurve: slot.present ? [0.22, 0.72, 0.24, 1, 1, 1] : [0.32, 0, 0.62, 1, 1, 1]
        }
      }
      spacing: Style.space(4)
      leftPadding: Style.space(4) * reveal
      rightPadding: Style.space(5) * reveal
      visible: reveal > 0
      // Retain the glyph until the closing motion has finished.
      property string lastGlyph: "󰂯"
      onValueChanged: if (radio && present) lastGlyph = value
      TapHandler {
        gesturePolicy: TapHandler.WithinBounds
        onTapped: {
          strip.chosen()
          const key = slot.modelData
          const panel = ({ wifi: "network", speed: "network", bluetooth: "bluetooth", volume: "audio", battery: "power" })[key]
          if (panel && strip.island.isOnBar("omarchy." + panel))
            Quickshell.execDetached(["omarchy-shell", "shell", "summon", "omarchy." + panel])
          else if (panel === "network") Quickshell.execDetached(["omarchy-menu", "network"])
          else if (key === "clock") strip.island.clockClicked()
          else strip.island.openOn(key === "alerts" ? "notifications" : "home")
        }
      }
      Text {
        id: labelText
        textFormat: Text.PlainText
        text: slot.radio && !slot.present ? slot.lastGlyph : slot.value
        width: implicitWidth * slot.reveal
        horizontalAlignment: Text.AlignHCenter
        opacity: slot.reveal
        transform: Scale {
          origin.x: labelText.width / 2
          origin.y: labelText.height / 2
          // Squeeze horizontally, then settle as the neighbours separate.
          xScale: slot.radio ? 0.28 + 0.72 * labelText.unfold : 1
          yScale: slot.radio ? 1 + 0.16 * Math.sin(Math.PI * slot.reveal) : 1
        }
        property real unfold: slot.present && !slot.deferred ? 1 : 0
        Behavior on unfold {
          enabled: slot.radio && strip.motion
          NumberAnimation {
            duration: Style.duration(slot.present ? 270 : 130)
            easing.type: Easing.Bezier
            easing.bezierCurve: slot.present ? [0.34, 0.04, 0.22, 1.24, 1, 1] : [0.25, 0, 0.68, 1, 1, 1]
          }
        }
        color: slot.modelData === "alerts" && strip.island.doNotDisturb
          ? (strip.cfg.statusSurface === "black" ? "#ffc57a" : Commons.Color.accent) : strip.ink
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }
      Rectangle {
        id: cell
        visible: slot.modelData === "battery"
        anchors.verticalCenter: parent.verticalCenter
        width: Style.space(23)
        height: Style.space(12)
        radius: Style.space(3)
        color: "transparent"
        border.color: strip.ink
        Rectangle {
          anchors.left: parent.right
          anchors.verticalCenter: parent.verticalCenter
          width: Style.space(2); height: Style.space(5); radius: 1
          color: strip.ink
        }
        Rectangle {
          x: 2; y: 2
          height: parent.height - 4
          width: Math.max(0, (parent.width - 4) * strip.level / 100)
          radius: 1
          color: strip.charging ? "#68dca3" : strip.level <= 20 ? Commons.Color.urgent : strip.ink
        }
        Text {
          anchors.centerIn: parent
          visible: strip.charging
          text: "ϟ"
          font.bold: true
          font.pixelSize: Style.space(14)
          color: "#10151a"
          style: Text.Outline
          styleColor: "#68dca3"
        }
      }
      SequentialAnimation on opacity {
        running: strip.motion && ((slot.modelData === "wifi" && strip.joining)
          || (slot.modelData === "battery" && strip.charging))
        loops: Animation.Infinite
        NumberAnimation { to: 0.52; duration: Style.duration(280); easing.type: Easing.InOutSine }
        NumberAnimation { to: 1; duration: Style.duration(280); easing.type: Easing.InOutSine }
        onRunningChanged: if (!running) slot.opacity = 1
      }
    }
  }
}
