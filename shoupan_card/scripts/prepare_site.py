#!/usr/bin/env python3
"""生成 GitHub Pages 站点文件（docs/），供 App Store Connect 三个网址使用。

把中文文件名的自包含 HTML 转成干净的英文 URL，并替换上线占位符：
  docs/index.html     -> https://aurelight.github.io/aftertrade/
  docs/product.html   -> 营销网址
  docs/support.html   -> 支持网址
  docs/privacy.html   -> 隐私政策网址
"""
import pathlib
import re

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
DOCS = ROOT / "docs"
DOCS.mkdir(exist_ok=True)

APP_STORE_URL = "https://apps.apple.com/app/id6852448983"
SUPPORT_EMAIL = "aurelight@163.com"

PAGES = {
    "盘后-产品页面.html": ["index.html", "product.html"],
    "盘后-技术支持页面.html": ["support.html"],
    "盘后-隐私政策.html": ["privacy.html"],
}
LINK_MAP = {
    "盘后-产品页面.html": "product.html",
    "盘后-技术支持页面.html": "support.html",
    "盘后-隐私政策.html": "privacy.html",
}
REPLACEMENTS = {
    "___APP_STORE_URL___": APP_STORE_URL,
    "___SUPPORT_EMAIL___": SUPPORT_EMAIL,
}


def main():
    for src_name, targets in PAGES.items():
        text = (ROOT / src_name).read_text(encoding="utf-8")
        for old, new in LINK_MAP.items():
            text = text.replace(old, new)
        for old, new in REPLACEMENTS.items():
            text = text.replace(old, new)
        leftovers = set(re.findall(r"___[A-Z0-9_]+___", text))
        assert not leftovers, f"{src_name} 仍有占位符: {leftovers}"
        for target in targets:
            out = DOCS / target
            out.write_text(text, encoding="utf-8")
            print(f"  -> {out.relative_to(ROOT)}  ({len(text)} chars)")
    print("站点文件已就绪")


if __name__ == "__main__":
    main()
