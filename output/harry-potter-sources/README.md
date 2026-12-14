# Classic Harry Potter source images

Five individual 1001 × 1001 pictures extracted from
[eBay listing 266229427129](https://www.ebay.com/itm/266229427129):
Harry (VD385), Hagrid (VD386), Minerva (VD388), Ron (VD389), and Moody (VD425).
Exact image URLs and bundled asset paths are recorded in `sources.json`.

The original WebP files are preserved. `cutouts/` contains full-resolution PNGs
with transparent backgrounds and no name captions. Local pixel masking preserves
the original RGB pixels; aligned masks from the matching reference renders retain
the head contours and thin hanging cords. This prevents bright skin around the
temples and cheeks from being mistaken for the pale backdrop. No toy details were
generated or repainted. Run `python output/harry-potter-sources/verify_cutouts.py`
to check pixel preservation, transparency, and four restored face highlights.

The app uses 320 × 320 WebP exports, quality 85, framed consistently with the other
figurines. `comparison.jpg` shows the previous thumbnails above the replacements.
`face-edges-comparison.jpg` compares the source, faulty mask, and corrected mask
at the four affected face edges.
