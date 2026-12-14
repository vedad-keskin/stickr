# Classic Harry Potter accessory replacements

The four remaining accessories now use these sources:

- **Dobby VD393 and Luna VD396 pencil toppers:** the brighter studio product
  photo from [the seller's four-topper listing](https://www.ebay.com.au/itm/256051922561).
  Local masks remove the backdrop and display pencils. The extracted toy regions
  are approximately 406 × 178 and 275 × 296 pixels.
- **Harry bracelet VD439:** the official [Kinder Portugal checklist](https://www.kinder.com/pt/sites/kinder_pt/files/2023-03/2023-sorpresario-kinder-joy-funko-harry-potter-port.pdf),
  page 1. This is clean catalogue artwork, with a smaller native toy region of
  **184 × 90 pixels**; source resolution still limits its sharpness.
- **Hermione bracelet VD440:** the official [Kinder Spain promotional artwork](https://www.kinder.com/es/sites/kinder_es/files/2023-03/accesorios_4.jpg),
  with a native toy region of **311 × 155 pixels**.

The bracelet masks use aligned reference silhouettes. Every delivered colour
pixel comes from the official source artwork; no toy details were generated or
repainted. Printed product details are preserved.

`sources.json` records source URLs, crop coordinates, and asset paths.
`*-source.png` files preserve the source crops; `cutouts/` contains transparent
PNG masters. The app uses consistently framed **320 × 320 WebP** files,
quality 85. The four bundled replacements total **43,454 bytes**.

`comparison.jpg` shows the previous assets above the replacements.
Run `python output/harry-potter-accessory-sources/verify_cutouts.py` to check
source pixel preservation, transparency, retained toy details, and pencil removal.
