#!/usr/bin/env python3
"""把用户提供的「盘后」金色 logo 处理为 App Store 合规图标并同步全部 iOS 尺寸。

源文件：../盘后-logo-原始.png（2048×2048 RGBA，带圆角与投影）
处理：裁掉四周透明留白与投影 → 缩放至 1024×1024 → 四角透明区用金色渐变补足
      → 输出 RGB（无 alpha、无圆角），由 iOS 系统自行套用 squircle 圆角。
"""
import json
import pathlib

from PIL import Image

HERE = pathlib.Path(__file__).resolve().parent
APP = HERE.parent
ROOT = APP.parent
ICONSET = APP / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
SOURCE = ROOT / "盘后-logo-原始.png"
MASTER = 1024


def lerp(a, b, t):
    return tuple(int(round(x + (y - x) * t)) for x, y in zip(a, b))


def build_master():
    src = Image.open(SOURCE).convert("RGBA")
    # 主体方形边界（alpha>240 的实测范围），去掉四周透明留白与底部投影
    logo = src.crop((213, 216, 1834, 1856)).resize((MASTER, MASTER), Image.LANCZOS)

    # 圆角处透明像素用与 logo 边缘同色系的金色渐变补足，避免 Apple 遮罩后出现白角
    bg = Image.new("RGBA", (MASTER, MASTER))
    px = bg.load()
    top, bottom = (252, 226, 166), (222, 178, 108)
    for y in range(MASTER):
        c = lerp(top, bottom, y / (MASTER - 1)) + (255,)
        for x in range(MASTER):
            px[x, y] = c

    flat = Image.alpha_composite(bg, logo).convert("RGB")
    return flat


def main():
    master = build_master()
    assert master.mode == "RGB"
    contents = json.loads((ICONSET / "Contents.json").read_text(encoding="utf-8"))
    for entry in contents["images"]:
        size = entry["size"]
        px = 167 if size == "83.5x83.5" else int(float(size.split("x")[0]))
        target = px * int(entry["scale"].rstrip("x"))
        out = ICONSET / entry["filename"]
        master.resize((target, target), Image.LANCZOS).save(out, "PNG", optimize=True)
        print(f"  {entry['filename']:36s} {target}x{target}")

    root_master = ROOT / "盘后-App图标-1024.png"
    master.save(root_master, "PNG", optimize=True)
    print(f"  -> {root_master}")


if __name__ == "__main__":
    main()
