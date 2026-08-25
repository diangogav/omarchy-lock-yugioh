.pragma library

function clamp(value, low, high) {
  if (value < low) return low
  if (value > high) return high
  return value
}

// Maps a pointer position over the card to a pair of rotation angles.
//
// The Y angle follows the pointer horizontally, so the card turns to face it.
// The X angle is inverted: pushing the pointer up should tip the card's top
// edge away from the viewer, which is the opposite sign of the raw delta.
function tiltFor(pointerX, pointerY, width, height, maxDegrees) {
  // A card that has not been laid out yet has no centre to rotate about, and
  // dividing by its zero size would poison every downstream binding with NaN.
  if (!width || !height) return { rotX: 0, rotY: 0 }

  var normX = clamp((pointerX - width / 2) / (width / 2), -1, 1)
  var normY = clamp((pointerY - height / 2) / (height / 2), -1, 1)

  // Adding zero collapses -0 into 0. Harmless for the rotation itself, but it
  // keeps a signed zero from leaking into comparisons further out.
  return {
    rotX: -normY * maxDegrees + 0,
    rotY: normX * maxDegrees + 0
  }
}

// Position of the glare band along the card, 0 (left) to 1 (right). The band
// slides opposite to nothing in particular — it simply follows the horizontal
// tilt, which is what a real light source reflecting off a sleeve does.
function glareOffset(rotX, rotY, maxDegrees) {
  if (!maxDegrees) return 0.5
  return clamp((rotY / maxDegrees + 1) / 2, 0, 1)
}

// Strength of the rainbow foil, from flat (invisible) to fully tilted. Uses the
// larger of the two axes so a purely vertical tilt lights up just as much as a
// horizontal one.
function sheenOpacity(rotX, rotY, maxDegrees) {
  if (!maxDegrees) return 0

  var magnitude = Math.max(Math.abs(rotX), Math.abs(rotY)) / maxDegrees
  return clamp(magnitude, 0, 1)
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = {
    clamp: clamp,
    tiltFor: tiltFor,
    glareOffset: glareOffset,
    sheenOpacity: sheenOpacity
  }
}
