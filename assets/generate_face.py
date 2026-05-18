from PIL import Image, ImageDraw, ImageFont
from pathlib import Path

def generate_face(output_path: str = None) -> str:
    if output_path is None:
        output_path = str(Path(__file__).resolve().parent / "face.png")

    size = 512
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Outer glow circle
    for i in range(30, 0, -1):
        r = size // 2 - i * 2
        alpha = max(0, min(255, 40 - i * 2))
        draw.ellipse(
            [size//2 - r, size//2 - r, size//2 + r, size//2 + r],
            fill=(0, 180, 255, alpha),
        )

    # Main circle - dark blue
    draw.ellipse(
        [size//4, size//4, size*3//4, size*3//4],
        fill=(0, 40, 80, 200),
        outline=(0, 180, 255, 180),
        width=3,
    )

    # Inner highlight
    draw.ellipse(
        [size//3, size//3, size*2//3, size*2//3],
        fill=(0, 60, 120, 100),
    )

    # JARVIS text
    try:
        font = ImageFont.truetype("arial.ttf", 60)
    except Exception:
        font = ImageFont.load_default()
    bbox = draw.textbbox((0, 0), "J.A.R.V.I.S", font=font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    draw.text(
        ((size - tw) // 2, (size - th) // 2 - 10),
        "J.A.R.V.I.S",
        fill=(100, 220, 255, 220),
        font=font,
    )

    # Small subtext
    try:
        font_small = ImageFont.truetype("arial.ttf", 20)
    except Exception:
        font_small = ImageFont.load_default()
    bbox2 = draw.textbbox((0, 0), "MARK XXXIX", font=font_small)
    tw2 = bbox2[2] - bbox2[0]
    draw.text(
        ((size - tw2) // 2, size//2 + 30),
        "MARK XXXIX",
        fill=(0, 150, 200, 150),
        font=font_small,
    )

    img.save(output_path, "PNG")
    print(f"Face icon generated: {output_path}")
    return output_path

if __name__ == "__main__":
    generate_face()
