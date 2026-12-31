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

All toys use transparent cutouts. Harry, Hagrid, McGonagall, Ron, and Moody use
the individual 1001 × 1001 images from the [user-selected eBay listing](https://www.ebay.com/itm/266229427129).
Local pixel masking removes the patterned background and name captions, retaining
the original toy RGB pixels. Head contours and thin hanging cords use alpha masks
aligned from the matching reference renders, preserving bright skin highlights
that automatic background segmentation clipped beside the eyes. Original files,
full-resolution PNG cutouts, a comparison and source manifest are in
`output/harry-potter-sources/`.
These replace the 106 × 115 thumbnails without reintroducing separate brand logos.
Hermione, Snape,
Dumbledore, Draco, and Cho use sharper existing Gyűjtőklub cutouts with native
sizes of 209–233 × 248–267, replacing the enlarged thumbnails. Luna and
Trelawney keep their larger clean art.
The four bookmarks and Harry/Hedwig pencil toppers use existing cutouts from
[Gyűjtőklub](https://gyujtoklub.hu/gyujtemenyek/kinder-joy-harry-potter).
Dobby and Luna pencil toppers use brighter product photos from the seller's
[four-topper listing](https://www.ebay.com.au/itm/256051922561), with the display
pencils and background masked out. Both bracelets use clean official catalogue
renders: Harry from the [Portuguese checklist](https://www.kinder.com/pt/sites/kinder_pt/files/2023-03/2023-sorpresario-kinder-joy-funko-harry-potter-port.pdf)
and Hermione from the [Spanish promotional artwork](https://www.kinder.com/es/sites/kinder_es/files/2023-03/accesorios_4.jpg).
Harry's bracelet has a smaller native source (184 × 90); its sharpness remains
limited by that artwork. Sources, cutouts, comparisons and checks for these four
are in `output/harry-potter-accessory-sources/`.
The other clean catalogue pictures are retained. No toys or details are generated;
markings printed on the toys stay intact.
Source URLs are recorded per item. Artwork fits transparent 320 × 320 canvases,
WebP quality 85, with consistent framing.
The cover is a 704 × 832 moonlit scene (WebP quality 90): a generated background with this
collection's own toy cutouts, the Kinder Joy egg and a title composited on top.
Total bundled artwork: approximately **440 KiB**. No new app
dependencies or image network requests are required.

Before shipping, publish the updated `database.rules`: only the 24 supported
VD codes are accepted under `harrypotter2024`, with boolean ownership values.
The local emulator audit includes the full catalogue, invalid codes, invalid
values and cross-account writes. Live rules are not published by this change.

This collection was added after the prepared 1.2.0/code 4 bundle; that existing
export does not contain Harry Potter. Prepare another release before uploading
this feature.
