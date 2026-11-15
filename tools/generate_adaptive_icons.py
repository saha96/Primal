import os
from PIL import Image, ImageDraw
from collections import deque

def remove_white_corners(img):
    """Flood-fills from 4 corners to remove pure white background canvas outside the squircle."""
    img = img.convert("RGBA")
    w, h = img.size
    pixels = img.load()
    visited = set()
    queue = deque([(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)])

    for pt in queue:
        visited.add(pt)

    while queue:
        x, y = queue.popleft()
        r, g, b, a = pixels[x, y]
        # Treat near-white pixels outside the squircle as transparent
        if r > 235 and g > 235 and b > 235:
            pixels[x, y] = (0, 0, 0, 0)
            for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in visited:
                    visited.add((nx, ny))
                    queue.append((nx, ny))
    return img

def create_circular_icon(img, size):
    """Creates a circular icon with transparent corners."""
    resized = img.resize((size, size), Image.Resampling.LANCZOS)
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    draw.ellipse((0, 0, size, size), fill=255)
    
    output = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    output.paste(resized, (0, 0), mask)
    return output

def create_adaptive_foreground(img, canvas_size):
    """Creates an Android adaptive icon foreground centered inside the ~72% safe zone."""
    safe_size = int(canvas_size * 0.72)
    resized = img.resize((safe_size, safe_size), Image.Resampling.LANCZOS)
    
    foreground = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
    offset = (canvas_size - safe_size) // 2
    foreground.paste(resized, (offset, offset), resized)
    return foreground

def main():
    repo_root = r"c:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal"
    logo_src = r"C:\Users\Workspace\Downloads\Crystal Orb Icon@2x.png"
    
    print("Loading chosen logo:", logo_src)
    raw_logo = Image.open(logo_src)
    clean_logo = remove_white_corners(raw_logo)
    
    # 1. Save master high-resolution logos in assets
    branding_dir = os.path.join(repo_root, "assets", "branding")
    os.makedirs(branding_dir, exist_ok=True)
    clean_logo_path = os.path.join(branding_dir, "primal_logo.png")
    clean_logo.save(clean_logo_path, "PNG")
    clean_logo.save(os.path.join(branding_dir, "primal_logo_transparent.png"), "PNG")

    # Save to app assets
    app_images_dir = os.path.join(repo_root, "app", "assets", "images")
    os.makedirs(app_images_dir, exist_ok=True)
    app_logo_path = os.path.join(app_images_dir, "app_logo.png")
    clean_logo.save(app_logo_path, "PNG")
    print("Clean transparent logo saved to branding and app assets.")

    # Also copy to artifacts directory for visual inspection and tracking
    brain_dir = r"C:\Users\Workspace\.gemini\antigravity\brain\fa9c9e5d-2856-4b41-a2ee-40bc4c675bcb"
    clean_logo.save(os.path.join(brain_dir, "crystal_orb_logo.png"), "PNG")

    # 2. Android Res setup
    android_res = os.path.join(repo_root, "app", "android", "app", "src", "main", "res")
    
    # Colors.xml - exact matching deep cosmic indigo background
    values_dir = os.path.join(android_res, "values")
    os.makedirs(values_dir, exist_ok=True)
    colors_xml_path = os.path.join(values_dir, "colors.xml")
    with open(colors_xml_path, "w", encoding="utf-8") as f:
        f.write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">#1E1455</color>\n</resources>\n')
    print("Created colors.xml with #1E1455")

    # Adaptive Icon XMLs in mipmap-anydpi-v26
    anydpi_dir = os.path.join(android_res, "mipmap-anydpi-v26")
    os.makedirs(anydpi_dir, exist_ok=True)
    adaptive_xml = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '</adaptive-icon>\n'
    )
    with open(os.path.join(anydpi_dir, "ic_launcher.xml"), "w", encoding="utf-8") as f:
        f.write(adaptive_xml)
    with open(os.path.join(anydpi_dir, "ic_launcher_round.xml"), "w", encoding="utf-8") as f:
        f.write(adaptive_xml)
    print("Created mipmap-anydpi-v26 adaptive-icon XMLs.")

    # 3. Density Folders
    densities = {
        "mipmap-mdpi": {"legacy": 48, "adaptive": 108},
        "mipmap-hdpi": {"legacy": 72, "adaptive": 162},
        "mipmap-xhdpi": {"legacy": 96, "adaptive": 216},
        "mipmap-xxhdpi": {"legacy": 144, "adaptive": 324},
        "mipmap-xxxhdpi": {"legacy": 192, "adaptive": 432},
    }

    for folder, specs in densities.items():
        folder_path = os.path.join(android_res, folder)
        os.makedirs(folder_path, exist_ok=True)
        
        legacy_size = specs["legacy"]
        adaptive_size = specs["adaptive"]
        
        # Legacy squircle ic_launcher.png
        resized_clean = clean_logo.resize((legacy_size, legacy_size), Image.Resampling.LANCZOS)
        resized_clean.save(os.path.join(folder_path, "ic_launcher.png"), "PNG")
        
        # Legacy round ic_launcher_round.png
        round_icon = create_circular_icon(clean_logo, legacy_size)
        round_icon.save(os.path.join(folder_path, "ic_launcher_round.png"), "PNG")
        
        # Modern adaptive foreground ic_launcher_foreground.png
        foreground_icon = create_adaptive_foreground(clean_logo, adaptive_size)
        foreground_icon.save(os.path.join(folder_path, "ic_launcher_foreground.png"), "PNG")
        
        print(f"Generated {folder}: ic_launcher.png ({legacy_size}x{legacy_size}), ic_launcher_round.png ({legacy_size}x{legacy_size}), ic_launcher_foreground.png ({adaptive_size}x{adaptive_size})")

    # 4. Web icons
    web_dir = os.path.join(repo_root, "app", "web")
    web_icons_dir = os.path.join(web_dir, "icons")
    os.makedirs(web_icons_dir, exist_ok=True)
    
    clean_logo.resize((32, 32), Image.Resampling.LANCZOS).save(os.path.join(web_dir, "favicon.png"), "PNG")
    clean_logo.resize((192, 192), Image.Resampling.LANCZOS).save(os.path.join(web_icons_dir, "Icon-192.png"), "PNG")
    clean_logo.resize((192, 192), Image.Resampling.LANCZOS).save(os.path.join(web_icons_dir, "Icon-maskable-192.png"), "PNG")
    clean_logo.resize((512, 512), Image.Resampling.LANCZOS).save(os.path.join(web_icons_dir, "Icon-512.png"), "PNG")
    clean_logo.resize((512, 512), Image.Resampling.LANCZOS).save(os.path.join(web_icons_dir, "Icon-maskable-512.png"), "PNG")
    print("Generated Web icons & favicon.")

    # 5. Windows multi-res ICO
    windows_res = os.path.join(repo_root, "app", "windows", "runner", "resources")
    os.makedirs(windows_res, exist_ok=True)
    clean_logo.save(
        os.path.join(windows_res, "app_icon.ico"),
        format="ICO",
        sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]
    )
    print("Generated Windows multi-res app_icon.ico.")

    print("\nSUCCESS: All application icon formats and assets have been upgraded with Crystal Orb Icon!")

if __name__ == "__main__":
    main()
