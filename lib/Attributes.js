.pragma library

// Attribute identity for the lock screen: the accent drives borders and text,
// the glow drives the card halo, and the effect names the Ambient.qml primitive
// that plays behind the card. Colours follow the printed card frames rather
// than the anime palette, so a DARK monster reads as DARK at a glance.
var ATTRIBUTES = {
  DARK:   { accent: "#8b5cf6", glow: "#4c1d95", effect: "embers" },
  // A deep gold rather than the pale cream this shipped with: the glow is a
  // full-screen wash, and a bright one only greys the scene out.
  LIGHT:  { accent: "#fde68a", glow: "#4a3410", effect: "rays" },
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

var MAX_LIFE_POINTS = 8000

// Battery percentage rendered as duel Life Points. A missing reading means a
// desktop with no battery, which reads as an untouched 8000 LP rather than 0.
function lifePoints(batteryPercent) {
  if (batteryPercent === null || batteryPercent === undefined) return MAX_LIFE_POINTS
  var pct = Number(batteryPercent)
  if (isNaN(pct)) return MAX_LIFE_POINTS
  if (pct < 0) pct = 0
  if (pct > 100) pct = 100
  return Math.round((pct / 100) * MAX_LIFE_POINTS)
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = { ATTRIBUTES: ATTRIBUTES, attributeTheme: attributeTheme, lifePoints: lifePoints, MAX_LIFE_POINTS: MAX_LIFE_POINTS }
}
