.pragma library

// Attribute identity for the lock screen: the accent drives borders and text,
// the glow drives the card halo, and the effect names the Ambient.qml primitive
// that plays behind the card. Colours follow the printed card frames rather
// than the anime palette, so a DARK monster reads as DARK at a glance.
var ATTRIBUTES = {
  DARK:   { accent: "#8b5cf6", glow: "#4c1d95", effect: "embers" },
  LIGHT:  { accent: "#fbbf24", glow: "#fef3c7", effect: "rays" },
  FIRE:   { accent: "#f97316", glow: "#7c2d12", effect: "flames" },
  WATER:  { accent: "#38bdf8", glow: "#0c4a6e", effect: "bubbles" },
  EARTH:  { accent: "#a16207", glow: "#451a03", effect: "dust" },
  WIND:   { accent: "#34d399", glow: "#064e3b", effect: "gusts" },
  DIVINE: { accent: "#eab308", glow: "#713f12", effect: "aureole" },
  SPELL:  { accent: "#1d9e74", glow: "#064e3b", effect: "sigils" },
  TRAP:   { accent: "#bc5a84", glow: "#701a45", effect: "shards" }
}

var FALLBACK_ATTRIBUTE = "DARK"

// A lock screen that throws is a lock screen the user cannot get past, so an
// unknown attribute degrades to DARK instead of returning undefined.
function attributeTheme(name) {
  if (!name) return ATTRIBUTES[FALLBACK_ATTRIBUTE]
  var key = String(name).toUpperCase()
  return ATTRIBUTES[key] || ATTRIBUTES[FALLBACK_ATTRIBUTE]
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = { ATTRIBUTES: ATTRIBUTES, attributeTheme: attributeTheme }
}
