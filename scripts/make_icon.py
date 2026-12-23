from PIL import Image, ImageDraw
import os, json

root = os.path.join("VELORA", "VELORA", "Assets.xcassets")
os.makedirs(os.path.join(root, "AppIcon.appiconset"), exist_ok=True)
os.makedirs(os.path.join(root, "AccentColor.colorset"), exist_ok=True)

# App Icon: тёмно-синий градиент с лунным кругом (один размер 1024x1024 для iOS)
size = 1024
img = Image.new("RGB", (size, size), (18, 32, 62))
draw = ImageDraw.Draw(img)
r = size // 4
draw.ellipse([size // 2 - r, size // 2 - r, size // 2 + r, size // 2 + r], fill=(180, 220, 255))
draw.polygon([(0, size * 3 // 4), (size, size * 3 // 4), (size, size), (0, size)], fill=(30, 60, 110))
img.save(os.path.join(root, "AppIcon.appiconset", "AppIcon-1024.png"))

json.dump({
    "images": [
        {"filename": "AppIcon-1024.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}
    ],
    "info": {"author": "xcode", "version": 1}
}, open(os.path.join(root, "AppIcon.appiconset", "Contents.json"), "w", encoding="utf-8"), indent=2)

json.dump({
    "colors": [
        {
            "idiom": "universal",
            "color": {
                "color-space": "srgb",
                "components": {"red": "0.420", "green": "0.720", "blue": "0.920", "alpha": "1.000"}
            }
        }
    ],
    "info": {"author": "xcode", "version": 1}
}, open(os.path.join(root, "AccentColor.colorset", "Contents.json"), "w", encoding="utf-8"), indent=2)

json.dump({"info": {"author": "xcode", "version": 1}}, open(os.path.join(root, "Contents.json"), "w", encoding="utf-8"), indent=2)
print("icons done")
