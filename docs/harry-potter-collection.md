# Kinder Joy Harry Potter 2024

Adds the exact 16 items shown on the [linked Kinder catalogue](https://www.kinder.com/us/en/kinder-joy-harry-potter):
10 figurines, two pencil toppers, two bookmarks and two sticky-note accessories.
The collection title has the year and no region suffix. Storage uses the stable
key `harrypotter2024`; other Harry Potter editions must use separate keys.

The year follows [Ferrero's April 2024 launch announcement for this 16-item assortment](https://www.prnewswire.com/news-releases/kinder-joy-launches-harry-potter-collection-featuring-16-new-funko-toys-302114534.html).
Some of these designs appeared in the larger 2023 European assortment. This
entry tracks only the linked 16-item selection and does not combine it with
the separate Quidditch collection or later releases.

The existing figurine grid, tap tracking, account cache and Copy Missing are
reused. Every item has its printed VD code, name and source image URL in
`lib/data/albums/harrypotter2024.json`. Codes are present in the official image
filenames except sticky notes: Hogwarts is VD423 and the train is VD422, checked
against the [original-series code checklist](https://www.collexstash.com/en/collections/kinder/kinder-joy-harry-potter).

Pictures use Kinder's official logo-free thumbnails (106 × 115 pixels), retain
transparency and use WebP quality 90. Each item's source URL records this version.
The cover is a portrait crop of the official promotional banner, 220 × 260,
quality 84. Total bundled artwork: **73,290 bytes (72 KiB)**. No new app
dependencies or image network requests are required.

Before shipping, publish the updated `database.rules`: only the 16 supported
VD codes are accepted under `harrypotter2024`, with boolean ownership values.
The local emulator audit includes the full catalogue, invalid codes, invalid
values and cross-account writes. Live rules are not published by this change.

This collection was added after the prepared 1.2.0/code 4 bundle; that existing
export does not contain Harry Potter. Prepare another release before uploading
this feature.
