"""Build 78 TopBar symbols + 2 Liquid Glass orb lenses from official SVGs via 4x Chromium render."""
import re
from io import BytesIO
from pathlib import Path

from PIL import Image
from playwright.sync_api import sync_playwright

RES = Path(__file__).resolve().parent.parent / 'Skins/OilgatePerf/@Resources'
SVG_OFFICIAL = RES / 'svg-official'
SVG_BRANDS = SVG_OFFICIAL / 'brands'
SVG_LUCIDE = SVG_OFFICIAL / 'lucide'
OUT = RES / 'icons'
SS = 4
SIZES = {'': 12, '_10': 10, '_9': 9}
BRAND = ('gemini', 'openai', 'claude', 'grok')
BRAND_SVG_MAP = {
    'gemini': 'gemini-color.svg',
    'openai': 'openai.svg',
    'claude': 'claude-color.svg',
    'grok': 'grok.svg',
    'colab': 'colab-color.svg',
}
LUCIDE_MAP = {
    'core': 'cpu.svg', 'ram': 'memory-stick.svg', 'gpu': 'fan.svg',
    'drive': 'hard-drive.svg', 'storage': 'folder.svg',
    'down': 'chevrons-down.svg', 'up': 'chevrons-up.svg', 'ping': 'wifi.svg',
    'moon': 'contrast.svg', 'tagpill': 'tag.svg', 'checker': 'grid-2x2.svg',
    'wrench': 'wrench.svg', 'speedo': 'gauge.svg', 'refresh': 'refresh-cw.svg', 'gear': 'settings.svg',
    'reel': 'film.svg', 'star': 'sparkle.svg', 'key': 'key-round.svg',
    'hourglass': 'hourglass.svg', 'clock': 'clock.svg',
}
COLORS = {
    'moon': '#FFC440', 'tagpill': '#C084FC', 'checker': '#F0F6FF',
    'wrench': '#FF5862', 'speedo': '#38CCFF', 'refresh': '#F0F6FF', 'gear': '#F0F6FF',
}
ICON_NAMES = (*LUCIDE_MAP, 'colab', 'duo', *('logo_' + name for name in BRAND))
MARGIN_RATIO = 0.14  # >=12% safety margin on all 4 sides (inner box <= 74%)
ORB_SIZE = 44        # 38px orb + 3px outer specular glow margin each side

FILTER = """
<defs>
  <filter id="halo" x="-30%" y="-30%" width="160%" height="160%" color-interpolation-filters="sRGB">
    <feMorphology in="SourceAlpha" operator="dilate" radius="2.8" result="dil"/>
    <feGaussianBlur in="dil" stdDeviation="0.7" result="blur"/>
    <feFlood flood-color="#060A14" flood-opacity="0.92" result="ink"/>
    <feComposite in="ink" in2="blur" operator="in" result="shadow"/>
    <feMerge><feMergeNode in="shadow"/><feMergeNode in="SourceGraphic"/></feMerge>
  </filter>
</defs>"""


def _extract_svg_inner(svg_text: str):
    vb_m = re.search(r'viewBox="([^"]+)"', svg_text)
    vb = vb_m.group(1) if vb_m else '0 0 24 24'
    inner = re.sub(r'^.*?<svg[^>]*>', '', svg_text, count=1, flags=re.S)
    inner = re.sub(r'</svg>\s*$', '', inner, flags=re.S)
    inner = re.sub(r'<title>.*?</title>', '', inner, flags=re.S)
    return vb, inner.strip()


def _namespace_ids(markup: str, prefix: str) -> str:
    for old_id in set(re.findall(r'\bid="([^"]+)"', markup)):
        new_id = f'{prefix}_{old_id}'
        markup = markup.replace(f'id="{old_id}"', f'id="{new_id}"')
        markup = markup.replace(f'url(#{old_id})', f'url(#{new_id})')
        markup = markup.replace(f'href="#{old_id}"', f'href="#{new_id}"')
    return markup


def _brand_svg(brand: str, x: float, y: float, box: float, uid: str) -> str:
    raw = (SVG_BRANDS / BRAND_SVG_MAP[brand]).read_text(encoding='utf-8')
    vb, inner = _extract_svg_inner(raw)
    inner = _namespace_ids(inner, f'{uid}_{brand}')
    extra = ' fill="#FFFFFF" color="#FFFFFF"' if brand in ('openai', 'grok') else ''
    return (f'<svg x="{x:.2f}" y="{y:.2f}" width="{box:.2f}" height="{box:.2f}" '
            f'viewBox="{vb}" preserveAspectRatio="xMidYMid meet"{extra}>{inner}</svg>')


def _lucide_svg(name: str, x: float, y: float, box: float, uid: str) -> str:
    raw = (SVG_LUCIDE / LUCIDE_MAP[name]).read_text(encoding='utf-8')
    vb, inner = _extract_svg_inner(raw)
    inner = _namespace_ids(inner, f'{uid}_{name}')
    color = COLORS.get(name, '#FFFFFF')
    return (f'<svg x="{x:.2f}" y="{y:.2f}" width="{box:.2f}" height="{box:.2f}" '
            f'viewBox="{vb}" preserveAspectRatio="xMidYMid meet" '
            f'fill="none" stroke="{color}" stroke-width="2.45" '
            f'stroke-linecap="round" stroke-linejoin="round">{inner}</svg>')


def symbol(name: str, width: int, side: int, uid: str) -> str:
    pad = side * MARGIN_RATIO
    box = side - 2.0 * pad
    if name in LUCIDE_MAP:
        return _lucide_svg(name, pad, pad, box, uid)
    if name == 'colab':
        return _brand_svg('colab', pad, pad, box, uid)
    if name == 'duo':
        return (_brand_svg('openai', pad * 0.65, pad, box, uid + '_l')
                + _brand_svg('claude', width - side + pad * 1.35, pad, box, uid + '_r'))
    return _brand_svg(name.removeprefix('logo_'), pad, pad, box, uid)


def atlas():
    tiles, artwork = {}, []
    gap = 3 * SS
    y = gap
    width = 0
    for suffix, size in SIZES.items():
        x = gap
        h = SS * size
        for name in ICON_NAMES:
            w = SS * (size * 2 + max(2, size // 4)) if name == 'duo' else h
            tiles[f'{name}{suffix}.png'] = (x, y, x + w, y + h)
            artwork.append(f'<g transform="translate({x} {y})" filter="url(#halo)">'
                           f'{symbol(name, w, h, f"s{size}_{name}")}</g>')
            x += w + gap
        width = max(width, x)
        y += h + gap
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{y}">{FILTER}{"".join(artwork)}</svg>'
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(headless=True)
        try:
            page = browser.new_page(viewport={'width': width, 'height': y}, offline=True)
            page.set_content('<style>body{margin:0;background:transparent}svg{display:block}</style>' + svg, wait_until='load')
            png = page.screenshot(omit_background=True)
        finally:
            browser.close()
    return Image.open(BytesIO(png)).convert('RGBA'), tiles


def build_orb_lenses(out=OUT):
    px, orb_d = ORB_SIZE * SS, 38 * SS

    def _html(light: bool) -> str:
        rim_mid = 'rgba(255,255,255,0.16)' if light else 'rgba(255,255,255,0.12)'
        rim_edge = 'rgba(240,248,255,0.22)' if light else 'rgba(255,255,255,0.20)'
        outer_glow = 'rgba(180,210,255,0.34)' if light else 'rgba(255,255,255,0.30)'
        inner_rim = 'rgba(255,255,255,0.82)' if light else 'rgba(255,255,255,0.70)'
        outer_hair = 'rgba(15,23,42,0.22)' if light else 'rgba(255,255,255,0.32)'
        top_a = '0.88' if light else '0.78'
        bot_a = '0.40' if light else '0.32'
        return f"""<!doctype html><html><head><style>
*{{box-sizing:border-box;margin:0;padding:0}}
html,body{{width:{px}px;height:{px}px;background:transparent;overflow:hidden;display:flex;align-items:center;justify-content:center}}
.orb{{position:relative;width:{orb_d}px;height:{orb_d}px;border-radius:50%;
  background:radial-gradient(circle at 50% 50%,rgba(255,255,255,0) 0%,rgba(255,255,255,0) 56%,{rim_mid} 78%,{rim_edge} 94%,rgba(255,255,255,0.06) 100%);
  box-shadow:0 0 {21*SS}px {-8*SS}px {outer_glow},inset 0 0 {5*SS}px {inner_rim},0 0 0 {0.75*SS}px {outer_hair};}}
.orb svg{{position:absolute;inset:0;width:100%;height:100%;border-radius:50%;overflow:hidden}}
</style></head><body><div class="orb"><svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg"><defs>
<filter id="liquidGlass" x="-25%" y="-25%" width="150%" height="150%" color-interpolation-filters="sRGB">
<feTurbulence type="fractalNoise" baseFrequency="0.012 0.012" numOctaves="2" seed="92" result="noise"/>
<feGaussianBlur in="noise" stdDeviation="2" result="softNoise"/>
<feDisplacementMap in="SourceGraphic" in2="softNoise" scale="85" xChannelSelector="R" yChannelSelector="G"/></filter>
<linearGradient id="topSpec" x1="15%" y1="0%" x2="85%" y2="55%"><stop offset="0%" stop-color="#FFFFFF" stop-opacity="{top_a}"/><stop offset="45%" stop-color="#FFFFFF" stop-opacity="0.34"/><stop offset="100%" stop-color="#FFFFFF" stop-opacity="0"/></linearGradient>
<linearGradient id="botCaustic" x1="20%" y1="100%" x2="85%" y2="60%"><stop offset="0%" stop-color="#C8E6FF" stop-opacity="{bot_a}"/><stop offset="100%" stop-color="#FFFFFF" stop-opacity="0"/></linearGradient>
<clipPath id="orbClip"><circle cx="50" cy="50" r="48.5"/></clipPath></defs>
<g clip-path="url(#orbClip)">
<circle cx="50" cy="50" r="44" fill="none" stroke="rgba(255,255,255,0.18)" stroke-width="5.5" filter="url(#liquidGlass)"/>
<path d="M 18 27 A 38 38 0 0 1 80 23" fill="none" stroke="url(#topSpec)" stroke-width="5.2" stroke-linecap="round"/>
<path d="M 24 16 A 43 43 0 0 1 74 15" fill="none" stroke="rgba(255,255,255,0.85)" stroke-width="1.8" stroke-linecap="round"/>
<path d="M 28 84 A 40 40 0 0 0 78 78" fill="none" stroke="url(#botCaustic)" stroke-width="3.2" stroke-linecap="round"/>
</g></svg></div></body></html>"""

    written = []
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(headless=True)
        try:
            for fname, is_light in (('orb_glass_light.png', True), ('orb_glass_night.png', False)):
                page = browser.new_page(viewport={'width': px, 'height': px}, offline=True)
                page.set_content(_html(is_light), wait_until='load')
                raw = page.screenshot(omit_background=True)
                page.close()
                im = Image.open(BytesIO(raw)).convert('RGBA').resize((ORB_SIZE, ORB_SIZE), Image.LANCZOS)
                cx = ORB_SIZE // 2
                if im.getpixel((cx, cx))[3] > 24:
                    raise ValueError(f'{fname}: center alpha too opaque')
                im.save(out / fname)
                written.append(fname)
        finally:
            browser.close()
    return written


def build(out=OUT):
    sheet, tiles = atlas()
    icons = {}
    for filename, box in tiles.items():
        tile = sheet.crop(box)
        w, h = tile.width // SS, tile.height // SS
        icon = tile.resize((w, h), Image.LANCZOS)
        for corner in ((0, 0), (0, h - 1), (w - 1, 0), (w - 1, h - 1)):
            icon.putpixel(corner, (0, 0, 0, 0))
        if icon.getchannel('A').getextrema()[1] < 200:
            raise ValueError(f'Empty or faint Chromium render for {filename}')
        icons[filename] = icon
    out.mkdir(parents=True, exist_ok=True)
    for filename, icon in icons.items():
        icon.save(out / filename)
    orbs = build_orb_lenses(out)
    return list(icons) + orbs


if __name__ == '__main__':
    print('wrote', len(build()), 'assets to', OUT, '(78 official SVG icons + 2 Liquid Glass orb lenses)')
