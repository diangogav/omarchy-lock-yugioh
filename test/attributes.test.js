const test = require("node:test")
const assert = require("node:assert/strict")

const { qmlRequire } = require("./qml-require.js")
const { ATTRIBUTES, attributeTheme, lifePoints } = qmlRequire("../lib/Attributes.js")

const HEX = /^#[0-9a-fA-F]{6}$/

test("covers every Yu-Gi-Oh attribute plus the Spell and Trap tokens", () => {
  assert.deepEqual(
    Object.keys(ATTRIBUTES).sort(),
    ["DARK", "DIVINE", "EARTH", "FIRE", "LIGHT", "SPELL", "TRAP", "WATER", "WIND"]
  )
})

test("every attribute defines a valid accent, glow and ambient effect", () => {
  for (const [name, theme] of Object.entries(ATTRIBUTES)) {
    assert.match(theme.accent, HEX, name + " accent must be a hex colour")
    assert.match(theme.glow, HEX, name + " glow must be a hex colour")
    assert.equal(typeof theme.effect, "string", name + " must name an ambient effect")
    assert.ok(theme.effect.length > 0, name + " effect must not be empty")
  }
})

test("attributeTheme is case insensitive", () => {
  assert.deepEqual(attributeTheme("dark"), ATTRIBUTES.DARK)
  assert.deepEqual(attributeTheme("DARK"), ATTRIBUTES.DARK)
})

// An unknown or missing attribute must still render a card, never crash the
// lock screen — a lock that fails to draw is a lock the user cannot get past.
test("attributeTheme falls back to DARK for unknown input", () => {
  assert.deepEqual(attributeTheme("BANANA"), ATTRIBUTES.DARK)
  assert.deepEqual(attributeTheme(null), ATTRIBUTES.DARK)
  assert.deepEqual(attributeTheme(undefined), ATTRIBUTES.DARK)
})

test("maps battery percentage onto an 8000 life point scale", () => {
  assert.equal(lifePoints(100), 8000)
  assert.equal(lifePoints(50), 4000)
  assert.equal(lifePoints(0), 0)
})

test("life points clamp to the 0-8000 range and round to whole points", () => {
  assert.equal(lifePoints(150), 8000)
  assert.equal(lifePoints(-20), 0)
  assert.equal(lifePoints(33.333), 2667)
  assert.equal(lifePoints(null), 8000)
})

// Every glow is painted as a full-screen wash behind the card. A pale glow
// turns that wash into washed-out mud instead of atmosphere — LIGHT shipped at
// luminance 0.893 while every other attribute sat near 0.05, and every LIGHT
// card looked flat because of it. The wash must stay dark; the accent is what
// carries the attribute's brightness.
function relativeLuminance(hex) {
  const channel = (c) => (c <= 0.03928 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4))
  const [r, g, b] = [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255)
  return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b)
}

test("every glow is dark enough to work as a full-screen wash", () => {
  for (const [name, theme] of Object.entries(ATTRIBUTES)) {
    const lum = relativeLuminance(theme.glow)
    assert.ok(lum < 0.25, `${name} glow ${theme.glow} has luminance ${lum.toFixed(3)}; a wash must stay dark`)
  }
})

test("every accent is brighter than the glow it sits against", () => {
  for (const [name, theme] of Object.entries(ATTRIBUTES)) {
    assert.ok(
      relativeLuminance(theme.accent) > relativeLuminance(theme.glow),
      `${name} accent must read against its own wash`
    )
  }
})
