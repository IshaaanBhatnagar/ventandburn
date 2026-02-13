#!/usr/bin/env python3
from PIL import Image, ImageDraw, ImageFilter
import math
import random

def create_app_icon(size=1024):
    random.seed(42)
    cx, cy = size // 2, size // 2
    rock_radius = int(size * 0.36)

    # Dark background
    img = Image.new('RGBA', (size, size), (12, 8, 10, 255))

    # Outer fire glow
    glow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    for y in range(size):
        for x in range(size):
            d = math.sqrt((x - cx)**2 + (y - cy)**2)
            if d < rock_radius * 2:
                t = d / (rock_radius * 2)
                intensity = (1 - t) ** 2
                glow.putpixel((x, y), (255, 80, 20, int(100 * intensity)))
    glow = glow.filter(ImageFilter.GaussianBlur(40))
    img = Image.alpha_composite(img, glow)

    # The rock - dark with glowing cracks
    rock = Image.new('RGBA', (size, size), (0, 0, 0, 0))

    # Precompute noise for cracks
    def crack_noise(x, y):
        nx, ny = x / size * 10, y / size * 10
        v = math.sin(nx * 3.1 + ny * 2.7) * math.sin(nx * 1.7 - ny * 4.3)
        v += math.sin(nx * 5.2 + ny * 1.1) * 0.5
        v += math.sin(nx * 2.1 - ny * 6.8) * 0.3
        return v

    for y in range(size):
        for x in range(size):
            nx = (x - cx) / rock_radius
            ny = (y - cy) / rock_radius

            # Irregular rock shape
            angle = math.atan2(ny, nx)
            shape_var = (
                0.12 * math.sin(angle * 4 + 1.2) +
                0.08 * math.sin(angle * 7 + 2.5) +
                0.05 * math.sin(angle * 11 + 0.8)
            )

            dist = math.sqrt(nx**2 + ny**2)
            threshold = 1.0 + shape_var

            if dist <= threshold:
                # Crack pattern
                crack = crack_noise(x, y)

                # Base dark rock color
                rock_dark = (45, 30, 35)
                rock_mid = (70, 45, 50)

                # Surface variation
                surface_var = (math.sin(angle * 13 + dist * 20) + 1) * 0.5
                base_r = int(rock_dark[0] + (rock_mid[0] - rock_dark[0]) * surface_var)
                base_g = int(rock_dark[1] + (rock_mid[1] - rock_dark[1]) * surface_var)
                base_b = int(rock_dark[2] + (rock_mid[2] - rock_dark[2]) * surface_var)

                # Glowing cracks
                if crack > 0.3:
                    crack_intensity = (crack - 0.3) / 0.7
                    crack_intensity = crack_intensity ** 0.6

                    # Fire colors in cracks
                    if crack_intensity > 0.7:
                        # Bright yellow-white core
                        r = 255
                        g = int(220 + 35 * crack_intensity)
                        b = int(150 + 50 * crack_intensity)
                    elif crack_intensity > 0.4:
                        # Orange
                        t = (crack_intensity - 0.4) / 0.3
                        r = 255
                        g = int(120 + 100 * t)
                        b = int(30 + 120 * t)
                    else:
                        # Deep red/orange
                        t = crack_intensity / 0.4
                        r = int(180 + 75 * t)
                        g = int(40 + 80 * t)
                        b = int(10 + 20 * t)

                    # Blend crack with rock surface
                    blend = min(1, crack_intensity * 1.5)
                    final_r = int(base_r * (1 - blend) + r * blend)
                    final_g = int(base_g * (1 - blend) + g * blend)
                    final_b = int(base_b * (1 - blend) + b * blend)
                else:
                    final_r, final_g, final_b = base_r, base_g, base_b

                # Edge darkening
                edge_darken = 1.0
                if dist > threshold - 0.15:
                    edge_darken = 0.6 + 0.4 * (threshold - dist) / 0.15

                final_r = int(final_r * edge_darken)
                final_g = int(final_g * edge_darken)
                final_b = int(final_b * edge_darken)

                # Soft edge alpha
                alpha = 255
                if dist > threshold - 0.05:
                    alpha = int(255 * (threshold - dist) / 0.05)

                rock.putpixel((x, y), (final_r, final_g, final_b, max(0, alpha)))

    rock = rock.filter(ImageFilter.GaussianBlur(1))
    img = Image.alpha_composite(img, rock)

    # Add some embers floating off
    sparks = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(sparks)

    for _ in range(25):
        while True:
            sx = random.randint(int(size * 0.08), int(size * 0.92))
            sy = random.randint(int(size * 0.08), int(size * 0.92))
            d = math.sqrt((sx - cx)**2 + (sy - cy)**2)
            if d > rock_radius * 1.05:
                break

        spark_size = random.uniform(2, 5)
        brightness = random.uniform(0.6, 1.0)

        r = int(255 * brightness)
        g = int(random.randint(120, 200) * brightness)
        b = int(random.randint(30, 80) * brightness)

        # Glow
        for g_i in range(3, 0, -1):
            gr = spark_size * g_i
            draw.ellipse([sx-gr, sy-gr, sx+gr, sy+gr], fill=(r, g, b, int(60/g_i)))

        draw.ellipse([sx-spark_size, sy-spark_size, sx+spark_size, sy+spark_size],
                    fill=(r, g, b, 220))

    sparks = sparks.filter(ImageFilter.GaussianBlur(1))
    img = Image.alpha_composite(img, sparks)

    return img.convert('RGB')


if __name__ == "__main__":
    icon = create_app_icon(1024)
    icon.save("/Users/ishaanbhatnagar/claude/myidea/VentAndBurn/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png", "PNG")
    print("Done - Burning rock")
