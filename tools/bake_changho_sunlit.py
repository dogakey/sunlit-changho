"""Bake the Sunlit Changho background: lit hanji with blurred lattice and bamboo shadows
(shallow depth of field), a soft darkened edge and crisp minute ticks.

usage: python3 tools/bake_changho_sunlit.py   (writes into resources/drawables)
"""
import math, random
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageChops

N = 454
C = N / 2
SS = 2
W = N * SS

def S(v):
    return v * SS

def radial(cx, cy, r, power=1.0):
    """0..255 mask, 255 at (cx,cy) falling to 0 at radius r."""
    m = Image.new("L", (W, W), 0)
    px = m.load()
    step = 4
    small = Image.new("L", (W // step, W // step), 0)
    sp = small.load()
    for y in range(W // step):
        for x in range(W // step):
            d = math.hypot(x * step - S(cx), y * step - S(cy)) / S(r)
            sp[x, y] = int(255 * max(0.0, 1 - d) ** power)
    return small.resize((W, W), Image.BILINEAR)

def paper(light, base, hot, cx, cy):
    img = Image.new("RGB", (W, W), base)
    img = Image.composite(Image.new("RGB", (W, W), light), img, radial(cx, cy, 420, 0.9))
    img = Image.composite(Image.new("RGB", (W, W), hot), img, radial(cx, cy, 170, 1.6))
    d = ImageDraw.Draw(img, "RGBA")
    random.seed(11)
    for _ in range(500):
        x, y = random.uniform(0, W), random.uniform(0, W)
        a = random.uniform(0, math.pi)
        l = S(random.uniform(8, 40))
        d.line([(x, y), (x + l * math.cos(a), y + l * math.sin(a))], fill=(255, 255, 255, 30), width=SS)
    return img

def lattice_mask(kind):
    m = Image.new("L", (W, W), 0)
    d = ImageDraw.Draw(m)
    if kind == "ttisal":
        for i in range(-14, 15):
            x = S(C + i * 21)
            d.rectangle([x - S(2.2), 0, x + S(2.2), W], fill=255)
        for yc in (96, 236, 376):
            for k in (-8, 0, 8):
                y = S(yc + k)
                d.rectangle([0, y - S(2.2), W, y + S(2.2)], fill=255)
        d.rectangle([S(C - 5), 0, S(C + 5), W], fill=255)
    else:  # jeongja 井
        for i in range(-8, 9):
            x = S(C + i * 46)
            d.rectangle([x - S(2.5), 0, x + S(2.5), W], fill=255)
            y = S(C + i * 46)
            d.rectangle([0, y - S(2.5), W, y + S(2.5)], fill=255)
    return m

def bamboo_mask(seed):
    random.seed(seed)
    m = Image.new("L", (W, W), 0)
    d = ImageDraw.Draw(m)
    for x0, w in ((392, 12), (430, 9)):
        d.rectangle([S(x0 - w / 2), 0, S(x0 + w / 2), W], fill=255)
        for y in range(30, 454, 92):
            d.rectangle([S(x0 - w / 2 - 2), S(y), S(x0 + w / 2 + 2), S(y + 3)], fill=0)
    for _ in range(26):
        bx, by = random.uniform(300, 440), random.uniform(20, 430)
        a = math.radians(random.uniform(150, 230))
        L, Wd = random.uniform(40, 70), random.uniform(7, 10)
        ux, uy = math.cos(a), math.sin(a)
        px, py = -uy, ux
        pts = []
        for t in [i / 10 for i in range(11)]:
            w = Wd * math.sin(math.pi * t) ** 0.7
            pts.append((bx + ux * L * t + px * w / 2, by + uy * L * t + py * w / 2))
        for t in [i / 10 for i in range(10, -1, -1)]:
            w = Wd * math.sin(math.pi * t) ** 0.7
            pts.append((bx + ux * L * t - px * w / 2, by + uy * L * t - py * w / 2))
        d.polygon([(S(x), S(y)) for x, y in pts], fill=255)
    return m

def depth_blur(m, near, far, focus_y):
    """Shallow depth of field: little blur near focus row, more blur away from it."""
    a = m.filter(ImageFilter.GaussianBlur(S(near)))
    b = m.filter(ImageFilter.GaussianBlur(S(far)))
    g = Image.linear_gradient("L").resize((W, W))
    off = int(255 * focus_y / N)
    g = g.point(lambda v: min(255, int(abs(v - off) * 2.2)))
    return Image.composite(b, a, g)

def bokeh(img, cx, cy, color, count, seed):
    random.seed(seed)
    layer = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for _ in range(count):
        r = random.uniform(8, 22)
        x = cx + random.gauss(0, 60)
        y = cy + random.gauss(0, 50)
        d.ellipse([S(x - r), S(y - r), S(x + r), S(y + r)], fill=color + (random.randint(18, 40),))
    layer = layer.filter(ImageFilter.GaussianBlur(S(2)))
    return Image.alpha_composite(img.convert("RGBA"), layer).convert("RGB")

def vignette(img, strength):
    v = radial(C, C, 330, 0.8)
    v = ImageChops.invert(v).point(lambda x: int(x * strength))
    return Image.composite(Image.new("RGB", (W, W), (40, 28, 18)), img, v)

def soft_shadow(draw_fn, offset=(3, 4), blur=3, alpha=110):
    m = Image.new("L", (W, W), 0)
    draw_fn(ImageDraw.Draw(m), 255)
    m = m.transform((W, W), Image.AFFINE, (1, 0, -S(offset[0]), 0, 1, -S(offset[1])))
    return m.filter(ImageFilter.GaussianBlur(S(blur))).point(lambda v: v * alpha // 255)

def hand_poly(ang_deg, length, width, tail):
    a = math.radians(ang_deg - 90)
    ux, uy = math.cos(a), math.sin(a)
    px, py = -uy, ux
    pts = [(-tail, 0), (-tail + 6, width * 0.32), (length * 0.32, width / 2), (length * 0.78, width * 0.3),
           (length, 0), (length * 0.78, -width * 0.3), (length * 0.32, -width / 2), (-tail + 6, -width * 0.32)]
    return [(S(C + t * ux + w * px), S(C + t * uy + w * py)) for t, w in pts]


OUT = Path(__file__).resolve().parent.parent / "resources" / "drawables"
INK = (26, 22, 20)


def background():
    base, light, hot, shadow_col = (226, 218, 198), (248, 244, 228), (255, 253, 242), (78, 82, 62)
    img = paper(light, base, hot, 227, 90)
    lm = depth_blur(lattice_mask("jeongja"), 1.6, 8, 200).point(lambda v: int(v * 0.42))
    em = depth_blur(bamboo_mask(9), 2.1, 4, 200).point(lambda v: int(v * 0.62))
    img = Image.composite(Image.new("RGB", (W, W), shadow_col), img, ImageChops.lighter(lm, em))
    img = bokeh(img, 227, 90, (255, 250, 230), 14, 5)
    img = vignette(img, 0.32)
    d = ImageDraw.Draw(img)
    for i in range(60):
        a = math.radians(i * 6 - 90)
        big = i % 5 == 0
        r0, r1 = (204, 222) if big else (214, 222)
        w = 4.5 if i % 15 == 0 else (3 if big else 1.2)
        d.line([(S(C + r0 * math.cos(a)), S(C + r0 * math.sin(a))), (S(C + r1 * math.cos(a)), S(C + r1 * math.sin(a)))],
               fill=INK, width=max(1, int(S(w))))
    img = img.resize((N, N), Image.LANCZOS)
    mask = Image.new("L", (N, N), 0)
    ImageDraw.Draw(mask).ellipse([0, 0, N - 1, N - 1], fill=255)
    out = Image.new("RGB", (N, N), (0, 0, 0))
    out.paste(img, (0, 0), mask)
    return out


def launcher_icon(bg):
    ic = bg.resize((70, 70), Image.LANCZOS).convert("RGBA")
    d = ImageDraw.Draw(ic)
    # scroll and seal, simplified at icon size
    d.rectangle([44, 20, 52, 46], fill=(246, 241, 228), outline=(31, 35, 40))
    d.rectangle([43, 18, 53, 20], fill=(31, 35, 40))
    d.rectangle([42, 46, 54, 48], fill=(31, 35, 40))
    d.rounded_rectangle([19, 37, 26, 49], radius=1, fill=(240, 80, 30))
    d.line([(35, 35), (22, 25)], fill=(26, 22, 20), width=3)
    d.line([(35, 35), (58, 21)], fill=(26, 22, 20), width=2)
    m = Image.new("L", (70, 70), 0)
    ImageDraw.Draw(m).ellipse([0, 0, 69, 69], fill=255)
    ic.putalpha(m)
    return ic


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    bg = background()
    bg.save(OUT / "bg_changho.png")
    launcher_icon(bg).save(OUT / "launcher_icon.png")
    print("ok", OUT)
