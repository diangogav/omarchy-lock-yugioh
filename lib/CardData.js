.pragma library

// Frames that carry no attribute, no combat stats and no pips. The API nulls
// every one of those fields, so they get a synthetic attribute token instead.
var SPELL_FRAMES = { spell: true }
var TRAP_FRAMES = { trap: true }

// XYZ monsters report their Rank in the `level` field and Link monsters report
// their rating in `linkval`. Only the frame can tell them apart.
function pipsFor(raw, frame) {
  if (frame === "link") {
    var linkval = Number(raw.linkval)
    return linkval > 0 ? { label: "Link", value: linkval } : null
  }

  var level = Number(raw.level)
  if (!level || level <= 0) return null

  return { label: frame === "xyz" ? "Rank" : "Level", value: level }
}

function attributeFor(raw, frame) {
  if (raw.attribute) return String(raw.attribute).toUpperCase()
  if (SPELL_FRAMES[frame]) return "SPELL"
  if (TRAP_FRAMES[frame]) return "TRAP"
  return "DARK"
}

// Cards whose ATK or DEF is variable — Slifer, Ra — print "?" on the physical
// card, and the API encodes that as -1. Passing it through would render "ATK -1",
// a value the game has no concept of. Only negatives mean unknown; a real 0 is a
// legitimate stat and is kept.
var UNKNOWN_STAT = "?"

function statOrNull(value) {
  if (value === null || value === undefined) return null
  var num = Number(value)
  if (isNaN(num)) return null
  return num < 0 ? UNKNOWN_STAT : num
}

// Picks one artwork. Cards with alternate arts list several; the first entry is
// the original printing, which is the one people recognise.
function pickImage(raw, variant) {
  if (!raw || !raw.card_images || !raw.card_images.length) return null

  var first = raw.card_images[0]
  if (variant === "cropped") return first.image_url_cropped || first.image_url || null
  if (variant === "small") return first.image_url_small || first.image_url || null
  return first.image_url || null
}

// Flattens a YGOPRODeck card into only what the lock screen draws. Returns null
// for anything unusable so the caller can fall back instead of rendering a
// half-empty card.
function normalizeCard(raw) {
  if (!raw || !raw.id || !raw.name) return null

  var frame = String(raw.frameType || "normal").toLowerCase()

  return {
    id: raw.id,
    name: raw.name,
    frame: frame,
    type: raw.type || "",
    race: raw.race || "",
    // Effect or flavour text, shown in the card's text box.
    desc: raw.desc || "",
    archetype: raw.archetype || "",
    attribute: attributeFor(raw, frame),
    atk: statOrNull(raw.atk),
    def: frame === "link" ? null : statOrNull(raw.def),
    pips: pipsFor(raw, frame),
    imageUrl: pickImage(raw, "full"),
    imageUrlSmall: pickImage(raw, "small"),
    imageUrlCropped: pickImage(raw, "cropped")
  }
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = { normalizeCard: normalizeCard, pickImage: pickImage }
}
