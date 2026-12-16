# Back in 249 brand

## The logo

The Khartoum skyline as a one-colour silhouette, like a shadow: Al-Nilein
Mosque (its faceted dome and tall minaret), Burj Al-Fateh (the Corinthia
'egg'), the University of Khartoum's gate (the clock tower between two
pointed arches), the pointed tower on the Nile front and the domed glass
tower, standing behind the Tuti suspension bridge. Below the bridge the
Nile is drawn as rows of wave lines: two rivers side by side, the Blue and
the White Nile, closing in row by row until they meet at Al-Mogran. The
details (floor bands, facets, arches, the clock) are cut out of the shape,
so the mark has a see-through background.

It comes in three looks:

| Look | Colours | Where |
|---|---|---|
| Light | Teal skyline on a sand tile | The app icon, and every logo in light mode |
| Tile | Ink skyline on a white tile | Small logos in dark mode: website navbar and footer, the app's loading spinner |
| Bare | Sand skyline, no tile | Large logos in dark mode: splash screen, website hero, drawer header, About page |

The silhouette is drawn by `tool/brand/silhouette.py`, from the landmark
drawings in `tool/brand/khartoum.py`. The earlier full-colour skyline
(sunset sky, gold sun, coloured rivers) is still in `khartoum.py` and in
`assets/brand/app_icon_khartoum_mix.svg`, but is no longer used.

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
| `logo_mark.svg` | The rounded icon alone (light look): avatars, small spaces |
| `logo_mark_dark.svg` | The icon on a white tile, for small spots in dark mode |
| `logo_mark_bare.svg` | The skyline alone, sand, for large spots in dark mode |
| `logo_silhouette.svg` | The skyline alone in teal, see-through: put it on anything |
| `logo_stacked_light.svg` / `_dark.svg` | Icon above the words: splash, posters (dark uses the bare look) |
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
