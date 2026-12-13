# Kinder Joy One Piece

The collection opens directly into a scrolling image grid. It contains the
23 figures and accessories shown in the [Croatian Kinder catalogue](https://www.kinder.com/hr/hr/xp/kinder-digital-catalogue/one-piece).
There is no category selection or album pagination. The existing collection
service handles local caching, account isolation and Firebase synchronization.
Its stable storage key is `onepiece`.

The grid normally uses three columns on phones, reducing to two for larger text
and expanding on wider screens. Each tile shows the picture, printed toy code,
name at the top, a full-width image area in the middle, and the
collected indicator at the bottom. Text and indicators have reserved space so
they never cover the figure. Codes include `#`, matching sticker cards.
Copy Missing exports one code and name per line.
The home heading is now “My Collections” for both albums and figurines.

## Catalogue and pictures

- Definition: `lib/data/albums/onepiece.json`.
- Images: `assets/figurines/onepiece/`, plus `assets/albums/onepiece.webp`.
- Pictures now use the full-size [German Kinder catalogue artwork](https://www.kinder.com/de/de/xp/kjoy-onepiecenetflix/),
  consistently framed on transparent 320 × 320 canvases. WebP quality 85,
  encoder method 6; the selected cover fits inside 320 × 320 pixels, quality 84.
- Cover: [user-selected Kinder Joy promotional image](https://image-cdn.ubuy.com/500_500_100/6a805c3d0c0c4899ff060254-set-6-x-kinder-joy-one-piece-funko-pop.jpg).
- All 24 images total **315,856 bytes (309 KiB)**.
  They are bundled for offline use; no image requests or new app
  dependencies are needed.
- The earlier Croatian image filenames did **not** match the pictured toys'
  printed codes. Each `sourceImage` now records the full German image URL;
  printed IDs and saved progress are retained. Names and codes were checked against the
  [printed-code checklist](https://www.bibelotmania.com/?idf=3&idm=12222&pag=cid508_alb)
  and [Kinder's named figures and gadgets](https://www.kinder.com/de/de/xp/kjoy-onepiecenetflix/).
- Additional regional gold variants are outside this linked 23-item catalogue.

## Before shipping

Publish the updated `database.rules` through the existing manual Firebase Rules
workflow. The added validation permits only these 23 One Piece IDs and boolean
ownership values. Live rules were not published during implementation.

Verification: Flutter tests cover direct navigation, toggling, missing-item
export, image decoding/size, collection switching, English/Bosnian, narrow screens
and large text. The local Firebase emulator audit checks every catalogue ID,
invalid IDs, malformed values and cross-account access.
