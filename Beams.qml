import QtQuick

// Shafts of light rising from the floor of the scene, in the drawn card's
// attribute colour. Gives the screen a horizon — the aura says the card is lit,
// the beams say it is standing somewhere.
//
// Deliberately built from plain gradient rectangles rather than QtQuick.Shapes:
// the Shape curve renderer segfaults the shell on this Qt build, and a lock
// screen is the last place to spend a crash on decoration.
Item {
  id: root

  property color tint: "#8b5cf6"

  // The beams sit on a background painted in this same attribute colour, so
  // the raw accent is invisible against it. Lightening toward white is what
  // makes a shaft of light read as light rather than as more background.
  readonly property color lit: Qt.lighter(tint, 1.7)
  property int count: 7
  property bool active: true
  property real intensity: 1.0

  clip: true
  opacity: intensity

  function hash(n) {
    var x = Math.sin(n * 127.1 + 311.7) * 43758.5453123
    return x - Math.floor(x)
  }



  Repeater {
    model: root.active ? root.count : 0

    delegate: Item {
      id: beam

      // Golden-ratio scatter keeps the beams from landing on a visible grid
      // while staying stable across reloads.
      readonly property real seed: root.hash(index * 3 + 5)
      readonly property real seedB: root.hash(index * 3 + 613)
      readonly property real seedC: root.hash(index * 3 + 1489)

      width: root.width * (0.05 + seedB * 0.09)
      height: root.height * (0.45 + seed * 0.5)

      x: root.width * seed - width / 2
      y: root.height - height

      transformOrigin: Item.Bottom

      // The sway is animated separately from the base angle. Animating
      // `rotation` directly would make each `to:` re-evaluate against the
      // already-animated value, so the beams would drift away instead of
      // swinging around a fixed rest position.
      readonly property real baseRotation: (seedC - 0.5) * 14
      property real sway: 0
      rotation: baseRotation + sway

      // Soft edges by stacking three widths rather than blurring the layer.
      //
      // A `layer.effect: MultiEffect` was tried first and coincided with a
      // shell segfault, but that crash turned out to be intermittent and tied
      // to hot-reloading a changed plugin, not to this element — eight restarts
      // without a file change produced none. Stacking is kept because it needs
      // no offscreen render target for a purely decorative layer, not because
      // the blur was proven guilty.
      Repeater {
        model: 3
        delegate: Rectangle {
          readonly property real step: index / 2          // 0, 0.5, 1
          anchors.horizontalCenter: parent.horizontalCenter
          anchors.bottom: parent.bottom
          width: parent.width * (1.0 - step * 0.62)
          height: parent.height
          gradient: Gradient {
            // Transparent at the top so the beam dissolves into the scene
            // instead of ending on a line.
            GradientStop { position: 0.00; color: "transparent" }
            GradientStop { position: 0.55; color: Qt.rgba(root.lit.r, root.lit.g, root.lit.b, 0.022) }
            GradientStop { position: 1.00; color: Qt.rgba(root.lit.r, root.lit.g, root.lit.b, 0.055) }
          }
        }
      }

      // Each beam breathes on its own period, so the field never pulses in
      // unison — that would read as a single flashing layer.
      SequentialAnimation on opacity {
        running: root.active
        loops: Animation.Infinite
        PauseAnimation { duration: Math.round(beam.seedB * 3000) }
        NumberAnimation { to: 1.0; duration: 3400 + beam.seed * 2600; easing.type: Easing.InOutSine }
        NumberAnimation { to: 0.35; duration: 3400 + beam.seedC * 2600; easing.type: Easing.InOutSine }
      }

      SequentialAnimation on sway {
        running: root.active
        loops: Animation.Infinite
        NumberAnimation { to: 3; duration: 7000 + beam.seed * 4000; easing.type: Easing.InOutSine }
        NumberAnimation { to: -3; duration: 7000 + beam.seedB * 4000; easing.type: Easing.InOutSine }
      }
    }
  }
}
