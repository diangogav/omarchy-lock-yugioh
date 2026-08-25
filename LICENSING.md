# Licensing

Read this before adding any card asset to the repository.

## The rule

**No Yu-Gi-Oh card artwork is ever committed to this repository.**

`.gitignore` blocks image files for exactly this reason. Card images are pulled
by `bin/ygo-lock-fetch`, at the user's explicit request, into that user's own
cache directory (`$XDG_CACHE_HOME/omarchy-lock-yugioh/`). They are never
redistributed by this project.

## Why

There is no license-free Yu-Gi-Oh card API, and there cannot be one. The two
things people conflate are separate:

- **The API** is free to use. YGOPRODeck serves card data publicly, rate-limited
  to 20 requests/second, and asks that clients cache locally rather than hotlink.
  This project honours both.
- **The artwork** is not YGOPRODeck's to license. Their own API guide states the
  card images are copyright 4K Media Inc., and that they are not affiliated with
  4K Media or Konami Digital Entertainment.

An API cannot grant rights it does not hold. Every alternative source — YGOPro
databases, Yugipedia, the community API wrappers — is in the same position.

Konami's support documentation says it is "not possible to hand out permissions
for using graphics, logos, music or other content". What they do instead is
tolerate non-commercial fan use, while reserving the right to request takedown at
any time.

## What that means in practice

This project sits in the same position as `pokemon-colorscripts` and every
plugin built on it: tolerated non-commercial fan use, not licensed use. Keeping
artwork out of the repository is what keeps it there. Committing images would
turn "a user downloaded some pictures" into "this project redistributes Konami's
artwork", which is a different thing entirely.

Do not:

- commit card images, thumbnails, or sprite sheets
- commit `cards.json`, which carries the copyrighted effect and flavour text
- bundle a pre-populated cache in a release artifact
- use this project, or its cache, in anything commercial

## The clean alternative

If this ever needs to be distributed without an asterisk, the only path is to
stop using Konami's artwork: draw the card frame in QML (border, attribute band,
level pips, ATK/DEF box) and generate the illustration procedurally from the
attribute, and drop the card text. Card names and numeric stats are
thin-copyright factual data; the illustration and the effect text are not.

The card text the lock screen renders is fetched into the user's cache on the
same terms as the artwork, and is subject to the same rule: it is never
committed and never redistributed.

## Sources

- <https://ygoprodeck.com/api-guide/>
- <https://legal.konami.com/kdeus/yugioh/terms/tou/en/>
- <https://eu-support.konami.com/hc/en-gb/articles/9648771731479-Copyrights-Career-Opportunities-Goodies>
