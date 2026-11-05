# Pawsitive Detectives — Art Guide

How to make every image asset look like it belongs to the same game. Sources: `godot/data.gd`
(LOCATIONS, PET_BLUEPRINTS, OWNERS, AGENCY_LEVELS), `godot/main.gd`, `styles.css`, `manifest.webmanifest`.
Today the game uses emoji as placeholders; this guide covers replacing them with real art.

## 1. Style definition

Friendly flat cartoon for kids 8–14: bold rounded shapes, simple two-tone shading (one flat shadow tone, no
gradients or textures), big expressive eyes, warm and slightly chunky proportions, and a cosy small-town
mood. The palette is warm amber and cream with a few bright accents, taken from colours already in the game:

| Role | Hex | Where it is used today |
|---|---|---|
| Amber (brand/primary) | `#f59e0b` | `theme_color`, buttons |
| Deep amber | `#d97706` / `#b45309` | pressed states, borders |
| Brown ink (outline) | `#4a3626` | text/outline colour; use for all outlines |
| Dark brown | `#2a1f18` | darkest shadow/contrast only |
| Cream background | `#fff7ed` | `background_color`, panels |
| Parchment | `#fde2b3` / `#f7ecce` | cards, paper |
| Leaf green | `#22c55e` / `#15803d` | success, grass, plants |
| Sky blue | `#3b82f6` / `#0ea5e9` | Rare tier, water, sky |
| Purple | `#a855f7` | Epic tier |
| Gold | `#f5b800` | Legendary tier |
| Warm grey | `#6b7280` | Common tier, neutral |
| Alert red | `#ef4444` | warnings, accents (sparingly) |

Rules:
- **Outlines:** one consistent, even-weight outline in `#4a3626` (about 3% of image width), rounded joins, no
  outline-less shapes, no sketchy or double lines.
- **Kid-safe:** no violence, weapons, blood, fear imagery, alcohol, tobacco, or scary/distressed faces; pets
  always look healthy and happy or curious; people are friendly and cartoonish; diverse, no stereotypes; no
  real brands, logos, or real people/celebrities.
- **No text inside images:** no letters, numbers, signs with words, or watermarks. The game draws all text.
- **Transparent backgrounds** for pets, owners, icons and UI pieces (PNG with alpha). Locations are also
  single-scene vignettes on a transparent background.
- Subject centred with about 8% padding; light from the top-left; one subject per image.

## 2. Reusable prompts

**Style prefix** (paste before every prompt):

```
Friendly flat cartoon illustration for a kids' pet-detective game, bold rounded shapes, even-weight dark brown (#4a3626) outline, simple flat colours with a single flat shadow tone, warm amber and cream palette (#f59e0b, #fff7ed, #fde2b3) with bright accents, big expressive eyes, cosy small-town mood, centred subject with padding, plain transparent background, no text, no letters, no watermark, kid-friendly:
```

**Negative prompt** (use the generator's negative field, or append "Avoid: ..."):

```
text, letters, numbers, words, signature, watermark, logo, photorealistic, 3D render, gradients, soft airbrush, painterly texture, sketchy lines, thin lines, heavy shadows, background scenery, busy background, frame, border, multiple subjects, extra limbs, deformed anatomy, scary, creepy, violent, weapon, blood, sad crying face, realistic human skin, brand names
```

## 3. Asset checklist

The prompt column is appended after the style prefix. Sizes are final PNG sizes (generate larger, then
downscale). IDs are slugs of the names in `godot/data.gd`.

### Pets (10) — `art/pets/<id>.png`

| ID | Filename | Size | Prompt |
|---|---|---|---|
| pickles | art/pets/pickles.png | 512x512 | A cheerful Corgi with a big smile and tongue out, holding a tiny bread roll, full body, sitting |
| mochi | art/pets/mochi.png | 512x512 | A shy white rabbit with floppy ears peeking out, round and fluffy, full body |
| sparkles | art/pets/sparkles.png | 512x512 | A bright green and yellow parrot with sparkly feathers, wings slightly open, chatty happy expression |
| socks | art/pets/socks.png | 512x512 | A playful grey cat with white paws like socks, half hidden behind a cardboard box, only face and paws visible |
| buddy | art/pets/buddy.png | 512x512 | A friendly yellow Labrador with wet fur and a happy grin, a few water droplets, full body |
| noodle | art/pets/noodle.png | 512x512 | A long slinky ferret in cream and brown, holding a shiny button in its paws, curious face |
| kiwi | art/pets/kiwi.png | 512x512 | A bold blue and gold macaw with a long tail, proudly posing with chest out and wings spread |
| pepper | art/pets/pepper.png | 512x512 | A small speckled gecko in green and orange, lying on a warm rock, content smile |
| goldie | art/pets/goldie.png | 512x512 | A glossy golden retriever show champion wearing a gold rosette ribbon, proud pose, sparkles around |
| whiskerbell | art/pets/whiskerbell.png | 512x512 | An elegant fluffy white show cat wearing a small jewelled collar and tiny golden crown, royal pose |

### Locations (12) — `art/locations/<id>.png`

| ID | Filename | Size | Prompt |
|---|---|---|---|
| park | art/locations/park.png | 512x512 | A small park vignette with a pond, a bench, a tree and a playground slide |
| bakery | art/locations/bakery.png | 512x512 | A cosy bakery storefront with a striped awning, bread and croissants in the window |
| school | art/locations/school.png | 512x512 | A small friendly school building with a bell tower, a flag and a few backpacks by the door |
| beach | art/locations/beach.png | 512x512 | A sandy beach vignette with gentle waves, a sandcastle, a seagull and a beach umbrella |
| forest | art/locations/forest.png | 512x512 | A calm forest path between tall green trees with dappled light and a little wooden signpost with no writing |
| vet | art/locations/vet.png | 512x512 | A tidy veterinary clinic building with a green cross sign and a paw-print door mat |
| petshop | art/locations/petshop.png | 512x512 | A pet shop storefront with a bone-shaped hanging sign and toys and food bags in the window |
| library | art/locations/library.png | 512x512 | A quaint library building with tall windows, stacked books and a notice board with blank pinned papers |
| market | art/locations/market.png | 512x512 | A busy market with colourful fruit and veg stalls and striped canopies, no people in front |
| homes | art/locations/homes.png | 512x512 | A row of three cosy houses with gardens, picket fences and flower beds |
| river | art/locations/river.png | 512x512 | A winding blue river with reeds, stepping stones and muddy paw-print tracks on the bank |
| plaza | art/locations/plaza.png | 512x512 | A town plaza with a central stone fountain, cobbles, a lamp post and a few pigeons |

### Owners (10) — `art/owners/<id>.png` (head-and-shoulders portraits)

| ID | Filename | Size | Prompt |
|---|---|---|---|
| mrs-brown | art/owners/mrs-brown.png | 384x384 | Mrs Brown, a warm middle-aged baker in an apron and flour-dusted hair, kind smile |
| mr-singh | art/owners/mr-singh.png | 384x384 | Mr Singh, a friendly man in a turban and a light jacket, cheerful morning-walk look |
| dr-murphy | art/owners/dr-murphy.png | 384x384 | Dr Murphy, a gentle vet in a white coat with a stethoscope, short red hair, caring smile |
| aunty-jo | art/owners/aunty-jo.png | 384x384 | Aunty Jo, a cheerful gardener in a sun hat holding a big red tomato, twinkly eyes |
| ranger-bob | art/owners/ranger-bob.png | 384x384 | Ranger Bob, a bearded park ranger in a green hat and khaki shirt, calm friendly look |
| miss-nguyen | art/owners/miss-nguyen.png | 384x384 | Miss Nguyen, a kind young teacher with glasses and a satchel, holding a small treat bag |
| old-man-rossi | art/owners/old-man-rossi.png | 384x384 | Old Man Rossi, a cheerful elderly man with a white moustache and flat cap, relaxed smile |
| captain-reyes | art/owners/captain-reyes.png | 384x384 | Captain Reyes, a confident beach patrol captain in a peaked cap with a whistle, sunny grin |
| ms-okafor | art/owners/ms-okafor.png | 384x384 | Ms Okafor, a stylish pet shop owner in a colourful headwrap and apron, holding a toy bone, big laugh |
| the-whitfields | art/owners/the-whitfields.png | 384x384 | The Whitfields, a happy family of four (two parents, two kids) waving together, group portrait |

### Agency levels (5) — `art/agency/<id>.png`

| ID | Filename | Size | Prompt |
|---|---|---|---|
| garage-office | art/agency/garage-office.png | 256x256 | A tiny garage office with a roller door half up, a desk, a notebook and a magnifying glass |
| small-office | art/agency/small-office.png | 256x256 | A small shopfront office with a paw-print window decal and a tidy case board inside |
| rescue-centre | art/agency/rescue-centre.png | 256x256 | A friendly rescue centre building with cosy pet beds and kennels, a heart-shaped window |
| regional-hq | art/agency/regional-hq.png | 256x256 | A two-storey regional headquarters with a clock tower and a large paw-print emblem |
| national-agency | art/agency/national-agency.png | 256x256 | A grand national agency building with columns, flags and a golden paw-print crest, sparkles |

### App icons

| ID | Filename | Size | Prompt |
|---|---|---|---|
| icon-512 | icons/icon-512.png | 512x512 | A cute detective dog face with a deerstalker hat and magnifying glass, amber (#f59e0b) rounded-square background |
| icon-192 | icons/icon-192.png | 192x192 | Same artwork as icon-512, downscaled |
| favicon-64 | icons/favicon-64.png | 64x64 | Simplified detective dog face, fewer details |
| favicon-32 | icons/favicon-32.png | 32x32 | Simplified detective dog face, fewer details |
| godot-icon | godot/icon.png | 128x128 | Same artwork as icon-512, downscaled |
| icon-maskable | icons/icon-maskable-512.png | 512x512 | Same artwork with 20% extra safe-zone padding and solid amber background (only if the manifest adds a maskable entry) |

### UI elements — `art/ui/<id>.png`

| ID | Filename | Size | Prompt |
|---|---|---|---|
| paw | art/ui/paw.png | 128x128 | A single chunky paw-print icon in amber |
| magnifier | art/ui/magnifier.png | 128x128 | A magnifying glass with a round lens and brown handle (search action) |
| coin | art/ui/coin.png | 128x128 | A shiny gold coin with a paw-print embossed on it (money) |
| star | art/ui/star.png | 128x128 | A rounded gold five-point star (reputation) |
| trail-fresh | art/ui/trail-fresh.png | 128x128 | Bright paw-prints on a trail in vivid amber (fresh trail) |
| trail-cold | art/ui/trail-cold.png | 128x128 | The same paw-prints in pale icy blue-grey (cold trail) |
| notebook | art/ui/notebook.png | 128x128 | A small detective notebook with a pencil, no writing on the pages |
| camera | art/ui/camera.png | 128x128 | A friendly cartoon camera (pet photo) |
| rarity-common | art/ui/rarity-common.png | 256x256 | A plain rounded card frame, warm grey (#6b7280), empty centre |
| rarity-rare | art/ui/rarity-rare.png | 256x256 | A rounded card frame, blue (#3b82f6), small corner sparkles, empty centre |
| rarity-epic | art/ui/rarity-epic.png | 256x256 | A rounded card frame, purple (#a855f7), glowing corners, empty centre |
| rarity-legendary | art/ui/rarity-legendary.png | 256x256 | A rounded card frame, gold (#f5b800), ornate corners and sparkles, empty centre |
| button-primary | art/ui/button-primary.png | 256x96 | A chunky rounded amber button shape with a darker amber bottom edge, no text, 9-slice friendly |
| panel | art/ui/panel.png | 256x256 | A parchment (#fde2b3) rounded panel with a brown outline, empty, 9-slice friendly |
| title-banner | art/ui/title-banner.png | 1024x384 | A wide scene of a detective dog and cat with a magnifying glass on a cosy town street, no text (the title is drawn by the game) |

## 4. How to generate and file

1. Pick a row. Paste the **style prefix** + that row's prompt (and the negative prompt) into the generator.
2. Generate **4 candidates**. Pick the one that best matches the palette, outline weight and mood of the
   assets already accepted (keep a few approved images open as reference, or feed one in as a style
   reference if the provider supports it). Re-roll once if none fit; do not fix style drift by hand.
3. Remove the background if the generator did not give transparency, then export as **PNG with alpha** at
   the size in the table (generate larger and downscale).
4. Optional pixel-snap: for a crisper look, downscale with nearest-neighbour to the target size (or to half
   size, then upscale 2x nearest-neighbour). Be consistent: snap all assets or none.
5. Save under the filename shown. Check it on the cream (`#fff7ed`) and a dark background for halos.
6. **Godot:** put files under `godot/art/...` so they load as `res://art/pets/<id>.png` etc. Let Godot import
   them and commit the generated `.import` files (as is done for `godot/icon.png.import`). Look the art up in
   `main.gd` by the same IDs; keep game rules in `game.gd`/`data.gd`.
7. **Web app:** put files under `art/` at the repo root. Every image loaded at runtime must be added to the
   `ASSETS` list in `service-worker.js`, and `CACHE_NAME` must be bumped (e.g. `pawsitive-detectives-v3` to
   `-v4`), otherwise offline mode will miss them or serve a stale cache. With about 60 images, consider
   precaching only icons and core UI and letting the fetch handler cache the rest on first load.
8. Record provider and date for the asset, and add a `CHANGELOG.md` line.

## 5. Provider choice and licensing

The image provider is **still open**. Two broad routes:
- **Pay-per-image API** — flexible and scriptable; cost scales with retries (budget for about 4 candidates
  for each of roughly 60 assets).
- **Style-locking subscription** — a tool that can lock a style/character reference across many images,
  which helps consistency; fixed monthly cost.

**Licences and commercial-rights terms must be checked per provider before shipping anything**: who owns
outputs, whether commercial use and redistribution in a published game are allowed, whether the plan tier
matters, training-data or indemnity terms, and any restrictions on depicting people or on content for
children. Record the provider, plan, date and licence link next to the assets made with it, and do not mix in
assets from a provider whose terms have not been checked.
