import QtQuick

import "lib/Attributes.js" as Attributes

// Battery charge drawn as duel Life Points. The bar drains right-to-left like
// a real life-point counter, and the numeric readout is what a player actually
// looks at, so it gets the emphasis rather than the bar.
Item {
  id: root

  property real batteryPercent: 100
  property color accent: "#8b5cf6"
  property int fontSize: 18

  readonly property int points: Attributes.lifePoints(batteryPercent)
  readonly property real fraction: points / Attributes.MAX_LIFE_POINTS

  // Below a quarter the duel is nearly lost and so is the battery; the colour
  // shift is the warning, since the lock screen has no room for a toast.
  readonly property color barColor: fraction <= 0.25 ? "#ef4444" : accent

  implicitHeight: label.implicitHeight + track.height + 6

  Text {
    id: label
    anchors.left: parent.left
    anchors.right: parent.right
    text: "LP  " + root.points
    color: root.barColor
    font.pixelSize: root.fontSize
    font.letterSpacing: 2
    font.bold: true
    horizontalAlignment: Text.AlignHCenter

    Behavior on color { ColorAnimation { duration: 400 } }
  }

  Rectangle {
    id: track
    anchors.top: label.bottom
    anchors.topMargin: 6
    anchors.left: parent.left
    anchors.right: parent.right
    height: 6
    radius: 3
    color: Qt.rgba(1, 1, 1, 0.12)

    Rectangle {
      id: fill
      anchors.left: parent.left
      anchors.top: parent.top
      anchors.bottom: parent.bottom
      width: parent.width * root.fraction
      radius: parent.radius
      color: root.barColor

      Behavior on width { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
      Behavior on color { ColorAnimation { duration: 400 } }
    }
  }
}
