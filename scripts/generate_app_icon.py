import json
import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter


def lerp_color(c1, c2, t):
    return tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(3))


def main():
    root = Path(__file__).resolve().parent.parent
    assets_dir = root / "Sources" / "MadarApp" / "Resources" / "Assets.xcassets"
    appicon_dir = assets_dir / "AppIcon.appiconset"
    appicon_dir.mkdir(parents=True, exist_ok=True)

    # Root Assets.xcassets Contents.json
    (assets_dir / "Contents.json").write_text(
        json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2) + "\n",
        encoding="utf-8",
    )

    # Supersample at 2048x2048 then downsample to 1024x1024 for razor-sharp anti-aliasing
    S = 2048
    cx, cy = S / 2.0, S / 2.0
    max_r = math.hypot(cx, cy)

    # 1. Smooth radial gradient background (Royal Midnight Sapphire)
    bg = Image.new("RGB", (S, S), (6, 17, 36))
    px = bg.load()
    c_inner = (18, 49, 102)   # #123166
    c_mid = (10, 29, 64)      # #0A1D40
    c_outer = (5, 13, 30)     # #050D1E
    for y in range(S):
        dy = y - cy * 0.92
        for x in range(S):
            dx = x - cx
            d = math.hypot(dx, dy) / (S * 0.68)
            t = min(1.0, max(0.0, d))
            if t < 0.45:
                px[x, y] = lerp_color(c_inner, c_mid, t / 0.45)
            else:
                px[x, y] = lerp_color(c_mid, c_outer, (t - 0.45) / 0.55)

    # Subtle ambient golden halo behind orbital rings
    halo = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    hd.ellipse([cx - 520, cy - 520, cx + 520, cy + 520], fill=(212, 175, 55, 28))
    halo = halo.filter(ImageFilter.GaussianBlur(radius=140))
    canvas = Image.alpha_composite(bg.convert("RGBA"), halo)

    # 2. Concentric brushed-gold orbital arcs (symbolizing daily orbit, focus & clarity)
    overlay = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)

    # Outer subtle orbit ring
    r1 = 680
    draw.ellipse([cx - r1, cy - r1, cx + r1, cy + r1], outline=(212, 175, 55, 68), width=8)
    draw.arc([cx - r1, cy - r1, cx + r1, cy + r1], start=210, end=25, fill=(242, 212, 121, 225), width=18)

    # Tilted elliptical orbit 1
    ell1 = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ed1 = ImageDraw.Draw(ell1)
    ed1.ellipse([cx - 610, cy - 390, cx + 610, cy + 390], outline=(229, 193, 88, 175), width=14)
    ell1 = ell1.rotate(-28, resample=Image.Resampling.BICUBIC)
    overlay = Image.alpha_composite(overlay, ell1)

    # Tilted elliptical orbit 2 (mirror counterbalance)
    ell2 = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ed2 = ImageDraw.Draw(ell2)
    ed2.ellipse([cx - 580, cy - 350, cx + 580, cy + 350], outline=(146, 184, 240, 95), width=10)
    ell2 = ell2.rotate(32, resample=Image.Resampling.BICUBIC)
    overlay = Image.alpha_composite(overlay, ell2)

    draw = ImageDraw.Draw(overlay)
    # Inner precision focus ring
    r2 = 340
    draw.ellipse([cx - r2, cy - r2, cx + r2, cy + r2], outline=(245, 220, 138, 235), width=20)
    r3 = 260
    draw.ellipse([cx - r3, cy - r3, cx + r3, cy + r3], outline=(212, 175, 55, 90), width=6)

    # Center luminous balance core (sphere with soft gold rim — zero AI sparkles)
    core_r = 112
    for step in range(core_r, 0, -1):
        t = 1.0 - (step / core_r)
        col = lerp_color((201, 159, 44), (255, 241, 189), t ** 0.75)
        draw.ellipse([cx - step, cy - step, cx + step, cy + step], fill=col + (255,))

    # Orbital satellite pearl on upper-right outer ring (~35 degrees up)
    sat_angle = math.radians(-38)
    sx = cx + r1 * math.cos(sat_angle)
    sy = cy + r1 * math.sin(sat_angle)
    draw.ellipse([sx - 54, sy - 54, sx + 54, sy + 54], fill=(246, 224, 150, 55))
    draw.ellipse([sx - 30, sy - 30, sx + 30, sy + 30], fill=(252, 236, 176, 255))

    # Secondary smaller node opposite side
    sat2_angle = math.radians(142)
    s2x = cx + r2 * math.cos(sat2_angle)
    s2y = cy + r2 * math.sin(sat2_angle)
    draw.ellipse([s2x - 20, s2y - 20, s2x + 20, s2y + 20], fill=(235, 200, 98, 240))

    final_rgba = Image.alpha_composite(canvas, overlay)
    final_rgb = final_rgba.convert("RGB").resize((1024, 1024), Image.Resampling.LANCZOS)

    out_path = appicon_dir / "AppIcon-1024.png"
    final_rgb.save(out_path, format="PNG", optimize=True)

    # Universal iOS 1024x1024 AppIcon Contents.json (Xcode 14+)
    (appicon_dir / "Contents.json").write_text(
        json.dumps(
            {
                "images": [
                    {
                        "filename": "AppIcon-1024.png",
                        "idiom": "universal",
                        "platform": "ios",
                        "size": "1024x1024",
                    }
                ],
                "info": {"author": "xcode", "version": 1},
            },
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )

    verify = Image.open(out_path)
    print(f"Generated {out_path} -> size={verify.size}, mode={verify.mode}")
    assert verify.size == (1024, 1024)
    assert verify.mode == "RGB"


if __name__ == "__main__":
    main()
