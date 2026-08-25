import QtQuick
import Quickshell
import Quickshell.Io

import "lib/CardData.js" as CardData

// Owns the local card pool. Everything it reads was placed on disk by
// bin/ygo-lock-fetch; this never touches the network, because a lock screen
// that waits on an HTTP request is a lock screen that hangs when the wifi is
// down and the user is trying to get back in.
Item {
  id: root

  readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/omarchy-lock-yugioh"
  readonly property string cardsPath: cacheDir + "/cards.json"

  property var pool: []
  property var currentCard: null
  property bool poolLoaded: false
  property string loadError: ""

  readonly property bool ready: currentCard !== null

  // Drawn once per lock rather than continuously, so the card stays put while
  // the user is typing instead of shuffling under them.
  function drawCard() {
    if (!pool || pool.length === 0) {
      currentCard = null
      return
    }

    var raw = pool[Math.floor(Math.random() * pool.length)]
    var normalized = CardData.normalizeCard(raw)

    // A malformed entry must not blank the lock screen; keep the previous card.
    if (normalized) {
      normalized.imageLocal = raw.image_local || normalized.imageUrl
      currentCard = normalized
    }
  }

  function reload() {
    cardsFile.reload()
  }

  FileView {
    id: cardsFile
    path: root.cardsPath
    watchChanges: true
    printErrors: false

    onLoaded: {
      var parsed = []
      try {
        parsed = JSON.parse(text())
      } catch (e) {
        root.loadError = "cards.json is not valid JSON"
        root.poolLoaded = false
        return
      }

      if (!Array.isArray(parsed) || parsed.length === 0) {
        root.loadError = "cards.json holds no cards — run ygo-lock-fetch"
        root.poolLoaded = false
        return
      }

      root.loadError = ""
      root.pool = parsed
      root.poolLoaded = true
      if (!root.currentCard) root.drawCard()
    }

    onLoadFailed: {
      root.pool = []
      root.poolLoaded = false
      root.currentCard = null
      root.loadError = "No card cache found — run ygo-lock-fetch"
    }

    onFileChanged: reload()
  }
}
