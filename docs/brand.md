# Back in 249 brand

## The logo

The Khartoum skyline at sunset, flat and geometric: Burj Al-Fateh (the
Corinthia 'egg', on its podium, with its floor bands, glass spine and cap)
in front of a gold sun, Al-Nilein Mosque (its faceted dome on a ring of
pointed arches, and the tall fluted minaret behind), the University of Khartoum's gate (the brick clock tower with its three pointed openings, the clock in a pointed frame, the round canopy and a tall pointed arch on each side),
and the pointed tower on the Nile front, its glass base rising into an open
frame of curved ribs, with the glass office tower beside it (pale piers, a stepped top, a small blue dome and a spire). Across the front runs the Tuti suspension
bridge, its deck painted with the Nubian band of triangles, and below it the
pale White Nile and the deep Blue Nile meet at Al-Mogran.

The colours, and the band, come from the first logo: a painted Nubian
doorway looking out on the Meroe pyramids (still drawn by `mark()` in
`tool/brand/build.py`). A blue-and-gold version of the skyline also exists
(`assets/brand/app_icon_khartoum.svg`) but is not used.

The skyline itself is drawn by `tool/brand/khartoum.py`.

Beside it, "Back in 249" (249 is Sudan's calling code, filled with the Sudan flag: red, white and black stripes and the green triangle) and the Arabic line
رجّعنا لسودان زمان, set in Reem Kufi.

Everything is drawn by `tool/brand/build.py`; nothing is hand-exported:

    pip install fonttools uharfbuzz
    python3 tool/brand/build.py --site ../Back-in-249-Website/public

It writes the master SVGs to `assets/brand/`, the Android, iOS and web
launcher icons, the splash images (light and dark), and, with `--site`, the
website's logos, favicons and link-preview image.

## Files in assets/brand/

| File | Use |
|---|---|
| `logo_mark.svg` | The rounded icon alone: avatars, small spaces |
| `logo_stacked_light.svg` / `_dark.svg` | Icon above the words: splash, posters |
| `logo_horizontal_light.svg` / `_dark.svg` | Icon beside the words: headers |
| `app_icon.svg` | The square app icon (full bleed; launchers round it) |
| `android_foreground.svg` / `android_monochrome.svg` | Android adaptive and themed icon layers |
| `play_store_icon_512.png` | Upload to the Play Console store listing |

## Colours

| Name | Hex | Where it comes from |
|---|---|---|
| Teal | `#1E6B63` | Painted Nubian doors; the app bar |
| Teal dark | `#174F49` | The wall around the door |
| Sand | `#F4E7CF` | Mud-brick walls; cards and backgrounds |
| Terracotta | `#C4512E` | The Meroe pyramids; "249" and buttons |
| Gold | `#E9A23B` | The sunset |
| Nile | `#2C7FA8` | The river |
| Ink | `#13211F` | Night; the dark theme background |

They are `BrandColors` in `lib/core/theme/theme.dart` and CSS variables in
the website's `style/style.css`.

## The Nubian band

The strip of painted triangles (terracotta, gold, sand) under every app bar,
under the drawer header, and along the website's navbar and footer:
`NubianBand` / `NubianBandBorder` in `lib/core/widgets/nubian_band.dart`.

## Fonts

Reem Kufi, SIL Open Font License (`tool/brand/fonts/OFL.txt`).

## Previews

- The logo, icon and splash: [brand/logo-preview.png](brand/logo-preview.png)
- The website in Arabic: [brand/website-preview.png](brand/website-preview.png)
- The icon on its own, at launcher sizes: [brand/khartoum-mix-icon-preview.png](brand/khartoum-mix-icon-preview.png)
- The unused blue-and-gold version: [brand/khartoum-icon-preview.png](brand/khartoum-icon-preview.png)
