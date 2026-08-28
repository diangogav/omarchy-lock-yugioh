# Yu-Gi-Oh Lock

A Quickshell session lock for [Omarchy](https://omarchy.org) 4 that draws a
random Yu-Gi-Oh card every time you lock, colours the whole screen by that
card's Attribute, and tilts it under the pointer with a holographic foil sheen.

> No card artwork ships in this repository. Images are fetched into your own
> cache at your request. Read [LICENSING.md](LICENSING.md) before contributing.

## Install

```bash
omarchy plugin add https://github.com/diangogav/omarchy-lock-yugioh --enable
```

Then populate the card cache — the lock screen never touches the network, so
this has to happen before the first lock:

```bash
~/.config/omarchy/plugins/io.github.diangogav.lock-yugioh/bin/ygo-lock-fetch
omarchy restart shell
```

Preview it without locking yourself out:

```bash
omarchy-shell lock preview
```

### Requirements

- Omarchy 4 (Quickshell)
- `curl` and `jq` for the fetch script

The manifest declares `clonedFrom: omarchy.lock`, so enabling this **disables
the stock lock screen automatically**, and disabling it puts the stock one back.
Nothing to do by hand.

Only one lock plugin can be active at a time, though. If you already run
*another* third-party lock, disable that one first:

```bash
omarchy plugin disable <its-id>     # omarchy plugin list, to find it
```

## The card cache

`bin/ygo-lock-fetch` pulls card metadata from the
[YGOPRODeck API](https://ygoprodeck.com/api-guide/) and downloads one image per
card into `$XDG_CACHE_HOME/omarchy-lock-yugioh/`.

```bash
ygo-lock-fetch                                  # 60 Effect Monsters
ygo-lock-fetch --count 200                      # a bigger pool
ygo-lock-fetch --filter 'archetype=Blue-Eyes'   # any YGOPRODeck filter
ygo-lock-fetch --force                          # re-download existing images
ygo-lock-fetch --refresh                        # re-pull metadata for cached cards
ygo-lock-fetch --filter 'attribute=DIVINE'      # the Egyptian Gods
```

The cache is **additive**: each run merges into the existing pool rather than
replacing it, so repeated runs grow your card collection and nothing already on
disk is orphaned. Only cards whose image is actually present on disk make it
into the manifest, so the lock screen can never pick a card it cannot draw.

`--refresh` matters after an upgrade: a cached card otherwise keeps whatever
fields it was first written with, so a newly added field never reaches it.

The script paces its requests well under YGOPRODeck's 20/second limit — going
over gets your IP blocked for an hour.

## How it maps

| Yu-Gi-Oh | Lock screen |
|---|---|
| Attribute (DARK, LIGHT, FIRE…) | Accent colour, glow, ambient effect |
| Monster Type / Race | Shown in the card identity line |
| Level / Rank / Link rating | Shown in the card identity line |
| ATK / DEF | Stat row (hidden for Spells and Traps) |
| Effect / flavour text | Card text box below the art |
| Life Points | Battery charge, on an 8000 LP scale |

The default filter is `type=Effect Monster`, which excludes the Egyptian Gods —
pull them with `--filter 'attribute=DIVINE'`.

Spells and Traps report no attribute, so they get synthetic `SPELL` and `TRAP`
tokens with their own frame colours. Slifer and Ra report their variable ATK/DEF
as `-1`, which is rendered as the `?` the printed card shows. XYZ monsters report their Rank in the
API's `level` field, and Link monsters use `linkval` with no DEF — the
normalizer handles all three.

## Layout

| Path | Role |
|---|---|
| `Service.qml` | Session lock, PAM password and fingerprint flows. Forked from the stock Omarchy lock; **the auth logic is unchanged**. |
| `LockView.qml` | Card layout, password field, empty-cache state |
| `CardService.qml` | Reads the local pool, draws one card per lock |
| `Ambient.qml` | Scattered points of light, one tuning row per attribute |
| `HoloCard.qml` | Perspective tilt, specular glare and rainbow foil |
| `Aura.qml` | Radial attribute light and vignette behind the card |
| `LpCounter.qml` | Battery as a compact life-point readout |
| `lib/Holo.js` | Tilt, glare and foil-sheen maths. Tested. |
| `lib/CardData.js` | Normalizes a YGOPRODeck card. Tested. |
| `lib/Attributes.js` | Attribute → colour/effect, battery → LP. Tested. |
| `bin/ygo-lock-fetch` | Populates the local cache |

`Service.qml` is a fork of `/usr/share/omarchy/shell/plugins/lock/Service.qml`
with the card service wired in. Everything touching PAM is untouched upstream
code — a lock screen is the wrong place to be clever.

`LockView.qml` documents its property and signal contract with `Service.qml` in
a marked block at the top. Renaming anything in that block breaks the fork
against upstream.

## Development

The shared JavaScript libraries are unit tested:

```bash
npm test
```

QML lints clean:

```bash
qmllint -I /usr/share/omarchy/shell -I /usr/lib/qt6/qml *.qml
```

`lib/*.js` start with `.pragma library`, which is valid QML but not valid
JavaScript. `test/qml-require.js` strips the pragma and compiles the file in the
current realm so Node can require it, keeping the shim in the test tree rather
than degrading the libraries for their real runtime.

## Credit

Card data from the community-run [YGOPRODeck](https://ygoprodeck.com) API.
Yu-Gi-Oh is a trademark of Konami Digital Entertainment; card artwork is
copyright 4K Media Inc. This project is unaffiliated with, and unendorsed by,
either. Structure inspired by
[omarchy-lock-pokemon](https://github.com/WSeubring/omarchy-lock-pokemon).

MIT for the code in this repository.
