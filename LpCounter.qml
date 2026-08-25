import QtQuick
import qs.Commons

import "lib/Attributes.js" as Attributes

// Battery charge as a duel life-point readout. Deliberately a single line
// rather than the bar it replaced: the card text is the thing worth reading
// here, and a full-width gauge competed with it for attention.
//
// The thin rule underneath still drains, so a low battery is visible at a
// glance without the counter having to shout.
Row {
  id: root

  property real batteryPercent: 100
  property color accent: "#8b5cf6"
  property bool charging: false

  readonly property int points: Attributes.lifePoints(batteryPercent)
  readonly property real fraction: points / Attributes.MAX_LIFE_POINTS

  // A quarter of the duel left is also a battery worth acting on.
  readonly property bool critical: fraction <= 0.25
  readonly property color tone: critical ? "#ef4444" : accent

  spacing: 8

  Text {
    anchors.verticalCenter: parent.verticalCenter
    text: "LP"
    color: root.tone
    opacity: 0.7
    font.family: Style.font.family
    font.pixelSize: 12
    font.letterSpacing: 2
    font.bold: true

    Behavior on color { ColorAnimation { duration: 400 } }
  }

  Column {
    anchors.verticalCenter: parent.verticalCenter
    spacing: 3

    Text {
      id: value
      text: root.points + (root.charging ? "  ⚡" : "")
      color: root.tone
      font.family: Style.font.family
      font.pixelSize: 14
      font.letterSpacing: 1
      font.bold: true

      Behavior on color { ColorAnimation { duration: 400 } }
    }

    Rectangle {
      width: value.width
      height: 2
      radius: 1
      color: Qt.rgba(1, 1, 1, 0.15)

      Rectangle {
        width: parent.width * root.fraction
        height: parent.height
        radius: parent.radius
        color: root.tone

        Behavior on width { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 400 } }
      }
    }
  }
}
