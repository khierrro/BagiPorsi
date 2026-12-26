"""Membuat ikon aplikasi BagiPorsi (Android + web).

Logo: tangan memegang hati, sama dengan logo di header aplikasi
(Icons.volunteer_activism_outlined, Material Icons, lisensi Apache 2.0).

Jalankan dari akar proyek (butuh Pillow):
  python tool/generate_icons.py <flutter>/bin/cache/artifacts/material_fonts/materialicons-regular.otf
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

GLYPH = chr(0xF4A9)        # Icons.volunteer_activism_outlined
GREEN = (0, 95, 74)        # sama dengan ic_launcher_background #005F4A
WHITE = (255, 255, 255, 255)
BASE = 2048


def art(font_path, fraction):
    """Logo putih di tengah kanvas transparan; sisi terpanjang = fraction."""
    font = ImageFont.truetype(font_path, BASE)
    mask = Image.new('L', (BASE * 2, BASE * 2), 0)
    ImageDraw.Draw(mask).text((BASE // 2, BASE // 2), GLYPH, font=font, fill=255)
    mask = mask.crop(mask.getbbox())
    k = BASE * fraction / max(mask.size)
    mask = mask.resize((round(mask.width * k), round(mask.height * k)), Image.LANCZOS)
    img = Image.new('RGBA', (BASE, BASE), WHITE[:3] + (0,))
    logo = Image.new('RGBA', mask.size, WHITE)
    logo.putalpha(mask)
    img.paste(logo, ((BASE - mask.width) // 2, (BASE - mask.height) // 2))
    return img


def full_icon(font_path, fraction, rounded=True):
    img = Image.new('RGBA', (BASE, BASE), GREEN + (255,))
    img.alpha_composite(art(font_path, fraction))
    if rounded:
        mask = Image.new('L', (BASE, BASE), 0)
        ImageDraw.Draw(mask).rounded_rectangle(
            [0, 0, BASE - 1, BASE - 1], radius=int(BASE * 0.22), fill=255)
        img.putalpha(mask)
    return img


def save(img, px, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.resize((px, px), Image.LANCZOS).save(path, optimize=True)
    print('tulis', path, px)


if __name__ == '__main__':
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    font = sys.argv[1]
    res = 'android/app/src/main/res'
    icon = full_icon(font, 0.62)
    # Lapisan depan adaptive icon: harus muat di lingkaran aman 66/108.
    foreground = art(font, 0.41)
    for d, px in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
        save(icon, px, f'{res}/mipmap-{d}/ic_launcher.png')
        save(foreground, px * 108 // 48, f'{res}/mipmap-{d}/ic_launcher_foreground.png')
    maskable = full_icon(font, 0.5, rounded=False)
    for px in (192, 512):
        save(icon, px, f'web/icons/Icon-{px}.png')
        save(maskable, px, f'web/icons/Icon-maskable-{px}.png')
    save(full_icon(font, 0.72), 48, 'web/favicon.png')
    save(icon, 1024, 'tool/icon_preview_1024.png')
