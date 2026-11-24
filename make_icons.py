"""Builds profolio.png / profolio.ico from icon_source.png (removes the grey backdrop, adds transparency)."""
from PIL import Image, ImageDraw, ImageFilter
import numpy as np

src = Image.open("icon_source.png").convert("RGB")
work = src.copy()
MARK = (255, 0, 255)
for pt in [(2, 2), (1021, 2), (2, 1021), (1021, 1021), (512, 2), (2, 512), (1021, 512), (512, 1021)]:
    ImageDraw.floodfill(work, pt, MARK, thresh=16)
arr = np.array(work)
outside = (arr[:, :, 0] == 255) & (arr[:, :, 1] == 0) & (arr[:, :, 2] == 255)
alpha = Image.fromarray(np.where(outside, 0, 255).astype("uint8"))
# keep only the biggest connected blob (drops stray pixels at the borders)
try:
    from scipy import ndimage
    lab, n = ndimage.label(np.array(alpha) > 128)
    if n > 1:
        sizes = ndimage.sum(np.ones_like(lab), lab, range(1, n + 1)); keep = 1 + int(np.argmax(sizes))
        alpha = Image.fromarray(np.where(lab == keep, 255, 0).astype("uint8"))
        alpha = Image.fromarray(ndimage.binary_fill_holes(np.array(alpha) > 0).astype("uint8") * 255)
except ImportError:
    pass
alpha = alpha.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(1.1))
out = src.convert("RGBA"); out.putalpha(alpha)
bbox = out.getbbox(); print("bbox", bbox)
out = out.crop(bbox)
side = max(out.size); sq = Image.new("RGBA", (side, side), (0, 0, 0, 0)); sq.paste(out, ((side - out.width) // 2, (side - out.height) // 2))
sq.resize((512, 512), Image.LANCZOS).save("profolio.png")
sq.resize((256, 256), Image.LANCZOS).save("profolio.ico", sizes=[(256, 256), (128, 128), (64, 64), (48, 48), (32, 32), (24, 24), (16, 16)])
print("icons ok")

# ---- installer wizard images (Inno Setup) ----
from PIL import ImageFont
def _font(size, bold=True):
    for f in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "C:/Windows/Fonts/segoeuib.ttf"):
        try: return ImageFont.truetype(f, size)
        except Exception: pass
    return ImageFont.load_default()
ic = Image.open("profolio.png")
big = Image.new("RGB", (164, 314), (245, 246, 249))
px = big.load()
for y in range(314):
    for x in range(164):
        t = y / 313; px[x, y] = (int(251 - 36 * t), int(251 - 30 * t), int(253 - 20 * t))
d = ImageDraw.Draw(big)
big.paste(ic.resize((128, 128), Image.LANCZOS), (18, 58), ic.resize((128, 128), Image.LANCZOS))
d.text((82, 212), "ProFolio", font=_font(24), fill=(31, 35, 40), anchor="mm")
d.rectangle((62, 232, 102, 235), fill=(183, 28, 63))
d.text((82, 256), "PDF viewer · editor · printer", font=_font(9), fill=(110, 118, 128), anchor="mm")
d.rectangle((0, 308, 164, 314), fill=(183, 28, 63))
big.save("wizard_big.bmp")
small = Image.new("RGB", (55, 55), (245, 246, 249)); small.paste(ic.resize((48, 48), Image.LANCZOS), (3, 3), ic.resize((48, 48), Image.LANCZOS)); small.save("wizard_small.bmp")
print("wizard images ok")

# ---- MSIX / Store tile assets ----
import os
os.makedirs("msix_assets", exist_ok=True)
def _sq(n, name):
    ic.resize((n, n), Image.LANCZOS).save(f"msix_assets/{name}")
for n, name in [(44, "Square44x44Logo.png"), (71, "Square71x71Logo.png"), (150, "Square150x150Logo.png"), (310, "Square310x310Logo.png"), (50, "StoreLogo.png")]:
    _sq(n, name)
for n in (16, 24, 32, 48, 256):
    _sq(n, f"Square44x44Logo.targetsize-{n}.png"); _sq(n, f"Square44x44Logo.targetsize-{n}_altform-unplated.png")
wide = Image.new("RGBA", (310, 150), (0, 0, 0, 0)); wide.paste(ic.resize((134, 134), Image.LANCZOS), (88, 8), ic.resize((134, 134), Image.LANCZOS)); wide.save("msix_assets/Wide310x150Logo.png")
print("msix assets ok")
