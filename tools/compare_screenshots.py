#!/usr/bin/env python3
"""Create a normalized overlay and pixel-difference image for two screenshots."""
from __future__ import annotations
import argparse, json
from pathlib import Path
from PIL import Image, ImageChops, ImageEnhance, ImageStat

def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("reference", type=Path)
    parser.add_argument("current", type=Path)
    parser.add_argument("--out", type=Path, default=Path("artifacts/visual/comparison"))
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    ref = Image.open(args.reference).convert("RGB")
    cur = Image.open(args.current).convert("RGB")
    # Fit both into a common canvas without distorting their aspect ratios.
    width, height = max(ref.width, cur.width), max(ref.height, cur.height)
    def fit(image: Image.Image) -> Image.Image:
        scale = min(width / image.width, height / image.height)
        size = (round(image.width * scale), round(image.height * scale))
        resized = image.resize(size, Image.Resampling.LANCZOS)
        canvas = Image.new("RGB", (width, height), (24, 24, 24))
        canvas.paste(resized, ((width-size[0])//2, (height-size[1])//2))
        return canvas
    a, b = fit(ref), fit(cur)
    Image.blend(a, b, 0.5).save(args.out / "overlay-50.png")
    diff = ImageChops.difference(a, b)
    ImageEnhance.Contrast(diff).enhance(3.0).save(args.out / "difference.png")
    stat = ImageStat.Stat(diff)
    report = {
        "reference": str(args.reference), "current": str(args.current),
        "reference_dimensions": list(ref.size), "current_dimensions": list(cur.size),
        "comparison_canvas": [width, height],
        "mean_absolute_difference_rgb": [round(v, 4) for v in stat.mean],
        "note": "Pixel difference is only meaningful after matching screen, version, orientation, scale and crop."
    }
    (args.out / "metrics.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps(report, indent=2))

if __name__ == "__main__":
    main()
