const test = require("node:test")
const assert = require("node:assert/strict")

const { qmlRequire } = require("./qml-require.js")
const { tiltFor, glareOffset, sheenOpacity, clamp } = qmlRequire("../lib/Holo.js")

const W = 300
const H = 437
const MAX = 12

test("clamp bounds a value to the given range", () => {
  assert.equal(clamp(5, 0, 10), 5)
  assert.equal(clamp(-3, 0, 10), 0)
  assert.equal(clamp(99, 0, 10), 10)
})

test("a pointer at the centre produces no tilt", () => {
  const t = tiltFor(W / 2, H / 2, W, H, MAX)

  assert.equal(t.rotX, 0)
  assert.equal(t.rotY, 0)
})

// Horizontal pointer movement spins the card around its vertical axis.
test("a pointer at the right edge tilts fully around the Y axis", () => {
  const t = tiltFor(W, H / 2, W, H, MAX)

  assert.equal(t.rotY, MAX)
  assert.equal(t.rotX, 0)
})

test("a pointer at the left edge tilts the opposite way", () => {
  const t = tiltFor(0, H / 2, W, H, MAX)

  assert.equal(t.rotY, -MAX)
})

// Pushing the pointer up should tip the top of the card away from the viewer,
// which is a negative X rotation — the inverse of the raw coordinate delta.
test("vertical pointer movement inverts into the X axis", () => {
  const top = tiltFor(W / 2, 0, W, H, MAX)
  const bottom = tiltFor(W / 2, H, W, H, MAX)

  assert.equal(top.rotX, MAX)
  assert.equal(bottom.rotX, -MAX)
})

test("a pointer beyond the card clamps to the maximum tilt", () => {
  const t = tiltFor(W * 5, -H * 5, W, H, MAX)

  assert.equal(t.rotY, MAX)
  assert.equal(t.rotX, MAX)
})

test("degenerate geometry never produces NaN", () => {
  const t = tiltFor(10, 10, 0, 0, MAX)

  assert.equal(t.rotX, 0)
  assert.equal(t.rotY, 0)
})

test("glare tracks the horizontal tilt across a 0..1 sweep", () => {
  assert.equal(glareOffset(0, -MAX, MAX), 0)
  assert.equal(glareOffset(0, 0, MAX), 0.5)
  assert.equal(glareOffset(0, MAX, MAX), 1)
})

test("glare offset stays inside 0..1 for out-of-range tilt", () => {
  assert.equal(glareOffset(0, MAX * 4, MAX), 1)
  assert.equal(glareOffset(0, -MAX * 4, MAX), 0)
})

// The rainbow sheen is what sells the foil, so it has to be absent when the
// card sits flat and strongest at the extremes of the tilt.
test("sheen is invisible at rest and peaks at full tilt", () => {
  assert.equal(sheenOpacity(0, 0, MAX), 0)
  assert.equal(sheenOpacity(MAX, MAX, MAX), 1)
})

test("sheen grows with tilt magnitude regardless of direction", () => {
  const right = sheenOpacity(0, MAX / 2, MAX)
  const left = sheenOpacity(0, -MAX / 2, MAX)

  assert.equal(right, left)
  assert.ok(right > 0 && right < 1)
})

test("sheen never exceeds one when tilt overshoots", () => {
  assert.equal(sheenOpacity(MAX * 3, MAX * 3, MAX), 1)
})
