# Back in 249 brand

## The logo

A painted Nubian doorway, the arched gate of a house in the north of Sudan
with its band of painted triangles. Through the open door is home: the
pyramids of Meroe at sunset, a date palm, and the Nile with a felucca on it.

Beside it, "Back in 249" (249 is Sudan's calling code) and the Arabic line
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
| `logo_mark.svg` | The doorway alone: avatars, small spaces |
| `logo_stacked_light.svg` / `_dark.svg` | Mark above the words: splash, posters |
| `logo_horizontal_light.svg` / `_dark.svg` | Mark beside the words: headers |
| `app_icon.svg` | The square app icon |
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
- The alternative Khartoum skyline icon (`tool/brand/khartoum.py`), not in
  use yet: Burj Al-Fateh, Al-Nilein Mosque, the University of Khartoum, a
  Nile-front tower and the Tuti bridge over the meeting of the two Niles.
  - Blue and gold (`assets/brand/app_icon_khartoum.svg`):
    [brand/khartoum-icon-preview.png](brand/khartoum-icon-preview.png)
  - The mix, in the doorway logo's colours (`--mix`,
    `assets/brand/app_icon_khartoum_mix.svg`):
    [brand/khartoum-mix-icon-preview.png](brand/khartoum-mix-icon-preview.png)
