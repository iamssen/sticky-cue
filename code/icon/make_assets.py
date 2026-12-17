#!/usr/bin/env python3
"""StickyCue.icon의 레이어 SVG와 icon.json을 만듭니다: python3 code/icon/make_assets.py

디자인(design/Icon.dc.html)과 같은 그림입니다. 남색 바탕 위에 포스트잇 세 장(민트·분홍·노랑)을 겹치고
오른쪽 아래에 시계를 둡니다. 바탕은 icon.json의 fill로, 나머지는 Icon Composer에서 glass로 그립니다.
캔버스는 1024×1024이고 macOS가 squircle로 잘라냅니다.
"""

import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ICON = os.path.join(HERE, "StickyCue.icon")
ASSETS = os.path.join(ICON, "Assets")

BACKGROUND = (0x34, 0x40, 0x8A)
MINT = "#8EDDB8"
PINK = "#FF9EC0"
YELLOW = "#FFD54F"
YELLOW_BAND = "#F5BF2A"
LINE = "#A8811A"
WHITE = "#FFFFFF"
NAVY = "#34408A"


def svg(body):
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">\n'
        + body
        + "\n</svg>\n"
    )


def note(transform, fill, size=500, radius=52):
    offset = 512 - size // 2
    return (
        f'  <g transform="{transform}">\n'
        f'    <rect x="{offset}" y="{offset}" width="{size}" height="{size}" rx="{radius}" fill="{fill}"/>\n'
        "  </g>"
    )


FRONT = "rotate(-3 512 512) translate(0 20)"


def front():
    """앞 포스트잇: 노랑 바탕과 조금 진한 윗단"""
    return svg(
        f'  <g transform="{FRONT}">\n'
        f'    <rect x="242" y="242" width="540" height="540" rx="56" fill="{YELLOW}"/>\n'
        f'    <path d="M298 242h428a56 56 0 0 1 56 56v40H242v-40a56 56 0 0 1 56-56z" fill="{YELLOW_BAND}"/>\n'
        "  </g>"
    )


def lines():
    """앞 포스트잇의 글줄 세 개. glass 없이 그립니다."""
    return svg(
        f'  <g transform="{FRONT}" stroke="{LINE}" stroke-opacity="0.6" stroke-width="22" stroke-linecap="round">\n'
        '    <path d="M318 426h330"/>\n'
        '    <path d="M318 500h270"/>\n'
        '    <path d="M318 574h170"/>\n'
        "  </g>"
    )


def clock():
    """오른쪽 아래의 시계: 흰 원과 남색 테·바늘"""
    return svg(
        f'  <circle cx="736" cy="738" r="128" fill="{WHITE}"/>\n'
        f'  <circle cx="736" cy="738" r="96" fill="none" stroke="{NAVY}" stroke-width="20"/>\n'
        f'  <path d="M736 738V676M736 738l44 26" fill="none" stroke="{NAVY}" stroke-width="22" stroke-linecap="round"/>\n'
        f'  <circle cx="736" cy="738" r="14" fill="{NAVY}"/>'
    )


def group(layers, translucency):
    return {
        "layers": layers,
        "shadow": {"kind": "neutral", "opacity": 0.5},
        "translucency": {"enabled": True, "value": translucency},
    }


def layer(name, glass=True, opacity=None):
    value = {"glass": glass, "image-name": f"{name}.svg", "name": name}
    if opacity is not None:
        value["opacity"] = opacity
    return value


def icon_json():
    red, green, blue = (c / 255 for c in BACKGROUND)
    return {
        "fill": {"solid": f"srgb:{red:.5f},{green:.5f},{blue:.5f},1.00000"},
        # 앞에 적은 group이 위에 그려집니다.
        "groups": [
            group([layer("clock")], 0.1),
            group([layer("lines", glass=False), layer("front")], 0.15),
            group([layer("middle", opacity=0.95)], 0.25),
            group([layer("back", opacity=0.92)], 0.3),
        ],
        "supported-platforms": {"squares": ["macOS"]},
    }


def main():
    os.makedirs(ASSETS, exist_ok=True)
    files = {
        "back.svg": svg(note("rotate(-13 512 512) translate(-46 -34)", MINT)),
        "middle.svg": svg(note("rotate(9 512 512) translate(30 -18)", PINK)),
        "front.svg": front(),
        "lines.svg": lines(),
        "clock.svg": clock(),
    }
    for old in os.listdir(ASSETS):
        if old not in files:
            os.remove(os.path.join(ASSETS, old))
    for name, content in files.items():
        with open(os.path.join(ASSETS, name), "w") as f:
            f.write(content)
    with open(os.path.join(ICON, "icon.json"), "w") as f:
        json.dump(icon_json(), f, indent=2)
        f.write("\n")
    print("\n".join(sorted(files) + ["icon.json"]))


if __name__ == "__main__":
    main()
