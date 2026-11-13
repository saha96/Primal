import os
from PIL import Image

def process():
    repo_root = r"c:\Users\Workspace\AppData\Roaming\MobaXterm\home\saha96\Primal"
    icon_src = r"C:\Users\Workspace\.gemini\antigravity\brain\fa9c9e5d-2856-4b41-a2ee-40bc4c675bcb\primal_factor_chain_icon_1794564829306.jpg"
    bg_src = r"C:\Users\Workspace\.gemini\antigravity\brain\fa9c9e5d-2856-4b41-a2ee-40bc4c675bcb\fantasy_paradise_sky_islands_1794564850970.jpg"

    print("Opening icon:", icon_src)
    icon_img = Image.open(icon_src).convert("RGBA")
    
    print("Opening background:", bg_src)
    bg_img = Image.open(bg_src).convert("RGB")

    # 1. Save Repository Branding
    branding_dir = os.path.join(repo_root, "assets", "branding")
    os.makedirs(branding_dir, exist_ok=True)
    icon_512 = icon_img.resize((512, 512), Image.Resampling.LANCZOS)
    icon_512.save(os.path.join(branding_dir, "primal_logo.png"), "PNG")
    bg_1080 = bg_img.resize((1920, 1080), Image.Resampling.LANCZOS)
    bg_1080.save(os.path.join(branding_dir, "fantasy_paradise_bg.jpg"), "JPEG", quality=92)
    print("Saved branding assets")

    # 2. Save App Assets
    app_assets_dir = os.path.join(repo_root, "app", "assets", "images")
    os.makedirs(app_assets_dir, exist_ok=True)
    icon_512.save(os.path.join(app_assets_dir, "app_logo.png"), "PNG")
    bg_1080.save(os.path.join(app_assets_dir, "fantasy_bg.jpg"), "JPEG", quality=90)
    print("Saved app assets")

    # 3. Android Mipmaps
    android_res = os.path.join(repo_root, "app", "android", "app", "src", "main", "res")
    mipmap_sizes = {
        "mipmap-mdpi": (48, 48),
        "mipmap-hdpi": (72, 72),
        "mipmap-xhdpi": (96, 96),
        "mipmap-xxhdpi": (144, 144),
        "mipmap-xxxhdpi": (192, 192),
    }
    for folder, size in mipmap_sizes.items():
        folder_path = os.path.join(android_res, folder)
        os.makedirs(folder_path, exist_ok=True)
        resized = icon_img.resize(size, Image.Resampling.LANCZOS)
        resized.save(os.path.join(folder_path, "ic_launcher.png"), "PNG")
        print(f"Saved Android {folder}/ic_launcher.png {size}")

    # 4. Web Icons
    web_dir = os.path.join(repo_root, "app", "web")
    web_icons_dir = os.path.join(web_dir, "icons")
    os.makedirs(web_icons_dir, exist_ok=True)
    
    icon_32 = icon_img.resize((32, 32), Image.Resampling.LANCZOS)
    icon_32.save(os.path.join(web_dir, "favicon.png"), "PNG")
    
    icon_192 = icon_img.resize((192, 192), Image.Resampling.LANCZOS)
    icon_192.save(os.path.join(web_icons_dir, "Icon-192.png"), "PNG")
    icon_192.save(os.path.join(web_icons_dir, "Icon-maskable-192.png"), "PNG")
    
    icon_512.save(os.path.join(web_icons_dir, "Icon-512.png"), "PNG")
    icon_512.save(os.path.join(web_icons_dir, "Icon-maskable-512.png"), "PNG")
    print("Saved Web icons")

    # 5. Windows App Icon (.ico)
    windows_res = os.path.join(repo_root, "app", "windows", "runner", "resources")
    os.makedirs(windows_res, exist_ok=True)
    ico_path = os.path.join(windows_res, "app_icon.ico")
    icon_img.save(
        ico_path,
        format="ICO",
        sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]
    )
    print("Saved Windows app_icon.ico")

if __name__ == "__main__":
    process()
