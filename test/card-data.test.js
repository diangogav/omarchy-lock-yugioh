const test = require("node:test")
const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")

const { qmlRequire } = require("./qml-require.js")
const { normalizeCard, pickImage } = qmlRequire("../lib/CardData.js")

function fixture(name) {
  return JSON.parse(fs.readFileSync(path.join(__dirname, "fixtures", name + ".json"), "utf8"))
}

test("normalizes a normal monster with level, atk and def", () => {
  const card = normalizeCard(fixture("monster-normal"))

  assert.equal(card.id, 46986414)
  assert.equal(card.name, "Dark Magician")
  assert.equal(card.frame, "normal")
  assert.equal(card.attribute, "DARK")
  assert.equal(card.race, "Spellcaster")
  assert.equal(card.atk, 2500)
  assert.equal(card.def, 2100)
  assert.deepEqual(card.pips, { label: "Level", value: 7 })
  assert.ok(card.desc.startsWith("Placeholder card text"))
})

// The API reports an XYZ monster's Rank in the `level` field. Rendering that as
// "Level" would be wrong on every XYZ card, so the frame has to decide the label.
test("labels an XYZ monster's level field as Rank", () => {
  const card = normalizeCard(fixture("monster-xyz"))

  assert.equal(card.frame, "xyz")
  assert.equal(card.attribute, "LIGHT")
  assert.deepEqual(card.pips, { label: "Rank", value: 4 })
})

// Link monsters carry `linkval` and a null DEF; `level` is a meaningless 0.
test("reads a Link monster's rating from linkval and keeps DEF absent", () => {
  const card = normalizeCard(fixture("monster-link"))

  assert.equal(card.frame, "link")
  assert.equal(card.atk, 2300)
  assert.equal(card.def, null)
  assert.deepEqual(card.pips, { label: "Link", value: 3 })
})

// Spells and Traps null out attribute/atk/def/level. They still need an
// attribute token so the accent colour lookup never falls through to a default.
test("gives a Spell card a SPELL attribute and no combat stats", () => {
  const card = normalizeCard(fixture("spell"))

  assert.equal(card.frame, "spell")
  assert.equal(card.attribute, "SPELL")
  assert.equal(card.atk, null)
  assert.equal(card.def, null)
  assert.equal(card.pips, null)
})

test("gives a Trap card a TRAP attribute", () => {
  const card = normalizeCard(fixture("trap"))

  assert.equal(card.frame, "trap")
  assert.equal(card.attribute, "TRAP")
  assert.equal(card.pips, null)
})

test("normalizeCard returns null for unusable input", () => {
  assert.equal(normalizeCard(null), null)
  assert.equal(normalizeCard({}), null)
  assert.equal(normalizeCard({ id: 1 }), null)
})

test("pickImage returns the first artwork and prefers the cropped variant", () => {
  const raw = fixture("monster-normal")

  assert.equal(pickImage(raw, "cropped"), "https://images.ygoprodeck.com/images/cards_cropped/46986414.jpg")
  assert.equal(pickImage(raw, "full"), "https://images.ygoprodeck.com/images/cards/46986414.jpg")
})

test("pickImage survives a card with no images", () => {
  assert.equal(pickImage({ id: 1, name: "x" }, "full"), null)
  assert.equal(pickImage({ id: 1, name: "x", card_images: [] }, "full"), null)
})

// The card text is what the lock screen now shows in place of the stat bar, so
// a card that arrives without one must render as empty rather than "undefined".
test("normalizeCard exposes the card text and defaults it to empty", () => {
  const withText = normalizeCard(fixture("spell"))
  assert.ok(withText.desc.length > 0)

  const withoutText = normalizeCard({ id: 1, name: "x", frameType: "normal" })
  assert.equal(withoutText.desc, "")
})

// Slifer and Ra have variable ATK/DEF printed as "?" on the physical card. The
// API encodes that as -1, which would render as "ATK -1" — a number the game
// has no concept of — so it is surfaced as the "?" the card actually shows.
test("renders an unknown ATK/DEF as ? rather than the API's -1", () => {
  const card = normalizeCard(fixture("monster-unknown-stats"))

  assert.equal(card.attribute, "DIVINE")
  assert.equal(card.atk, "?")
  assert.equal(card.def, "?")
})

test("a real zero stat is kept, not mistaken for unknown", () => {
  const card = normalizeCard({ id: 1, name: "x", frameType: "effect", atk: 0, def: 0 })

  assert.equal(card.atk, 0)
  assert.equal(card.def, 0)
})
