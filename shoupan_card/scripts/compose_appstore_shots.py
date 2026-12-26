#!/usr/bin/env python3
"""把采集到的原始屏合成 App Store 尺寸的成图。

用法：
    python3 scripts/compose_appstore_shots.py                # 出 1290x2796（6.7"）
    SIZE=1320x2868 python3 scripts/compose_appstore_shots.py # 出 1320x2868（6.9"）
    SIZE=1242x2688 python3 scripts/compose_appstore_shots.py # 出 1242x2688（6.5"）

输入：../screenshots/appstore/raw-<lang>-<screen>.png
输出：../screenshots/appstore/<nn>-<screen>[-en].png

版式（6 张一套，视觉统一）：
    顶部大字标题（App 自带的 Noto Serif SC，和卡片排版同源）
    一行浅色副标题 + 一枚情绪色短横线
    居中手机画面（圆角 + 柔影），底部留白
"""
import os
import pathlib
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

# ---------------------------------------------------------------- 画布与文案

SIZE = os.environ.get("SIZE", "1290x2796")
CANVAS_W, CANVAS_H = (int(v) for v in SIZE.lower().split("x"))

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
SRC_DIR = pathlib.Path(os.environ.get("SRC_DIR", ROOT / "screenshots" / "appstore"))
OUT_DIR = pathlib.Path(os.environ.get("OUT_DIR", SRC_DIR))
OUT_DIR.mkdir(parents=True, exist_ok=True)

# 情绪色（取自 App 的 5 档体感色）：既是标题下那枚短横线，也是背景底色
ACCENTS = {
    "mood": "#4E8069",
    "quick": "#B26F63",
    "wizard": "#8B8272",
    "card": "#3C7055",
    "wheel": "#7B7267",
    "privacy": "#4E8069",
}

# 每屏背景（比 App 自身的纸色 #F4EFE6 再沉一档，手机屏才不会融进背景）
BACKDROPS = {
    "mood": ("#DDE4D8", "#E9EDE3"),
    "quick": ("#E8D9D3", "#F0E6E1"),
    "wizard": ("#E4DDCB", "#EFE9DB"),
    "card": ("#DCE5DA", "#E9EFE6"),
    "wheel": ("#E0DAC9", "#EDE7D8"),
    "privacy": ("#DFE3D6", "#ECEFE6"),
}

# 每屏：主标题 + 副标题（中文 / 英文）
COPY = {
    "mood": {
        "zh": ("今天，你是什么感觉？", "先给自己一个词"),
        "en": ("How does today feel?", "Give it one word"),
    },
    "quick": {
        "zh": ("手痒了，3 秒记一笔", "冲动和行动，分开记"),
        "en": ("Log an urge in 3 seconds", "Impulse and action, separately"),
    },
    "wizard": {
        "zh": ("收盘后，5 个问题", "答不上来就跳过"),
        "en": ("5 questions after the close", "Skip anything you cannot answer"),
    },
    "card": {
        "zh": ("一张盘后卡，记下今天的纪律", "不记盈亏，不接行情"),
        "en": ("One card a day of discipline", "No P&L, no market data"),
    },
    "wheel": {
        "zh": ("一年情绪，看得见", "手痒在什么时候最凶"),
        "en": ("A year of moods, at a glance", "When the urge hits hardest"),
    },
    "privacy": {
        "zh": ("免费，数据只在本机", "无账号 · 无网络 · 无 SDK"),
        "en": ("Free, and it never leaves your phone", "No account · No network · No SDK"),
    },
}

ORDER = ["mood", "quick", "wizard", "card", "wheel", "privacy"]

# ---------------------------------------------------------------- 字体

FONT_DIR = ROOT / "shoupan_card" / "assets" / "fonts"
SERIF = FONT_DIR / "ShoupanSerif-SemiBold.otf"          # Noto Serif SC SemiBold
SANS = "/System/Library/Fonts/Hiragino Sans GB.ttc"      # index 0 = W3

INK = (36, 31, 26)          # Paper.ink
INK2 = (110, 101, 90)       # 比 Paper.ink2 再深一点，压在浅底上更清楚


def hexrgb(s):
    s = s.lstrip("#")
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))


def serif(size):
    return ImageFont.truetype(str(SERIF), size)


def sans(size):
    return ImageFont.truetype(SANS, size, index=0)


# ---------------------------------------------------------------- 排版工具

def text_width(draw, text, font, tracking=0):
    if not text:
        return 0
    w = draw.textlength(text, font=font)
    return w + tracking * (len(text) - 1)


def draw_tracked(draw, xy, text, font, fill, tracking=0):
    """带字距的居中绘制（Pillow 没有原生字距，这里逐字排）。"""
    total = text_width(draw, text, font, tracking)
    x = xy[0] - total / 2
    for ch in text:
        draw.text((x, xy[1]), ch, font=font, fill=fill)
        x += draw.textlength(ch, font=font) + tracking
    return total


def fit_font(draw, text, path, index, start, low, max_w):
    """逐级缩小字号直到一行放得下。"""
    size = start
    while size > low:
        font = ImageFont.truetype(path, size, index=index) if index is not None \
            else ImageFont.truetype(path, size)
        if text_width(draw, text, font) <= max_w:
            return font
        size -= 2
    return ImageFont.truetype(path, size, index=index) if index is not None \
        else ImageFont.truetype(path, size)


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
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1],
                                           radius=radius, fill=255)
    return mask


# ---------------------------------------------------------------- 合成

def compose(raw_path, out_path, screen, lang):
    src = Image.open(raw_path).convert("RGB")
    headline, sub = COPY[screen][lang]

    top_hex, bot_hex = BACKDROPS.get(screen, ("#E4DDCB", "#EFE9DB"))
    canvas = gradient((CANVAS_W, CANVAS_H), hexrgb(top_hex), hexrgb(bot_hex))
    draw = ImageDraw.Draw(canvas)

    # ---- 顶部文案
    text_max = CANVAS_W - 230
    h_font = fit_font(draw, headline, str(SERIF), None, 86, 40, text_max)
    s_font = fit_font(draw, sub, SANS, 0, 37, 20, text_max)

    head_box = h_font.getbbox(headline)
    head_h = head_box[3] - head_box[1]
    head_y = 122
    draw.text((CANVAS_W / 2, head_y), headline, font=h_font, fill=INK, anchor="ma")

    sub_y = head_y + head_h + 36
    draw_tracked(draw, (CANVAS_W / 2, sub_y), sub, s_font, INK2, tracking=3)

    sub_box = s_font.getbbox(sub)
    rule_y = sub_y + (sub_box[3] - sub_box[1]) + 34
    accent = ACCENTS.get(screen, "#8B8272")
    draw.rounded_rectangle([CANVAS_W / 2 - 48, rule_y, CANVAS_W / 2 + 48, rule_y + 6],
                           radius=3, fill=hexrgb(accent))

    # ---- 手机画面：从装饰线往下顶满，只留底部一点余量
    frame_top = rule_y + 84
    frame_bottom = CANVAS_H - 92
    frame_h = frame_bottom - frame_top
    frame_w = int(frame_h * src.width / src.height)
    max_w = int(CANVAS_W * 0.84)
    if frame_w > max_w:
        frame_w = max_w
        frame_h = int(frame_w * src.height / src.width)
    frame_x = (CANVAS_W - frame_w) // 2
    frame_y = frame_top + (frame_bottom - frame_top - frame_h) // 2

    shot = src.resize((frame_w, frame_h), Image.LANCZOS)

    radius = int(frame_w * 0.072)
    mask = rounded_mask((frame_w, frame_h), radius)

    # 柔影：整体放大一圈再模糊，只向下偏一点，避免边缘露出硬边
    blur = int(frame_w * 0.045)
    pad = int(blur * 1.4)
    shadow = Image.new("RGBA", (frame_w + pad * 2, frame_h + pad * 2), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [pad, pad, pad + frame_w - 1, pad + frame_h - 1],
        radius=radius + pad, fill=(74, 62, 48, 110))
    shadow = shadow.filter(ImageFilter.GaussianBlur(blur))
    canvas.paste(shadow, (frame_x - pad, frame_y - pad + int(frame_w * 0.012)), shadow)
    canvas.paste(shot, (frame_x, frame_y), mask)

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
            out = OUT_DIR / f"{idx:02d}-{screen}{suffix}.png"
            size = compose(raw, out, screen, lang)
            made.append(out)
            print(f"  → {out.name}  {size[0]}x{size[1]}")
    print(f"共 {len(made)} 张")
    return 0 if made else 1


if __name__ == "__main__":
    sys.exit(main())
