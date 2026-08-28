import QtQuick

// A scattered field of small lights in the drawn card's attribute colour.
//
// This started as a particle stream: every mote spawned off one screen edge
// and crossed to the other. That model kept producing distribution bugs —
// points bunching at the edge they entered from, then parking in a visible row
// at the edge they left by — because position and timing were both driven off
// one travelling timeline. Fixed scattered positions with independent twinkles
// cannot bunch: where a light sits and when it brightens are unrelated.
Item {
  id: root

  property string effect: "embers"
  property color tint: "#8b5cf6"
  property int density: 110
  property bool active: true

  // A point in the same colour as the wash behind it is invisible, so the
  // light is lifted toward white rather than drawn in the raw accent.
  readonly property color lit: Qt.lighter(tint, 1.75)

  readonly property var effects: ({
    // size: point radius in px, alpha: peak opacity, period: twinkle cycle in
    // ms, drift: how far a point wanders from where it sits.
    "embers":  { size: 2.2, alpha: 0.55, period: 4200, drift: 9 },
    "rays":    { size: 1.8, alpha: 0.45, period: 6000, drift: 4 },
    "flames":  { size: 2.4, alpha: 0.60, period: 3200, drift: 12 },
    "bubbles": { size: 2.6, alpha: 0.42, period: 5200, drift: 10 },
    "dust":    { size: 1.6, alpha: 0.35, period: 6800, drift: 7 },
    "gusts":   { size: 2.0, alpha: 0.42, period: 3800, drift: 16 },
    "aureole": { size: 2.4, alpha: 0.58, period: 4800, drift: 5 },
    "sigils":  { size: 2.0, alpha: 0.48, period: 5600, drift: 6 },
    "shards":  { size: 2.0, alpha: 0.50, period: 3600, drift: 8 }
  })

  readonly property var spec: effects[effect] || effects["embers"]

  // Cheap integer hash to [0,1). Different salts give streams with no visible
  // relationship, which is what keeps the scatter from forming lines.
  function hash(n) {
    var x = Math.sin(n * 127.1 + 311.7) * 43758.5453123
    return x - Math.floor(x)
  }

  clip: true

  Repeater {
    model: root.active ? root.density : 0

    delegate: Rectangle {
      id: point

      readonly property real hx: root.hash(index * 4 + 11)
      readonly property real hy: root.hash(index * 4 + 401)
      readonly property real hSize: root.hash(index * 4 + 1301)
      readonly property real hPhase: root.hash(index * 4 + 2803)
      readonly property real restY: hy * root.height

      width: Math.max(1, root.spec.size * (0.55 + hSize * 0.9))
      height: width
      radius: width / 2
      color: root.lit

      // `y` stays a binding. Animating it directly would overwrite that
      // binding with whatever restY happened to be when the animation started
      // — and it starts during layout, while root.height is still 0, which
      // pinned every point to the top edge. The drift is a separate offset.
      property real driftY: 0

      x: hx * root.width
      y: restY + driftY

      // Starts dark and comes up on its own phase, so the field never pulses
      // in unison the way a shared timeline would make it.
      opacity: 0

      SequentialAnimation {
        running: root.active
        loops: Animation.Infinite

        PauseAnimation { duration: Math.round(point.hPhase * root.spec.period) }

        NumberAnimation {
          target: point; property: "opacity"
          to: root.spec.alpha * (0.45 + point.hSize * 0.55)
          duration: root.spec.period * 0.45
          easing.type: Easing.InOutSine
        }
        NumberAnimation {
          target: point; property: "opacity"
          to: 0
          duration: root.spec.period * 0.55
          easing.type: Easing.InOutSine
        }
      }

      // A barely-there wander. Enough that the field is not a static texture,
      // small enough that no single point reads as moving.
      SequentialAnimation {
        running: root.active
        loops: Animation.Infinite

        NumberAnimation {
          target: point; property: "driftY"
          to: -root.spec.drift
          duration: root.spec.period * (1.6 + point.hx)
          easing.type: Easing.InOutSine
        }
        NumberAnimation {
          target: point; property: "driftY"
          to: root.spec.drift
          duration: root.spec.period * (1.6 + point.hy)
          easing.type: Easing.InOutSine
        }
      }
    }
  }
}
