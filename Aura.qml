import QtQuick
import QtQuick.Shapes

// The attribute's light, emanating from the card rather than tinting the whole
// screen evenly. A flat wash reads as a colour filter laid over the scene; a
// radial falloff reads as the card lighting the room, which is the point.
//
// Two passes: the aura brightens the middle, the vignette darkens the corners.
// Together they pull the eye to the card instead of spreading it across 1920px
// of uniform colour.
Item {
  id: root

  property color tint: "#4c1d95"
  property real intensity: 1.0
  property bool active: true

  // The card does not sit dead centre — the stack below it pushes the artwork
  // up — so the light source is placed on the card, not on the screen.
  property real focusX: 0.5
  property real focusY: 0.36

  readonly property real cx: width * focusX
  readonly property real cy: height * focusY

  // Breathes so the light never looks like a static PNG. Slow enough that it
  // registers as atmosphere rather than as an animation asking to be watched.
  property real breath: 1.0

  SequentialAnimation on breath {
    running: root.active
    loops: Animation.Infinite
    NumberAnimation { to: 1.12; duration: 5200; easing.type: Easing.InOutSine }
    NumberAnimation { to: 1.0; duration: 5200; easing.type: Easing.InOutSine }
  }

  // ---- Aura ------------------------------------------------------------
  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer
    opacity: root.intensity

    ShapePath {
      strokeWidth: -1
      fillGradient: RadialGradient {
        centerX: root.cx
        centerY: root.cy
        centerRadius: Math.max(root.width, root.height) * 0.62 * root.breath
        focalX: centerX
        focalY: centerY

        // Hot core, a wide mid-falloff that carries most of the colour, then
        // out to nothing. The mid stop is what stops it looking like a
        // spotlight with a hard edge.
        GradientStop { position: 0.00; color: Qt.rgba(root.tint.r, root.tint.g, root.tint.b, 0.85) }
        GradientStop { position: 0.28; color: Qt.rgba(root.tint.r, root.tint.g, root.tint.b, 0.55) }
        GradientStop { position: 0.62; color: Qt.rgba(root.tint.r, root.tint.g, root.tint.b, 0.22) }
        GradientStop { position: 1.00; color: Qt.rgba(root.tint.r, root.tint.g, root.tint.b, 0.0) }
      }

      startX: 0; startY: 0
      PathLine { x: root.width; y: 0 }
      PathLine { x: root.width; y: root.height }
      PathLine { x: 0; y: root.height }
      PathLine { x: 0; y: 0 }
    }
  }

  // ---- Vignette --------------------------------------------------------
  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeWidth: -1
      fillGradient: RadialGradient {
        centerX: root.cx
        centerY: root.cy
        centerRadius: Math.max(root.width, root.height) * 0.75
        focalX: centerX
        focalY: centerY

        GradientStop { position: 0.00; color: "transparent" }
        GradientStop { position: 0.55; color: Qt.rgba(0, 0, 0, 0.18) }
        GradientStop { position: 1.00; color: Qt.rgba(0, 0, 0, 0.72) }
      }

      startX: 0; startY: 0
      PathLine { x: root.width; y: 0 }
      PathLine { x: root.width; y: root.height }
      PathLine { x: 0; y: root.height }
      PathLine { x: 0; y: 0 }
    }
  }
}
