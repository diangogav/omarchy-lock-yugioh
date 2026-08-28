import QtQuick

// Attribute-driven backdrop. One parameterised mote field rather than nine
// bespoke effects: the attributes differ in motion, size and direction, not in
// kind, so a single primitive with a tuning table stays far easier to extend
// than nine near-copies. Add a row to EFFECTS to add an attribute.
Item {
  id: root

  property string effect: "embers"
  property color tint: "#8b5cf6"

  // Same reason as Beams: a 3px mote in the background's own colour is
  // invisible. Motes read as sparks only when they are brighter than what
  // they drift across.
  readonly property color lit: Qt.lighter(tint, 1.75)
  property int density: 28
  property bool active: true

  readonly property var effects: ({
    // rise: vertical drift (negative rises), sway: horizontal wander,
    // size: mote radius, life: travel duration in ms, alpha: peak opacity.
    //
    // All round: these read as scattered points of light, not as shards or
    // streaks. The attributes differ in how they move, not in what they are.
    "embers":  { rise: -1.0, sway: 0.35, size: 3,  life: 9000,  alpha: 0.50, round: true },
    "rays":    { rise: -0.3, sway: 0.10, size: 3,  life: 14000, alpha: 0.42, round: true },
    "flames":  { rise: -1.6, sway: 0.55, size: 3,  life: 6500,  alpha: 0.55, round: true },
    "bubbles": { rise: -0.8, sway: 0.45, size: 4,  life: 11000, alpha: 0.40, round: true },
    "dust":    { rise:  0.4, sway: 0.30, size: 2,  life: 13000, alpha: 0.35, round: true },
    "gusts":   { rise: -0.2, sway: 1.00, size: 3,  life: 7500,  alpha: 0.40, round: true },
    "aureole": { rise: -0.5, sway: 0.20, size: 3,  life: 10000, alpha: 0.50, round: true },
    "sigils":  { rise: -0.6, sway: 0.25, size: 3,  life: 12000, alpha: 0.45, round: true },
    "shards":  { rise:  1.2, sway: 0.20, size: 3,  life: 8000,  alpha: 0.48, round: true }
  })

  readonly property var spec: effects[effect] || effects["embers"]

  // Cheap integer hash to [0,1). Any two different salts give streams with no
  // visible relationship to each other.
  function hash(n) {
    var x = Math.sin(n * 127.1 + 311.7) * 43758.5453123
    return x - Math.floor(x)
  }

  clip: true

  Repeater {
    model: root.active ? root.density : 0

    delegate: Rectangle {
      id: mote

      // Deterministic per-index scatter, still stable across reloads.
      //
      // These were golden-ratio multiples of index: 0.618 and 0.382. Because
      // those sum to 1, seedB was almost exactly 1 - seed, so a mote's start
      // position and its animation phase moved together and the whole field
      // rendered as one diagonal line of dots. Independent integer hashes give
      // genuinely uncorrelated streams.
      readonly property real seed: hash(index * 2 + 1)
      readonly property real seedB: hash(index * 2 + 977)
      readonly property real drift: root.spec.sway * root.width * 0.25

      // One timeline for travel and fade. These used to differ — y ran for
      // life * (0.7..1.3) while the fade always ran for exactly life — so a
      // mote that finished crossing early sat parked and still visible against
      // the screen edge until its fade caught up.
      readonly property int travel: Math.round(root.spec.life * (0.7 + seed * 0.6))

      width: root.spec.size * (0.5 + seedB * 0.8)
      height: root.spec.round ? width : width * 2.4
      radius: root.spec.round ? width / 2 : 1
      color: root.lit
      opacity: 0

      x: seed * root.width
      y: root.spec.rise < 0 ? root.height + height : -height

      SequentialAnimation {
        running: root.active
        loops: Animation.Infinite

        PauseAnimation { duration: Math.round(mote.seedB * root.spec.life) }

        ParallelAnimation {
          NumberAnimation {
            target: mote
            property: "y"
            from: root.spec.rise < 0 ? root.height + mote.height : -mote.height
            to: root.spec.rise < 0 ? -mote.height : root.height + mote.height
            duration: mote.travel
            easing.type: Easing.Linear
          }

          SequentialAnimation {
            NumberAnimation {
              target: mote
              property: "x"
              to: mote.x + mote.drift
              duration: mote.travel * 0.5
              easing.type: Easing.InOutSine
            }
            NumberAnimation {
              target: mote
              property: "x"
              to: mote.x - mote.drift
              duration: mote.travel * 0.5
              easing.type: Easing.InOutSine
            }
          }

          // Fades in and back out so motes never pop at the screen edge.
          SequentialAnimation {
            NumberAnimation { target: mote; property: "opacity"; to: root.spec.alpha; duration: mote.travel * 0.25 }
            PauseAnimation { duration: mote.travel * 0.5 }
            NumberAnimation { target: mote; property: "opacity"; to: 0; duration: mote.travel * 0.25 }
          }
        }
      }
    }
  }
}
