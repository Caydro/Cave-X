import os
from PIL import Image

src_path = r"C:/Users/caydr/.gemini/antigravity/brain/a53eef37-3587-488c-ac55-1660b2f6add2/.user_uploaded/media_1796063420121_1c91589f.jpg"
res_dir = r"E:/My Cave/cave_x/android/app/src/main/res"
assets_dir = r"E:/My Cave/cave_x/assets/images"

os.makedirs(assets_dir, exist_ok=True)

img = Image.open(src_path).convert("RGBA")

# 1. Save high-res master asset for Flutter loading screen
logo_asset_path = os.path.join(assets_dir, "cave_x_logo.png")
img.resize((1024, 1024), Image.Resampling.LANCZOS).save(logo_asset_path, "PNG", optimize=True)
print(f"Saved asset: {logo_asset_path}")

# 2. Android standard launcher mipmaps
sizes = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}

for folder, size in sizes.items():
    folder_path = os.path.join(res_dir, folder)
    os.makedirs(folder_path, exist_ok=True)
    out_file = os.path.join(folder_path, "ic_launcher.png")
    resized = img.resize((size, size), Image.Resampling.LANCZOS)
    resized.save(out_file, "PNG", optimize=True)
    print(f"Saved launcher icon: {out_file} ({size}x{size})")

# 3. Android adaptive icon foreground (432x432 with padding)
drawable_dir = os.path.join(res_dir, "drawable")
os.makedirs(drawable_dir, exist_ok=True)
fg_canvas = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
# Inner icon 288x288 placed in center
inner = img.resize((288, 288), Image.Resampling.LANCZOS)
fg_canvas.paste(inner, (72, 72), inner)
fg_path = os.path.join(drawable_dir, "ic_launcher_foreground.png")
fg_canvas.save(fg_path, "PNG", optimize=True)
print(f"Saved adaptive foreground: {fg_path}")

# 4. Adaptive icon background color in values/colors.xml
values_dir = os.path.join(res_dir, "values")
os.makedirs(values_dir, exist_ok=True)
colors_xml = os.path.join(values_dir, "colors.xml")
with open(colors_xml, "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#0B0E14</color>
</resources>
''')
print("Saved colors.xml")

# 5. Adaptive icon XML in mipmap-anydpi-v26
anydpi_dir = os.path.join(res_dir, "mipmap-anydpi-v26")
os.makedirs(anydpi_dir, exist_ok=True)
adaptive_xml = os.path.join(anydpi_dir, "ic_launcher.xml")
with open(adaptive_xml, "w", encoding="utf-8") as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@drawable/ic_launcher_foreground"/>
</adaptive-icon>
''')
print("Saved adaptive ic_launcher.xml")
print("All launcher icons and assets generated successfully!")
