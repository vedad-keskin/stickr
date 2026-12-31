# Kinder Joy DC heroes

Tracks 17 figures and accessories: the 12 pictured in the [original Kinder catalogue](https://www.kinder.com/us/en/kinder-joy-dc-funko-pop-collection)
plus five missing pieces identified from the user's [14-piece eBay listing](https://www.ebay.com/itm/256417140477).
The added items are Batgirl (VT270), Flash (VT272), Reverse Flash (VT272A),
Catwoman's pencil topper (VT279), and Shazam's phone stand (VT282).
Three existing accessories (Batman cable holder, Catwoman pop-it, Penguin pop-it)
are absent from that seller's set and are retained. The larger international
assortment has further items; this is not a claim to cover that entire set.
The stable storage key `dc` and existing item IDs are unchanged.

Uses the existing figurine grid, tap tracking, offline cache and Copy Missing.
Each item has its printed VT code, distinct variant/accessory name and source
image URL in `lib/data/albums/dc.json`.

Printed codes were checked against the [DC checklist](https://www.collexstash.com/en/collections/kinder/kinder-joy-dc-funko).
The official page labels the blonde phone-stand image “Wonder Woman”; the
pictured toy is Supergirl (VT283). Batman's cable holder, Harley Quinn's pencil
topper and the Catwoman/Penguin pop-its are separate items from their figures.

All 17 toy pictures use the [official German catalogue artwork](https://www.kinder.com/de/de/kinder-joy-dc-comics).
Figures are extracted from the individual/group images, sized consistently on
transparent 320 × 320 canvases, and compressed as WebP quality 85. These sources
have no separate Funko/DC logos beside the toys. The cover is
a 704 × 832 moonlit scene (WebP quality 90): a generated background with this
collection's own toy cutouts, the Kinder Joy egg and a title composited on top. Assets are bundled
for offline use; no new dependencies or image downloads are needed in the app.
Per-item source URLs, crop bounds and selection polygons are recorded in the
JSON where applicable. All 18 images total approximately **323 KiB**.

Publish the updated `database.rules` before shipping: the DC branch permits
only these 17 VT codes and boolean ownership values. The local emulator audit
checks every valid ID, unsupported codes, invalid values and cross-account writes.
Live rules are not published by this implementation.

The existing 1.2.0/code 4 export predates DC and Harry Potter. Prepare a new bundle
before distributing these additions.
