const test = require("node:test")
const assert = require("node:assert/strict")

const { qmlRequire } = require("./qml-require.js")
const { ATTRIBUTES, attributeTheme } = qmlRequire("../lib/Attributes.js")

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
