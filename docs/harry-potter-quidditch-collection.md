# Kinder Joy Harry Potter Quidditch

Separate collection, stable storage key `harrypotterquidditch2024`, with 26 pieces:
12 figures, two gold Harry variants (VT401 and VT413), and 12 accessories.
The roster and codes follow the [full Quidditch checklist](https://www.collexstash.com/en/collections/kinder/kinder-joy-harry-potter-quidditch).
That checklist dates the second series to **2024** (Italy in February, Germany
in late March). The original Harry Potter series is from 2023. Years are kept
in metadata and omitted from the titles.
Snape and Dumbledore use VD390A/VD391A; the original range's VD390/VD391 are
different entries. The other Harry Potter collection keeps its existing key,
so previously collected pieces and future edits remain separated.

Eighteen images come from the [official Kinder Quidditch page](https://www.kinder.com/uk/en/kinder-joy/harry-potter-quidditch).
Eight supplementary catalogue images cover Draco/Harry cable holders, Ron's
pop-it, Ginny's pen holder and clip, the sticker holder, Gryffindor sticky notes,
and matt gold Harry. Ron's pop-it (VT405), Ginny's pen holder (VT408), the sticker
holder (VT410), and Gryffindor sticky notes (VT412) use existing transparent
cutouts from [Gyűjtőklub](https://gyujtoklub.hu/gyujtemenyek/kinder-joy-harry-potter-quidditch),
replacing the four pictures with opaque white backgrounds. All items now have
transparent backgrounds. No toy images were invented or substituted from another
wave; printed markings on the products are retained. Full image URLs are in the JSON.

Pictures are consistently framed on 320 × 320 canvases, WebP quality 85.
The cover is a 704 × 832 moonlit scene (WebP quality 90): a generated background with this
collection's own toy cutouts, the Kinder Joy egg and a title composited on top.
All 27 pictures total approximately **473 KiB** and work offline. No new app dependencies are needed.
The home card allows three title lines so the full edition name remains visible.

Publish the updated `database.rules` before release. Only this edition's 26
IDs accept boolean ownership under its key, and classic-only IDs are rejected.
The existing figurine UI, local cache, account ownership, and Copy Missing are
reused. The local Firebase audit includes valid IDs, wrong-edition IDs, malformed
values and cross-account writes; it does not publish live rules.

The previous 1.2.0/code 4 exported bundle does not contain this collection.
