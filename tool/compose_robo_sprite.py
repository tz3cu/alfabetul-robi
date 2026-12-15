from PIL import Image
from pathlib import Path

root = Path(__file__).resolve().parents[1] / "assets"
frames = sorted((root / "robo_frames").glob("frame_*.png"))
if len(frames) != 12:
    raise SystemExit(f"Expected 12 Robo animation frames, found {len(frames)}")
cell = 384
sheet = Image.new("RGBA", (cell * 4, cell * 3), (0, 0, 0, 0))
for i, path in enumerate(frames):
    image = Image.open(path).convert("RGBA")
    if image.size != (cell, cell):
        image = image.resize((cell, cell), Image.Resampling.LANCZOS)
    sheet.alpha_composite(image, ((i % 4) * cell, (i // 4) * cell))
out = root / "robo_wave.png"
sheet.save(out, optimize=True)
print(f"Created {out} ({sheet.width}x{sheet.height}) from {len(frames)} rendered 3D frames")
