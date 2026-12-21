#!/usr/bin/env python3
"""Play Store screenshots: frames raw device captures (800x1280) with a branded
headline in English and Arabic -> PNGs (default 1080x1920; pass WxH as 3rd arg, e.g. 1320x2868 for App Store). Rendering uses headless Chrome
so Arabic shaping and right-to-left text are correct.

  python3 tool/store_screenshots/make.py <out_dir> <config.json>

config.json: [{"name": "drawer", "src": "/path/capture.png",  (or src_en / src_ar) "mask": [[x,y,w,h],...],
               "avatar": [x,y,d] | null, "en": "Headline", "ar": "العنوان", "dark": false}]
`mask` boxes are painted with the colour sampled just left of the box (hide emails);
`avatar` pastes the app's placeholder avatar over a circle (hide profile photos).
"""
import json, os, subprocess, sys, tempfile, pathlib
from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parents[2]
FONT_AR = ROOT / 'tool/brand/fonts/ReemKufi.ttf'
PLACEHOLDER = ROOT / 'assets/images/user-placeholder.png'
TEAL, TEAL_DARK, SAND, INK = '#1E6B63', '#174F49', '#F4E7CF', '#13211F'

def clean(src, mask, avatar, tmp):
    im = Image.open(src).convert('RGB')
    d = ImageDraw.Draw(im)
    for x, y, w, h in mask or []:
        d.rectangle([x, y, x + w, y + h], fill=im.getpixel((max(x - 4, 0), y + h // 2)))
    if avatar:
        # A neutral avatar (sand disc, teal head and shoulders) instead of a photo.
        x, y, dia = avatar
        S = 4
        av = Image.new('RGBA', (dia * S, dia * S), (0, 0, 0, 0))
        a = ImageDraw.Draw(av)
        a.ellipse([0, 0, dia * S - 1, dia * S - 1], fill=SAND)
        c = dia * S
        a.ellipse([c * .35, c * .22, c * .65, c * .52], fill=TEAL)
        a.pieslice([c * .2, c * .52, c * .8, c * 1.12], 180, 360, fill=TEAL)
        clip = Image.new('L', av.size, 0)
        ImageDraw.Draw(clip).ellipse([0, 0, c - 1, c - 1], fill=255)
        av.putalpha(clip)
        im.paste(av.resize((dia, dia), Image.LANCZOS), (x, y), av.resize((dia, dia), Image.LANCZOS))
    # Drop the status bar (clock/battery differ per capture) and the system nav bar.
    im = im.crop((0, 36, im.width, im.height - 72))
    out = os.path.join(tmp, os.path.basename(src))
    im.save(out)
    return out

def hero(headline, lang, W=1080, H=1920):
    rtl = lang == 'ar'
    sc = min(W / 1080, H / 1920)
    ox, oy = (W - 1080 * sc) / 2, (H - 1920 * sc) / 2
    logo = ROOT / 'assets/brand/logo_stacked_light.svg'
    return f'''<!doctype html><html lang="{lang}" dir="{'rtl' if rtl else 'ltr'}"><meta charset="utf-8">
<style>
@font-face{{font-family:Reem;src:url("file://{FONT_AR}")}}
html,body{{margin:0;width:{W}px;height:{H}px;background:linear-gradient(170deg,{SAND},#EAD7B4);overflow:hidden;
 font-family:{'Reem' if rtl else "'Noto Sans','DejaVu Sans',sans-serif"}}}
.stage{{position:absolute;left:{ox}px;top:{oy}px;width:1080px;height:1920px;transform-origin:0 0;transform:scale({sc})}}
img{{position:absolute;left:-40px;top:160px;width:1160px;height:1160px}}
h1{{position:absolute;left:0;right:0;top:1350px;margin:0;padding:0 80px;color:{TEAL_DARK};text-align:center;
 font-size:{92 if rtl else 70}px;line-height:1.3;font-weight:{500 if rtl else 800};text-wrap:balance}}
</style><div class="stage"><img src="file://{logo}"><h1>{headline}</h1></div></html>'''

def page(shot, headline, lang, dark, W=1080, H=1920):
    sc = W / 1080
    hd = H / sc                      # design height in 1080-wide units
    top = min(400, 0.2 * hd)
    fh = min(1289, hd - top - 60)
    fw = fh * 880 / 1289
    left = (1080 - fw) / 2
    top = top + max(0, (hd - top - 60 - fh) / 2)
    bg = f'linear-gradient(170deg,{TEAL_DARK},{INK})' if dark else f'linear-gradient(170deg,{TEAL},{TEAL_DARK})'
    rtl = lang == 'ar'
    return f'''<!doctype html><html lang="{lang}" dir="{'rtl' if rtl else 'ltr'}"><meta charset="utf-8">
<style>
@font-face{{font-family:Reem;src:url("file://{FONT_AR}")}}
html,body{{margin:0;width:{W}px;height:{H}px;background:{bg};overflow:hidden;
 font-family:{'Reem' if rtl else "'Noto Sans','DejaVu Sans',sans-serif"}}}
.stage{{position:absolute;left:0;top:0;width:1080px;height:{hd}px;transform-origin:0 0;transform:scale({sc})}}
h1{{margin:0;padding:{min(96, 0.05 * hd):.0f}px 80px 0;color:{SAND};text-align:center;font-size:{88 if rtl else 66}px;
 line-height:1.25;font-weight:{500 if rtl else 800};text-wrap:balance}}
.frame{{position:absolute;left:{left:.1f}px;top:{top:.1f}px;width:{fw:.1f}px;height:{fh:.1f}px;border-radius:48px;
 overflow:hidden;box-shadow:0 30px 80px rgba(0,0,0,.45),0 0 0 14px #0b1211}}
.frame img{{width:100%;height:100%;display:block}}
</style><div class="stage"><h1>{headline}</h1><div class="frame"><img src="file://{shot}"></div></div></html>'''

def main():
    out_dir, cfg = pathlib.Path(sys.argv[1]), json.load(open(sys.argv[2]))
    W, H = (map(int, sys.argv[3].lower().split('x')) if len(sys.argv) > 3 else (1080, 1920))
    out_dir.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        for i, item in enumerate(cfg, 1):
            for lang in ('en', 'ar'):
                # Optional per-language capture: src_ar / mask_ar / avatar_ar.
                g = lambda k: item.get(f'{k}_{lang}', item.get(k))
                html = os.path.join(tmp, f'{item["name"]}_{lang}.html')
                if item.get('hero'):
                    open(html, 'w').write(hero(item[lang], lang, W, H))
                else:
                    shot = clean(g('src'), g('mask'), g('avatar'), tmp)
                    open(html, 'w').write(page(shot, item[lang], lang, item.get('dark', False), W, H))
                png = out_dir / f'{i:02d}_{item["name"]}_{lang}.png'
                subprocess.run(['google-chrome', '--headless=new', '--no-sandbox', '--disable-gpu',
                                '--hide-scrollbars', '--allow-file-access-from-files',
                                '--force-device-scale-factor=1', f'--window-size={W},{H}',
                                f'--screenshot={png}', f'file://{html}'],
                               check=True, capture_output=True)
                print(png)

if __name__ == '__main__':
    main()
