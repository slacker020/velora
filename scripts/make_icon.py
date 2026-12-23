from PIL import Image, ImageDraw
import os, json

root = os.path.join("VELORA", "VELORA", "Assets.xcassets")
os.makedirs(os.path.join(root, "AppIcon"), exist_ok=True)
os.makedirs(os.path.join(root, "AccentColor"), exist_ok=True)

# App Icon: тёмно-синий градиент с лунным кругом
for size, suffix in [(1024, "1024x1024@1x"), (180, "180x180@2x"), (180, "180x180@1x"), (76, "76x76@2x"), (76, "76x76@1x")]:
    img = Image.new("RGB", (size, size), (18, 32, 62))
    draw = ImageDraw.Draw(img)
    # лунный круг
    r = size // 4
    draw.ellipse([size//2 - r, size//2 - r, size//2 + r, size//2 + r], fill=(180, 220, 255))
    # волна
    draw.polygon([(0, size*3//4), (size, size*3//4), (size, size), (0, size)], fill=(30, 60, 110))
    img.save(os.path.join(root, "AppIcon", f"{suffix}.png"))

json.dump({
    "info": {"author": "VELORA", "version": 1},
    "images": [
        {"filename": "1024x1024@1x.png", "size": "1024x1024", "idiom": "universal", "scale": "1x"},
        {"filename": "180x180@1x.png", "size": "180x180", "idiom": "universal", "scale": "1x"},
        {"filename": "180x180@2x.png", "size": "180x180", "idiom": "universal", "scale": "2x"},
        {"filename": "76x76@1x.png", "size": "76x76", "idiom": "universal", "scale": "1x"},
        {"filename": "76x76@2x.png", "size": "76x76", "idiom": "universal", "scale": "2x"}
    ]
}, open(os.path.join(root, "AppIcon", "Content.json"), "w"), indent=2)

json.dump({
    "info": {"author": "VELORA", "version": 1},
    "colors": [
        {"name": "AccentColor", "color": {"space": "srgb", "components": {"red": 0.42, "green": 0.72, "blue": 0.92, "alpha": 1.0}}}
    ]
}, open(os.path.join(root, "AccentColor", "Content.json"), "w"), indent=2)
print("icons done")
