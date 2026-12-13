# Kinder Joy Harry Potter

Tracks the full 24-piece original range: 12 figurines and 12 accessories.
It started with the 16 items on the [linked Kinder catalogue](https://www.kinder.com/us/en/kinder-joy-harry-potter)
and now includes Luna, Trelawney, Hedwig and Harry pencil toppers, Luna and Draco
bookmarks, and the Harry and Hermione bracelets.
The title has no year or region suffix. The original range was released in
**2023**, confirmed by [Ferrero's March 2023 announcement of all 24 toys](https://www.ferrero.com/pl/pl/aktualnosci-i-mediow/aktualnosci/kinder-joy-nowa-kolekcja-zabawek-licencji-harry-potter-funko-pop).
The US 16-item assortment launched in April 2024, which caused the earlier
2024 label. Metadata now records 2023. Storage keeps the stable key
`harrypotter2024` to preserve saved progress. Quidditch is a separate 2024 range
under `harrypotterquidditch2024`; later releases are not combined with either.

The existing figurine grid, tap tracking, account cache and Copy Missing are
reused. Every item has its printed VD code, name and source image URL in
`lib/data/albums/harrypotter2024.json`. Codes are present in the official image
filenames except sticky notes: Hogwarts is VD423 and the train is VD422, checked
against the [original-series code checklist](https://www.collexstash.com/en/collections/kinder/kinder-joy-harry-potter).

All toys use transparent cutouts. The ten characters whose larger pictures had
separate Pop!/Funko logos use the official Kinder logo-free thumbnails; these
sources are smaller (106 × 115). Luna and Trelawney keep their larger clean art.
The two logo-bearing bookmarks and six accessories with opaque backgrounds use
existing cutouts from [Gyűjtőklub](https://gyujtoklub.hu/gyujtemenyek/kinder-joy-harry-potter).
The other clean catalogue pictures are retained. These are source replacements,
not generated toys or retouched images; markings printed on the toys stay intact.
Source URLs are recorded per item. Artwork fits transparent 320 × 320 canvases,
WebP quality 85, with consistent framing.
The cover is a portrait crop of the official promotional banner, 220 × 260,
quality 84. Total bundled artwork: **381,780 bytes (373 KiB)**. No new app
dependencies or image network requests are required.

Before shipping, publish the updated `database.rules`: only the 24 supported
VD codes are accepted under `harrypotter2024`, with boolean ownership values.
The local emulator audit includes the full catalogue, invalid codes, invalid
values and cross-account writes. Live rules are not published by this change.

This collection was added after the prepared 1.2.0/code 4 bundle; that existing
export does not contain Harry Potter. Prepare another release before uploading
this feature.
