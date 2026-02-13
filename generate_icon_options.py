#!/usr/bin/env python3
from PIL import Image, ImageDraw, ImageFilter
import math
import random

SIZE = 512
OUTPUT_DIR = "/Users/ishaanbhatnagar/claude/myidea/VentAndBurn/icon_options"

def option_1_glowing_ember():
    """Dark ember with fiery core glow"""
    img = Image.new('RGB', (SIZE, SIZE), (15, 10, 10))
    cx, cy = SIZE // 2, SIZE // 2
    r = SIZE * 0.35

    # Outer glow
    for y in range(SIZE):
        for x in range(SIZE):
            d = math.sqrt((x-cx)**2 + (y-cy)**2)
            if d < r * 1.8:
                t = d / (r * 1.8)
                intensity = (1 - t) ** 2
                img.putpixel((x, y), (
                    min(255, int(40 + 180 * intensity)),
                    min(255, int(15 + 60 * intensity)),
                    min(255, int(10 + 20 * intensity))
                ))

    # Core
    for y in range(SIZE):
        for x in range(SIZE):
            d = math.sqrt((x-cx)**2 + (y-cy)**2)
            if d < r * 0.6:
                t = d / (r * 0.6)
                intensity = (1 - t) ** 1.5
                cur = img.getpixel((x, y))
                img.putpixel((x, y), (
                    min(255, cur[0] + int(200 * intensity)),
                    min(255, cur[1] + int(150 * intensity)),
                    min(255, cur[2] + int(80 * intensity))
                ))

    return img

def option_2_minimal_blob():
    """Clean minimal red blob - Apple style"""
    img = Image.new('RGBA', (SIZE, SIZE), (20, 20, 25, 255))
    cx, cy = SIZE // 2, SIZE // 2
    r = SIZE * 0.38

    blob = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    grad_cx, grad_cy = cx - r * 0.3, cy - r * 0.3

    for y in range(SIZE):
        for x in range(SIZE):
            nx, ny = (x - cx) / r, (y - cy) / r
            n = 2.5
            dist = (abs(nx)**n + abs(ny)**n)**(1/n)

            if dist <= 1.0:
                gd = math.sqrt((x - grad_cx)**2 + (y - grad_cy)**2) / (r * 1.4)
                t = min(1, gd)

                red = int(220 - 70 * t)
                green = int(85 - 40 * t)
                blue = int(85 - 40 * t)

                alpha = 255
                if dist > 0.92:
                    alpha = int(255 * (1 - dist) / 0.08)

                blob.putpixel((x, y), (red, green, blue, alpha))

    blob = blob.filter(ImageFilter.GaussianBlur(2))
    img = Image.alpha_composite(img, blob)
    return img.convert('RGB')

def option_3_fire_drop():
    """Teardrop/flame shape"""
    img = Image.new('RGB', (SIZE, SIZE), (18, 12, 15))
    cx, cy = SIZE // 2, SIZE * 0.55

    for y in range(SIZE):
        for x in range(SIZE):
            # Teardrop shape
            nx = (x - cx) / (SIZE * 0.25)
            ny = (y - cy) / (SIZE * 0.35)

            # Narrower at top
            top_factor = 1 + max(0, -ny) * 0.8
            dist = math.sqrt((nx * top_factor)**2 + ny**2)

            if dist < 1.0:
                t = dist
                # Fire gradient
                if t < 0.3:
                    r, g, b = 255, 230, 180
                elif t < 0.6:
                    tt = (t - 0.3) / 0.3
                    r = 255
                    g = int(230 - 100 * tt)
                    b = int(180 - 130 * tt)
                else:
                    tt = (t - 0.6) / 0.4
                    r = int(255 - 60 * tt)
                    g = int(130 - 80 * tt)
                    b = int(50 - 30 * tt)

                img.putpixel((x, y), (r, g, b))

    return img

def option_4_contained_energy():
    """Circle with energy/plasma inside"""
    img = Image.new('RGB', (SIZE, SIZE), (12, 8, 18))
    cx, cy = SIZE // 2, SIZE // 2
    r = SIZE * 0.38

    random.seed(42)

    for y in range(SIZE):
        for x in range(SIZE):
            d = math.sqrt((x-cx)**2 + (y-cy)**2)

            if d < r:
                # Plasma effect
                angle = math.atan2(y - cy, x - cx)
                noise = math.sin(angle * 5 + d * 0.05) * 0.3 + math.sin(angle * 8 - d * 0.03) * 0.2
                intensity = (1 - d/r) + noise * (1 - d/r)
                intensity = max(0, min(1, intensity))

                r_val = int(80 + 175 * intensity)
                g_val = int(30 + 100 * intensity ** 1.5)
                b_val = int(60 + 80 * intensity ** 2)

                img.putpixel((x, y), (r_val, g_val, b_val))
            elif d < r * 1.08:
                # Ring edge
                t = (d - r) / (r * 0.08)
                img.putpixel((x, y), (int(80 * (1-t)), int(40 * (1-t)), int(60 * (1-t))))

    return img

def option_5_bold_gradient_sphere():
    """Bold red sphere with strong highlight"""
    img = Image.new('RGB', (SIZE, SIZE), (25, 15, 20))
    cx, cy = SIZE // 2, SIZE // 2
    r = SIZE * 0.40

    # Glow
    for y in range(SIZE):
        for x in range(SIZE):
            d = math.sqrt((x-cx)**2 + (y-cy)**2)
            if r < d < r * 1.5:
                t = (d - r) / (r * 0.5)
                intensity = (1 - t) ** 2
                img.putpixel((x, y), (int(60 * intensity), int(20 * intensity), int(25 * intensity)))

    # Sphere
    light_x, light_y = cx - r * 0.4, cy - r * 0.4
    for y in range(SIZE):
        for x in range(SIZE):
            d = math.sqrt((x-cx)**2 + (y-cy)**2)
            if d <= r:
                ld = math.sqrt((x - light_x)**2 + (y - light_y)**2) / (r * 1.6)
                t = min(1, ld)

                red = int(240 - 100 * t)
                green = int(100 - 60 * t)
                blue = int(100 - 60 * t)

                img.putpixel((x, y), (red, green, blue))

    return img

def option_6_abstract_flame():
    """Stylized abstract flame"""
    img = Image.new('RGB', (SIZE, SIZE), (15, 10, 12))
    cx = SIZE // 2

    for y in range(SIZE):
        for x in range(SIZE):
            # Multiple flame tongues
            flames = 0
            for ox, h, w in [(-0.1, 0.7, 0.15), (0.1, 0.6, 0.12), (0, 0.8, 0.18)]:
                fcx = cx + SIZE * ox
                fcy = SIZE * 0.65

                nx = (x - fcx) / (SIZE * w)
                ny = (y - fcy) / (SIZE * h)

                # Flame narrows toward top
                if ny < 0:
                    factor = 1 + abs(ny) * 1.5
                    nx *= factor

                fd = math.sqrt(nx**2 + ny**2)
                if fd < 1:
                    flames = max(flames, 1 - fd)

            if flames > 0:
                if flames > 0.7:
                    r, g, b = 255, 220, 150
                elif flames > 0.4:
                    t = (flames - 0.4) / 0.3
                    r, g, b = 255, int(140 + 80*t), int(50 + 100*t)
                else:
                    t = flames / 0.4
                    r, g, b = int(180 + 75*t), int(60 + 80*t), int(20 + 30*t)
                img.putpixel((x, y), (r, g, b))

    return img

def option_7_neon_ring():
    """Glowing neon ring with ember center"""
    img = Image.new('RGB', (SIZE, SIZE), (10, 5, 12))
    cx, cy = SIZE // 2, SIZE // 2
    r = SIZE * 0.32
    ring_width = SIZE * 0.06

    for y in range(SIZE):
        for x in range(SIZE):
            d = math.sqrt((x-cx)**2 + (y-cy)**2)

            # Ring
            ring_dist = abs(d - r)
            if ring_dist < ring_width * 2:
                intensity = max(0, 1 - ring_dist / (ring_width * 2)) ** 1.5
                cur = img.getpixel((x, y))
                img.putpixel((x, y), (
                    min(255, cur[0] + int(255 * intensity)),
                    min(255, cur[1] + int(100 * intensity)),
                    min(255, cur[2] + int(80 * intensity))
                ))

            # Inner glow
            if d < r * 0.7:
                t = d / (r * 0.7)
                intensity = (1 - t) ** 2 * 0.6
                cur = img.getpixel((x, y))
                img.putpixel((x, y), (
                    min(255, cur[0] + int(200 * intensity)),
                    min(255, cur[1] + int(80 * intensity)),
                    min(255, cur[2] + int(50 * intensity))
                ))

    return img

def option_8_soft_glow_orb():
    """Soft diffused glowing orb"""
    img = Image.new('RGB', (SIZE, SIZE), (20, 12, 15))
    cx, cy = SIZE // 2, SIZE // 2
    r = SIZE * 0.35

    for y in range(SIZE):
        for x in range(SIZE):
            d = math.sqrt((x-cx)**2 + (y-cy)**2)

            if d < r * 2:
                t = d / (r * 2)
                # Soft exponential falloff
                intensity = math.exp(-3 * t**2)

                img.putpixel((x, y), (
                    min(255, int(220 * intensity + 20)),
                    min(255, int(90 * intensity + 12)),
                    min(255, int(80 * intensity + 15))
                ))

    return img

def option_9_burning_core():
    """Dark shell with bright burning core visible"""
    img = Image.new('RGB', (SIZE, SIZE), (12, 8, 10))
    cx, cy = SIZE // 2, SIZE // 2
    r = SIZE * 0.38

    for y in range(SIZE):
        for x in range(SIZE):
            d = math.sqrt((x-cx)**2 + (y-cy)**2)

            # Dark outer shell
            if d < r:
                shell_t = d / r

                # Core visible through cracks
                angle = math.atan2(y - cy, x - cx)
                crack = abs(math.sin(angle * 4 + 0.5)) * 0.3 + abs(math.sin(angle * 7)) * 0.2

                core_visibility = max(0, (1 - shell_t) + crack * (1 - shell_t * 0.5))

                if core_visibility > 0.4:
                    # Bright core
                    t = (core_visibility - 0.4) / 0.6
                    r_val = int(150 + 105 * t)
                    g_val = int(50 + 150 * t)
                    b_val = int(30 + 100 * t)
                else:
                    # Dark shell
                    r_val = int(50 + 30 * core_visibility)
                    g_val = int(25 + 20 * core_visibility)
                    b_val = int(30 + 15 * core_visibility)

                img.putpixel((x, y), (r_val, g_val, b_val))

    return img

def option_10_zen_ember():
    """Minimal zen-like ember dot"""
    img = Image.new('RGB', (SIZE, SIZE), (22, 18, 20))
    cx, cy = SIZE // 2, SIZE // 2
    r = SIZE * 0.25

    # Very soft large glow
    for y in range(SIZE):
        for x in range(SIZE):
            d = math.sqrt((x-cx)**2 + (y-cy)**2)
            if d < r * 3:
                t = d / (r * 3)
                intensity = (1 - t) ** 3
                cur = img.getpixel((x, y))
                img.putpixel((x, y), (
                    min(255, cur[0] + int(50 * intensity)),
                    min(255, cur[1] + int(20 * intensity)),
                    min(255, cur[2] + int(15 * intensity))
                ))

    # Core ember
    for y in range(SIZE):
        for x in range(SIZE):
            d = math.sqrt((x-cx)**2 + (y-cy)**2)
            if d < r:
                t = d / r
                intensity = (1 - t) ** 0.8

                r_val = int(200 * intensity + 60)
                g_val = int(80 * intensity + 30)
                b_val = int(60 * intensity + 25)

                img.putpixel((x, y), (r_val, g_val, b_val))

    return img

def option_11_gradient_blob_sparks():
    """Gradient blob with floating sparks"""
    img = Image.new('RGBA', (SIZE, SIZE), (18, 12, 18, 255))
    cx, cy = SIZE // 2, SIZE // 2
    r = SIZE * 0.32

    # Blob
    blob = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    for y in range(SIZE):
        for x in range(SIZE):
            nx, ny = (x - cx) / r, (y - cy) / r
            angle = math.atan2(ny, nx)
            var = 0.04 * math.sin(angle * 2) + 0.03 * math.sin(angle * 3 + 1)

            n = 2.5
            dist = (abs(nx)**n + abs(ny)**n)**(1/n)
            thresh = 1 + var

            if dist <= thresh:
                gd = math.sqrt((x - (cx - r*0.3))**2 + (y - (cy - r*0.3))**2) / (r * 1.3)
                t = min(1, gd)

                red = int(210 - 70 * t)
                green = int(80 - 40 * t)
                blue = int(80 - 40 * t)

                alpha = 255 if dist < thresh - 0.08 else int(255 * (thresh - dist) / 0.08)
                blob.putpixel((x, y), (red, green, blue, max(0, alpha)))

    blob = blob.filter(ImageFilter.GaussianBlur(2))
    img = Image.alpha_composite(img, blob)

    # Sparks
    sparks = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(sparks)
    random.seed(99)

    for _ in range(8):
        sx = random.randint(int(SIZE*0.1), int(SIZE*0.9))
        sy = random.randint(int(SIZE*0.1), int(SIZE*0.9))
        if math.sqrt((sx-cx)**2 + (sy-cy)**2) > r * 1.2:
            ss = random.randint(4, 8)
            for g in range(4, 0, -1):
                gr = ss * g * 0.6
                draw.ellipse([sx-gr, sy-gr, sx+gr, sy+gr], fill=(255, 180, 100, int(60/g)))
            draw.ellipse([sx-ss, sy-ss, sx+ss, sy+ss], fill=(255, 200, 120, 200))

    sparks = sparks.filter(ImageFilter.GaussianBlur(1))
    img = Image.alpha_composite(img, sparks)

    return img.convert('RGB')

def option_12_modern_minimal():
    """Ultra minimal modern - just a subtle glowing dot"""
    img = Image.new('RGB', (SIZE, SIZE), (28, 22, 26))
    cx, cy = SIZE // 2, SIZE // 2
    r = SIZE * 0.18

    for y in range(SIZE):
        for x in range(SIZE):
            d = math.sqrt((x-cx)**2 + (y-cy)**2)

            # Soft outer glow
            if d < r * 4:
                t = d / (r * 4)
                intensity = (1 - t) ** 4 * 0.3
                cur = img.getpixel((x, y))
                img.putpixel((x, y), (
                    min(255, cur[0] + int(100 * intensity)),
                    min(255, cur[1] + int(40 * intensity)),
                    min(255, cur[2] + int(50 * intensity))
                ))

            # Core
            if d < r:
                t = d / r
                intensity = (1 - t**2)

                r_val = int(180 * intensity + 50)
                g_val = int(70 * intensity + 30)
                b_val = int(70 * intensity + 35)

                img.putpixel((x, y), (r_val, g_val, b_val))

    return img

# Generate all options
options = [
    ("01_glowing_ember", option_1_glowing_ember),
    ("02_minimal_blob", option_2_minimal_blob),
    ("03_fire_drop", option_3_fire_drop),
    ("04_contained_energy", option_4_contained_energy),
    ("05_bold_sphere", option_5_bold_gradient_sphere),
    ("06_abstract_flame", option_6_abstract_flame),
    ("07_neon_ring", option_7_neon_ring),
    ("08_soft_glow_orb", option_8_soft_glow_orb),
    ("09_burning_core", option_9_burning_core),
    ("10_zen_ember", option_10_zen_ember),
    ("11_blob_with_sparks", option_11_gradient_blob_sparks),
    ("12_modern_minimal", option_12_modern_minimal),
]

if __name__ == "__main__":
    for name, func in options:
        print(f"Generating {name}...")
        icon = func()
        icon.save(f"{OUTPUT_DIR}/{name}.png", "PNG")
    print(f"\nDone! 12 options saved to {OUTPUT_DIR}/")
