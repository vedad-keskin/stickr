# Stickr collection branding

Approved artwork: `stickr-master.png`. The player and football remain; the side
cards show a robot and wizard figurine, and the front football is white.
Created with the built-in imagegen tool on 14 December 2026.

Regenerate platform icons, native splash assets and the support-site mark:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/generate_brand_assets.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/generate_play_feature.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/generate_play_feature.ps1 -Language bs
```

The approved figurine edit used the original master as its reference:

> Use case: precise-object-edit. Edit the supplied original Stickr logo. User specifically wants the FOOTBALL on the FRONT GREEN STICKER/PACK and the HUMAN FOOTBALL PLAYER SILHOUETTE on the central orange card KEPT EXACTLY as in the original. Change ONLY the LEFT and RIGHT smaller cards/items flanking the central orange player: replace the shirt on the left and the football on the right with two distinct neutral collectible toy figurines. Left: small stylized robot figurine, bold cream silhouette on green. Right: small stylized fantasy wizard figurine with pointed hat, bold dark navy silhouette on cream. No copyrighted characters. Keep the front green foil pack with orange football, the central human player card, shield crest, all existing navy/green/orange/cream colours, composition, proportions, background and premium illustrated style unchanged. The figurines must sit on the left/right flanking cards, clearly visible on each side of the central human player. No text, no letters, no other changes. Square production app icon.

Final colour-correction prompt, using that approved figurine edit as reference:

> Precise colour edit of the supplied approved Stickr icon. Change ONLY the ORANGE PANELS OF THE FOOTBALL on the FRONT GREEN FOIL STICKER/PACK to WHITE. The ball should be a traditional black/navy and WHITE football. Preserve the dark pentagon panels and seams. Keep EVERYTHING ELSE unchanged: player silhouette and orange player card, robot figurine left, wizard figurine right, green foil pack, cream shield outline, navy background, palette everywhere outside the ball, artwork, shapes, scale, positions and composition. No added elements, no text. Square opaque app icon. This is a tiny colour correction, not a redesign.

Desktop folder icon: `stickr-desktop-black.png` and `stickr-desktop-black.ico`.
Generated using built-in imagegen. Prompt: faithful black stencil adaptation of
the approved master, transparent background and negative-space cutouts, smooth
contours, preserve shield, player, robot, wizard and football pack. ICO contains
16, 20, 24, 32, 40, 48, 64, 96, 128 and 256 px sizes.

