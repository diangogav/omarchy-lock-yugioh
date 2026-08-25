import QtQuick
import QtQuick.Effects

import "lib/Holo.js" as Holo

// The card as a physical object: it turns to follow the pointer, catches a
// band of light across its face, and throws a rainbow foil sheen that only
// appears once it is off-axis.
//
// With no pointer it drifts on its own, because a lock screen is usually
// looked at before it is touched.
Item {
  id: root

  property url artSource: ""
  property color accent: "#8b5cf6"
  property string cardName: ""
  property bool interactive: true

  // Beyond about fifteen degrees the foreshortening starts to read as a glitch
  // rather than a tilt, and the art becomes hard to look at.
  property real maxTilt: 12
  property real perspective: 1400

  signal pointerMoved()

  readonly property bool artReady: art.status === Image.Ready

  property real pointerX: width / 2
  property real pointerY: height / 2
  property bool pointerInside: false

  // Idle drift, used whenever the pointer is not over the card. Two axes at
  // different periods so the motion never settles into an obvious loop.
  property real idlePhase: 0

  readonly property real idleRotY: Math.sin(idlePhase * 2 * Math.PI) * (maxTilt * 0.45)
  readonly property real idleRotX: Math.cos(idlePhase * 2 * Math.PI * 0.63) * (maxTilt * 0.28)

  readonly property var pointerTilt: Holo.tiltFor(pointerX, pointerY, width, height, maxTilt)

  readonly property real targetRotX: pointerInside ? pointerTilt.rotX : idleRotX
  readonly property real targetRotY: pointerInside ? pointerTilt.rotY : idleRotY

  // Smoothed rather than bound directly, so the card leans into a new pointer
  // position instead of snapping to it.
  property real rotX: 0
  property real rotY: 0

  Behavior on rotX { NumberAnimation { duration: 220; easing.type: Easing.OutQuad } }
  Behavior on rotY { NumberAnimation { duration: 220; easing.type: Easing.OutQuad } }

  onTargetRotXChanged: rotX = targetRotX
  onTargetRotYChanged: rotY = targetRotY

  NumberAnimation on idlePhase {
    running: root.interactive
    from: 0
    to: 1
    duration: 9000
    loops: Animation.Infinite
  }

  HoverHandler {
    id: hover
    enabled: root.interactive
    onPointChanged: {
      root.pointerX = point.position.x
      root.pointerY = point.position.y
      root.pointerMoved()
    }
    onHoveredChanged: root.pointerInside = hovered
  }

  Item {
    id: stage
    anchors.fill: parent

    transform: Matrix4x4 {
      matrix: {
        var w = root.width
        var h = root.height
        var m = Qt.matrix4x4()
        if (!w || !h) return m

        m.translate(Qt.vector3d(w / 2, h / 2, 0))

        // Row-major: setting m43 to -1/distance is what turns an affine
        // rotation into an actual perspective projection. Without it the card
        // just squashes horizontally and reads as flat.
        m = m.times(Qt.matrix4x4(
          1, 0, 0, 0,
          0, 1, 0, 0,
          0, 0, 1, 0,
          0, 0, -1 / root.perspective, 1
        ))

        m.rotate(root.rotX, Qt.vector3d(1, 0, 0))
        m.rotate(root.rotY, Qt.vector3d(0, 1, 0))
        m.translate(Qt.vector3d(-w / 2, -h / 2, 0))
        return m
      }
    }

    Rectangle {
      id: frame
      anchors.fill: parent
      radius: 10
      color: "#0b0b10"
      border.width: 2
      border.color: root.accent
      clip: true

      Image {
        id: art
        anchors.fill: parent
        anchors.margins: 2
        source: root.artSource
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        sourceSize.width: root.width * 2
        visible: status === Image.Ready
      }

      // Art that failed to decode still names its card rather than showing a
      // hole where the illustration should be.
      Text {
        anchors.centerIn: parent
        width: parent.width - 32
        visible: !root.artReady
        text: root.cardName
        color: root.accent
        font.pixelSize: 20
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
      }

      // ---- Rainbow foil -------------------------------------------------
      // Sits under the glare so the white band reads as light on top of the
      // foil rather than beside it. Invisible until the card leaves flat.
      Rectangle {
        id: sheen
        width: parent.width * 2.4
        height: parent.height * 2.4
        anchors.centerIn: parent
        rotation: 24
        visible: root.artReady
        opacity: Holo.sheenOpacity(root.rotX, root.rotY, root.maxTilt) * 0.38

        transform: Translate {
          x: (Holo.glareOffset(root.rotX, root.rotY, root.maxTilt) - 0.5) * frame.width * 1.1
        }

        gradient: Gradient {
          orientation: Gradient.Horizontal
          GradientStop { position: 0.00; color: "transparent" }
          GradientStop { position: 0.18; color: "#ff4d4d" }
          GradientStop { position: 0.34; color: "#ffd24d" }
          GradientStop { position: 0.50; color: "#4dff88" }
          GradientStop { position: 0.66; color: "#4dd2ff" }
          GradientStop { position: 0.82; color: "#b84dff" }
          GradientStop { position: 1.00; color: "transparent" }
        }
      }

      // ---- Specular glare ------------------------------------------------
      Rectangle {
        id: glare
        width: parent.width * 0.55
        height: parent.height * 2.4
        anchors.verticalCenter: parent.verticalCenter
        rotation: 24
        visible: root.artReady

        x: Holo.glareOffset(root.rotX, root.rotY, root.maxTilt) * (frame.width + width) - width

        gradient: Gradient {
          orientation: Gradient.Horizontal
          GradientStop { position: 0.0; color: "transparent" }
          GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0.30) }
          GradientStop { position: 1.0; color: "transparent" }
        }
      }
    }
  }

  // Halo picks up the attribute colour and strengthens as the card turns, so
  // the tilt reads even at the edge of peripheral vision.
  MultiEffect {
    anchors.fill: stage
    source: stage
    shadowEnabled: true
    shadowColor: root.accent
    shadowBlur: 1.0
    shadowOpacity: 0.35 + Holo.sheenOpacity(root.rotX, root.rotY, root.maxTilt) * 0.35
    autoPaddingEnabled: true
  }
}
