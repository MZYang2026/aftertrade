#!/usr/bin/env python3
"""合成 App Store Connect 补充素材：

1) 横屏 App 预览与截屏 2556×1179（中英各 6 张）
   -> ../screenshots/appstore/landscape-2556x1179/
2) 产品页面标题与搜索结果 3840×1646（中英各 1 张，PNG RGB 无 alpha）
   -> ../screenshots/appstore/creative-3840x1646/

视觉沿用 compose_appstore_shots.py 的纸色渐变、衬线大字、情绪色短线与圆角柔影。
标题图严格遵循 Apple 官方安全区：1646×661 @ (x:1097, y:493)。
"""
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
SRC_DIR = ROOT / "screenshots" / "appstore"
LAND_DIR = SRC_DIR / "landscape-2556x1179"
CREATIVE_DIR = SRC_DIR / "creative-3840x1646"
LAND_DIR.mkdir(parents=True, exist_ok=True)
CREATIVE_DIR.mkdir(parents=True, exist_ok=True)

FONT_DIR = ROOT / "shoupan_card" / "assets" / "fonts"
SERIF = FONT_DIR / "ShoupanSerif-SemiBold.otf"
SANS = "/System/Library/Fonts/Hiragino Sans GB.ttc"
LOGO = ROOT / "盘后-App图标-1024.png"

INK = (36, 31, 26)
INK2 = (110, 101, 90)
ACCENTS = {
    "mood": "#4E8069",
    "quick": "#B26F63",
    "wizard": "#8B8272",
    "card": "#3C7055",
    "wheel": "#7B7267",
    "privacy": "#4E8069",
}
BACKDROPS = {
    "mood": ("#DDE4D8", "#E9EDE3"),
    "quick": ("#E8D9D3", "#F0E6E1"),
    "wizard": ("#E4DDCB", "#EFE9DB"),
    "card": ("#DCE5DA", "#E9EFE6"),
    "wheel": ("#E0DAC9", "#EDE7D8"),
    "privacy": ("#DFE3D6", "#ECEFE6"),
}
# 中文主标题用 | 标出语义断点，避免孤字换行
COPY = {
    "mood": {
        "zh": ("今天，|你是什么感觉？", "先给自己一个词"),
        "en": ("How does today feel?", "Give it one word"),
    },
    "quick": {
        "zh": ("手痒了，|3 秒记一笔", "冲动和行动，分开记"),
        "en": ("Log an urge in 3 seconds", "Impulse and action, separately"),
    },
    "wizard": {
        "zh": ("收盘后，|5 个问题", "答不上来就跳过"),
        "en": ("5 questions after the close", "Skip anything you cannot answer"),
    },
    "card": {
        "zh": ("一张盘后卡，|记下今天的纪律", "不记盈亏，不接行情"),
        "en": ("One card a day of discipline", "No P&L, no market data"),
    },
    "wheel": {
        "zh": ("一年情绪，|看得见", "手痒在什么时候最凶"),
        "en": ("A year of moods, at a glance", "When the urge hits hardest"),
    },
    "privacy": {
        "zh": ("免费，|数据只在本机", "无账号 · 无网络 · 无 SDK"),
        "en": ("Free, and it never leaves your phone", "No account · No network · No SDK"),
    },
}
ORDER = ["mood", "quick", "wizard", "card", "wheel", "privacy"]

# 标题图（产品页面标题 21:9）文案
TITLE_COPY = {
    "zh": ("管不住手的时候，|先记一笔", "只记情绪与纪律 · 不记盈亏 · 不接行情"),
    "en": ("Write it down before you act", "Mood and discipline only · No P&L · No market data"),
}
# 从 1320×2868 原始屏中裁出的盘后卡主体（含卡片柔影边缘）
CARD_CROP = (285, 675, 1035, 1975)


def hexrgb(s):
    s = s.lstrip("#")
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))


def serif(size):
    return ImageFont.truetype(str(SERIF), size)


def sans(size):
    return ImageFont.truetype(SANS, size, index=0)


def text_width(draw, text, font, tracking=0):
    if not text:
        return 0
    return draw.textlength(text, font=font) + tracking * max(len(text) - 1, 0)


def draw_tracked(draw, xy, text, font, fill, tracking=0, anchor="la"):
    total = text_width(draw, text, font, tracking)
    x = xy[0] - total / 2 if anchor.startswith("m") else xy[0]
    for ch in text:
        draw.text((x, xy[1]), ch, font=font, fill=fill, anchor="la")
        x += draw.textlength(ch, font=font) + tracking
    return total


def wrap_lines(draw, text, font, max_w, max_lines=2):
    """按语义断点 | 或英文词边界换行；宁可多一行也不丢字。"""
    if "|" in text:
        return [p.strip() for p in text.split("|")]
    if text_width(draw, text, font) <= max_w:
        return [text]
    lines, cur = [], ""
    for word in text.split(" "):
        trial = (cur + " " + word) if cur else word
        if text_width(draw, trial, font) <= max_w or not cur:
            cur = trial
        else:
            lines.append(cur)
            cur = word
    if cur:
        lines.append(cur)
    return lines


def fit_font(draw, text, font_fn, start, low, max_w, max_lines=2):
    """逐级缩小字号，直到所有文本完整落在 max_lines 行内。"""
    size = start
    while size > low:
        font = font_fn(size)
        lines = wrap_lines(draw, text, font, max_w, max_lines)
        if all(text_width(draw, ln, font) <= max_w for ln in lines) and len(lines) <= max_lines:
            return font, lines
        size -= 2
    font = font_fn(size)
    return font, wrap_lines(draw, text, font, max_w, max_lines)


def gradient(size, top, bottom):
    w, h = size
    grad = Image.new("RGB", (1, h))
    px = grad.load()
    for y in range(h):
        t = y / max(h - 1, 1)
        px[0, y] = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
    return grad.resize((w, h), Image.BILINEAR)


def rounded_mask(size, radius):
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return mask


def paste_with_shadow(canvas, img, xy, radius, blur_ratio=0.035, opacity=110, dy_ratio=0.012):
    """把 img 以圆角 + 柔影贴到 canvas 上。"""
    w, h = img.size
    blur = max(8, int(w * blur_ratio))
    pad = int(blur * 1.5)
    shadow = Image.new("RGBA", (w + pad * 2, h + pad * 2), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [pad, pad, pad + w - 1, pad + h - 1],
        radius=radius + pad, fill=(74, 62, 48, opacity))
    shadow = shadow.filter(ImageFilter.GaussianBlur(blur))
    x, y = xy
    canvas.paste(shadow, (x - pad, y - pad + int(w * dy_ratio)), shadow)
    canvas.paste(img, (x, y), rounded_mask((w, h), radius))


def brand_mark(size):
    """小尺寸圆角 logo（RGB，无 alpha）。"""
    im = Image.open(LOGO).convert("RGB").resize((size, size), Image.LANCZOS)
    return im


def compose_landscape(raw_path, out_path, screen, lang, idx):
    """2556×1179：左文案 + 右侧竖屏实机画面，横版 App Store 截屏。"""
    W, H = 2556, 1179
    src = Image.open(raw_path).convert("RGB")
    headline, sub = COPY[screen][lang]
    top_hex, bot_hex = BACKDROPS.get(screen, ("#E4DDCB", "#EFE9DB"))
    canvas = gradient((W, H), hexrgb(top_hex), hexrgb(bot_hex))
    draw = ImageDraw.Draw(canvas)

    # 右侧辅助色带（仅氛围，不承载关键信息）
    accent = hexrgb(ACCENTS.get(screen, "#8B8272"))
    band = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(band).ellipse([1680, -260, 2860, 1440], fill=accent + (26,))
    canvas.paste(band, (0, 0), band)
    draw = ImageDraw.Draw(canvas)

    # 左侧文案区
    left = 150
    text_max = 1380
    h_font, lines = fit_font(draw, headline, serif, 132, 48, text_max, 2)
    s_font = sans(46)
    while text_width(draw, sub, s_font) > text_max and s_font.size > 28:
        s_font = sans(s_font.size - 2)

    # 序号 + 情绪短线
    num = f"{idx:02d} / 06"
    n_font = sans(30)
    draw_tracked(draw, (left, 152), num, n_font, INK2, tracking=4)
    draw.rounded_rectangle([left, 210, left + 108, 218], radius=4, fill=accent)

    # 主标题（最多 2 行）
    y = 272
    line_h = int(h_font.size * 1.22)
    for ln in lines:
        draw.text((left, y), ln, font=h_font, fill=INK, anchor="la")
        y += line_h

    # 副标题
    y += 26
    draw_tracked(draw, (left, y), sub, s_font, INK2, tracking=2)

    # 左下角小 logo + 品牌字样
    mark = brand_mark(66)
    canvas.paste(mark, (left, H - 150), rounded_mask((66, 66), 14))
    brand = "盘后 · 交易情绪日记" if lang == "zh" else "AfterTrade · Trading Mood Journal"
    draw.text((left + 88, H - 136), brand, font=sans(32), fill=INK2, anchor="la")

    # 右侧手机画面：高约 1010，居中
    frame_h = 1060
    frame_w = int(frame_h * src.width / src.height)
    frame_x = 2556 - 130 - frame_w
    frame_y = (H - frame_h) // 2
    shot = src.resize((frame_w, frame_h), Image.LANCZOS)
    paste_with_shadow(canvas, shot, (frame_x, frame_y), radius=int(frame_w * 0.072))

    canvas.save(out_path, "PNG")
    return canvas.size


def extract_card(raw_path):
    """从整屏截图中裁出盘后卡主体。"""
    return Image.open(raw_path).convert("RGB").crop(CARD_CROP)


def compose_creative(lang, out_path):
    """3840×1646 产品页面标题与搜索结果图（PNG RGB 无 alpha）。

    Apple Art Safe Area: 1646×661 @ (x:1097, y:493)。
    关键文案与卡面全部收敛于安全区内；辅助区域只放渐变与淡淡氛围图形。
    """
    W, H = 3840, 1646
    SX, SY, SW, SH = 1097, 493, 1646, 661
    headline, sub = TITLE_COPY[lang]
    top_hex, bot_hex = BACKDROPS["card"]
    canvas = gradient((W, H), hexrgb(top_hex), hexrgb(bot_hex))
    draw = ImageDraw.Draw(canvas)

    accent = hexrgb(ACCENTS["card"])

    # 辅助图案区域：大圆弧与柔和色块，填满画布但不承载信息
    aux = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ad = ImageDraw.Draw(aux)
    ad.ellipse([-320, -420, 1280, 1380], fill=(255, 255, 255, 42))
    ad.ellipse([2900, 260, 4400, 1760], fill=accent + (30,))
    ad.rounded_rectangle([120, 1400, 3720, 1410], radius=5, fill=accent + (45,))
    canvas.paste(aux, (0, 0), aux)
    draw = ImageDraw.Draw(canvas)

    # 安全区内：左侧文案 + 右侧盘后卡
    safe_left = SX + 40
    safe_right = SX + SW - 40
    text_max = 1040
    h_font, lines = fit_font(draw, headline, serif, 118, 52, text_max, 2)
    s_font = sans(42)
    while text_width(draw, sub, s_font) > text_max and s_font.size > 24:
        s_font = sans(s_font.size - 2)

    y = SY + 36
    # 情绪色短线（安全区左上）
    draw.rounded_rectangle([safe_left, y, safe_left + 118, y + 9], radius=4, fill=accent)
    y += 44

    line_h = int(h_font.size * 1.24)
    for ln in lines:
        draw.text((safe_left, y), ln, font=h_font, fill=INK, anchor="la")
        y += line_h

    y += 14
    draw_tracked(draw, (safe_left, y), sub, s_font, INK2, tracking=1)

    # 小 logo 放安全区左下（与主文案同属安全区）
    mark = brand_mark(58)
    canvas.paste(mark, (safe_left, SY + SH - 58 - 28), rounded_mask((58, 58), 12))

    # 右侧盘后卡主体：高 600，位于安全区内
    card = extract_card(SRC_DIR / f"raw-{lang}-card.png")
    card_h = 620
    card_w = int(card_h * card.width / card.height)
    card = card.resize((card_w, card_h), Image.LANCZOS)
    card_x = safe_right - card_w
    card_y = SY + (SH - card_h) // 2
    paste_with_shadow(canvas, card, (card_x, card_y), radius=int(card_w * 0.045),
                      blur_ratio=0.03, opacity=95, dy_ratio=0.01)

    canvas.save(out_path, "PNG")
    return canvas.size


def main():
    made = []
    for idx, screen in enumerate(ORDER, start=1):
        for lang in ("zh", "en"):
            raw = SRC_DIR / f"raw-{lang}-{screen}.png"
            if not raw.exists():
                print(f"  ! 缺 {raw.name}，跳过")
                continue
            suffix = "" if lang == "zh" else "-en"
            out = LAND_DIR / f"{idx:02d}-{screen}{suffix}.png"
            size = compose_landscape(raw, out, screen, lang, idx)
            made.append(out)
            print(f"  → {out.relative_to(ROOT)}  {size[0]}x{size[1]}")

    for lang, suffix in (("zh", "zh"), ("en", "en")):
        out = CREATIVE_DIR / f"title-search-{suffix}.png"
        size = compose_creative(lang, out)
        made.append(out)
        print(f"  → {out.relative_to(ROOT)}  {size[0]}x{size[1]}")

    # 校验全部输出：尺寸正确、RGB 无 alpha
    for p in made:
        im = Image.open(p)
        assert im.mode == "RGB", f"{p.name} 非 RGB: {im.mode}"
        if p.parent == LAND_DIR:
            assert im.size == (2556, 1179), (p.name, im.size)
        else:
            assert im.size == (3840, 1646), (p.name, im.size)
    print(f"共 {len(made)} 张，尺寸与 RGB 校验通过")
    return 0


if __name__ == "__main__":
    sys.exit(main())
