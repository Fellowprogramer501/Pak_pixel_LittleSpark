#!/usr/bin/env python3
"""Generates cohesive PLACEHOLDER pixel art for Little Sparks (needs Pillow).
Run from the project root:  python3 tools/gen_assets.py
Artists: replace PNGs in assets/ keeping file names + dimensions (see ART_GUIDE.md)."""
import os, math, random
from PIL import Image, ImageDraw
random.seed(3)
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
def save(sub, name, im):
    p = os.path.join(ROOT, "assets", sub); os.makedirs(p, exist_ok=True); im.save(os.path.join(p, name))
def new(w, h): return Image.new("RGBA", (w, h), (0, 0, 0, 0))
def col(r, g, b, a=255): return (r, g, b, a)
N = col(43, 33, 80); WALL = col(206, 196, 230); WALL_D = col(160, 148, 204)
WOOD = col(226, 188, 150); WOOD_D = col(176, 134, 110); LAV = col(180, 160, 232)
PINK = col(244, 160, 196); CREAM = col(252, 242, 214); WHITE = col(255, 255, 255)
SKIN = col(252, 224, 200); HAIR = col(62, 44, 110); YELLOW = col(255, 222, 110)
RED = col(236, 100, 116); SKY = col(150, 212, 244); GREEN = col(96, 196, 128)
GREEN_D = col(56, 150, 100); CYAN = col(120, 240, 255); TERRA = col(222, 140, 110)
MINT = col(226, 244, 240); TEAL = col(70, 190, 190); DRESS = col(150, 200, 240)
def box(d, x0, y0, x1, y1, fill, line=N): d.rectangle([x0, y0, x1, y1], fill=fill, outline=line)

# ---------- tiles ----------
im = new(16, 16); d = ImageDraw.Draw(im)
d.rectangle([0, 0, 15, 15], fill=WALL); d.rectangle([0, 12, 15, 15], fill=WALL_D); d.line([0, 11, 15, 11], fill=N)
for p in [(4, 3), (12, 3), (8, 7)]: d.point(p, fill=WALL_D)
save("environments", "env_wall_tile.png", im)
im = new(16, 16); d = ImageDraw.Draw(im)
d.rectangle([0, 0, 15, 15], fill=WOOD)
d.line([0, 0, 15, 0], fill=WOOD_D); d.line([0, 8, 15, 8], fill=WOOD_D)
d.line([5, 1, 5, 7], fill=WOOD_D); d.line([11, 9, 11, 15], fill=WOOD_D)
d.point((9, 4), fill=WOOD_D); d.point((2, 12), fill=WOOD_D)
save("environments", "env_floor_wood.png", im)
im = new(16, 16); d = ImageDraw.Draw(im)
for y in range(2):
    for x in range(2):
        d.rectangle([x*8, y*8, x*8+7, y*8+7], fill=col(236, 248, 240) if (x+y) % 2 == 0 else col(150, 214, 196))
save("environments", "env_floor_kitchen.png", im)

# ---------- furniture ----------
def bed(sleeping):
    im = new(32, 48); d = ImageDraw.Draw(im)
    box(d, 0, 0, 31, 47, WOOD_D); box(d, 2, 2, 29, 45, CREAM); box(d, 5, 4, 26, 14, WHITE)
    box(d, 2, 17, 29, 45, LAV); d.line([3, 22, 28, 22], fill=PINK); d.line([3, 23, 28, 23], fill=PINK)
    if sleeping:
        d.ellipse([10, 5, 21, 14], fill=HAIR, outline=N); d.rectangle([13, 9, 18, 12], fill=SKIN)
        d.ellipse([8, 24, 23, 42], fill=col(196, 176, 242), outline=N)
    else:
        d.line([6, 30, 25, 34], fill=WALL_D); d.line([6, 36, 25, 40], fill=WALL_D)
    return im
save("environments", "env_bed_sleep.png", bed(True)); save("environments", "env_bed_empty.png", bed(False))

im = new(16, 16); d = ImageDraw.Draw(im)
box(d, 1, 8, 14, 15, WOOD); d.line([1, 11, 14, 11], fill=N)
d.ellipse([3, 0, 12, 9], fill=RED, outline=N); d.ellipse([5, 2, 10, 7], fill=CREAM)
d.line([7, 3, 7, 5], fill=N); d.line([7, 5, 9, 5], fill=N)
save("environments", "env_nightstand_clock.png", im)

im = new(48, 24); d = ImageDraw.Draw(im)
box(d, 0, 0, 47, 23, WOOD); d.line([0, 18, 47, 18], fill=WOOD_D)
box(d, 8, 4, 25, 16, CREAM); d.line([16, 4, 16, 16], fill=WALL_D)
for y in (7, 10, 13): d.line([10, y, 14, y], fill=WALL_D)
d.line([30, 6, 40, 10], fill=YELLOW, width=2); d.point((41, 10), fill=N); d.point((29, 6), fill=PINK)
save("environments", "env_desk.png", im)

def lamp(on):
    im = new(16, 24); d = ImageDraw.Draw(im)
    box(d, 4, 20, 11, 23, col(150, 150, 170)); d.line([8, 11, 8, 20], fill=N, width=1)
    d.polygon([(3, 2), (12, 2), (14, 11), (1, 11)], fill=YELLOW if on else col(200, 200, 214), outline=N)
    if on: d.line([4, 5, 11, 5], fill=WHITE)
    return im
save("environments", "env_lamp_off.png", lamp(False)); save("environments", "env_lamp_on.png", lamp(True))

im = new(32, 24); d = ImageDraw.Draw(im)
box(d, 0, 0, 31, 23, WOOD_D); box(d, 2, 2, 29, 21, SKY); d.line([16, 2, 16, 21], fill=N); d.line([2, 12, 29, 12], fill=N)
d.line([4, 4, 8, 4], fill=WHITE); d.line([20, 14, 25, 14], fill=WHITE)
save("environments", "env_window.png", im)

im = new(64, 40); d = ImageDraw.Draw(im)
d.rounded_rectangle([0, 0, 63, 39], 6, fill=PINK, outline=N); d.rounded_rectangle([6, 6, 57, 33], 4, fill=CREAM, outline=WALL_D)
d.rounded_rectangle([12, 12, 51, 27], 3, fill=LAV)
save("environments", "env_rug.png", im)

im = new(16, 24); d = ImageDraw.Draw(im)
d.ellipse([1, 2, 8, 15], fill=GREEN, outline=N); d.ellipse([7, 0, 14, 13], fill=GREEN_D, outline=N); d.ellipse([4, 6, 11, 16], fill=GREEN, outline=N)
box(d, 3, 15, 12, 23, TERRA); d.line([3, 17, 12, 17], fill=WOOD_D)
save("environments", "env_plant.png", im)

im = new(24, 40); d = ImageDraw.Draw(im)
box(d, 0, 0, 23, 39, MINT); d.line([1, 14, 22, 14], fill=N); d.line([19, 4, 19, 10], fill=N, width=2); d.line([19, 18, 19, 28], fill=N, width=2)
d.rectangle([4, 20, 7, 23], fill=PINK, outline=N); d.rectangle([4, 4, 6, 6], fill=YELLOW)
save("environments", "env_fridge.png", im)

im = new(48, 32); d = ImageDraw.Draw(im)
box(d, 0, 0, 47, 25, WOOD); d.line([0, 8, 47, 8], fill=WOOD_D); d.line([0, 17, 47, 17], fill=WOOD_D)
d.rectangle([0, 26, 47, 31], fill=WOOD_D, outline=N)
save("environments", "env_table.png", im)

im = new(64, 24); d = ImageDraw.Draw(im)
box(d, 0, 0, 63, 23, CREAM); d.rectangle([0, 0, 63, 6], fill=WALL, outline=N)
for x in (0, 21, 42): box(d, x, 8, x+21, 23, WALL_D)
for x in (18, 39, 60): d.point((x-4, 15), fill=N)
save("environments", "env_counter.png", im)

im = new(12, 12); d = ImageDraw.Draw(im)
d.ellipse([0, 2, 11, 11], fill=WHITE, outline=N); d.ellipse([2, 3, 9, 7], fill=col(214, 170, 120))
d.point((4, 5), fill=N); d.point((7, 4), fill=N)
save("environments", "env_bowl.png", im)
im = new(10, 14); d = ImageDraw.Draw(im)
box(d, 1, 4, 8, 13, col(120, 170, 240)); d.polygon([(1, 4), (4, 0), (8, 0), (8, 4)], fill=WHITE, outline=N); d.rectangle([3, 7, 6, 10], fill=WHITE)
save("environments", "env_carton.png", im)
im = new(16, 12); d = ImageDraw.Draw(im)
box(d, 0, 3, 15, 11, TEAL); d.ellipse([2, 5, 8, 10], fill=CREAM, outline=N); d.line([11, 6, 13, 6], fill=N); d.line([11, 8, 13, 8], fill=N); d.line([12, 3, 14, 0], fill=N)
save("environments", "env_radio.png", im)
def fan(a):
    im = new(16, 24); d = ImageDraw.Draw(im)
    box(d, 6, 14, 9, 21, col(150, 150, 170)); box(d, 3, 21, 12, 23, col(150, 150, 170))
    d.ellipse([0, 0, 15, 15], fill=MINT, outline=N)
    pts = [(8, 2, 8, 13), (2, 8, 13, 8)] if a else [(3, 3, 12, 12), (12, 3, 3, 12)]
    for p in pts: d.line(p, fill=TEAL, width=2)
    d.ellipse([6, 6, 9, 9], fill=N)
    return im
save("environments", "env_fan_a.png", fan(True)); save("environments", "env_fan_b.png", fan(False))

im = new(64, 64)
px = im.load()
for y in range(64):
    for x in range(64):
        dist = math.hypot(x-31.5, y-31.5)/32.0
        a = max(0.0, 1.0-dist); px[x, y] = (255, 255, 255, int(255*a*a))
save("environments", "env_glow.png", im)

# ---------- characters ----------
def luna_frame(d, ox, oy, facing, step):
    ls = 1 if step == 1 else 0; rs = 1 if step == 2 else 0
    d.rectangle([ox+5, oy+16-ls, ox+6, oy+19-ls], fill=N); d.rectangle([ox+9, oy+16-rs, ox+10, oy+19-rs], fill=N)
    box(d, ox+4, oy+11, ox+11, oy+16, DRESS); d.point((ox+3, oy+13), fill=SKIN); d.point((ox+12, oy+13), fill=SKIN)
    d.ellipse([ox+1, oy+0, ox+14, oy+12], fill=HAIR, outline=N)
    if facing == 0:
        d.rectangle([ox+3, oy+5, ox+12, oy+10], fill=SKIN)
        for x in (5, 9): d.rectangle([ox+x, oy+7, ox+x+1, oy+8], fill=N)
        d.point((ox+4, oy+9), fill=PINK); d.point((ox+11, oy+9), fill=PINK); bx = ox+9
    elif facing == 3: bx = ox+2
    elif facing == 1:
        d.rectangle([ox+2, oy+5, ox+9, oy+10], fill=SKIN); d.rectangle([ox+4, oy+7, ox+5, oy+8], fill=N); bx = ox+10
    else:
        d.rectangle([ox+6, oy+5, ox+13, oy+10], fill=SKIN); d.rectangle([ox+10, oy+7, ox+11, oy+8], fill=N); bx = ox+2
    d.rectangle([bx, oy+0, bx+3, oy+2], fill=PINK, outline=N)
im = new(48, 80); d = ImageDraw.Draw(im)
for f in range(4):
    for s in range(3): luna_frame(d, s*16, f*20, f, s)
save("characters", "char_luna.png", im)

im = new(32, 16); d = ImageDraw.Draw(im)
for f in range(2):
    ox = f*16; g = 0 if f == 0 else 1
    d.ellipse([ox+1+g, 1+g, ox+14-g, 14-g], fill=col(120, 240, 255, 70))
    d.ellipse([ox+4, 3, ox+11, 11], fill=col(235, 255, 255), outline=col(60, 190, 215))
    d.rectangle([ox+6, 6, ox+6, 7], fill=N); d.rectangle([ox+9, 6, ox+9, 7], fill=N)
    d.line([ox+7+f, 12, ox+8, 14], fill=CYAN); d.point((ox+11, 2+f), fill=WHITE); d.point((ox+3, 9-f), fill=CYAN)
save("characters", "char_spirit.png", im)
im = new(12, 6); d = ImageDraw.Draw(im); d.ellipse([0, 0, 11, 5], fill=col(20, 10, 50, 90)); save("characters", "char_shadow.png", im)

# ---------- ui ----------
im = new(384, 216); px = im.load()
for y in range(216):
    t = y/215
    for x in range(384): px[x, y] = (int(20+40*t), int(16+26*t), int(44+60*t), 255)
d = ImageDraw.Draw(im)
for _ in range(60): d.point((random.randint(0, 383), random.randint(0, 120)), fill=col(230, 230, 255))
x = 0
while x < 384:
    w = random.randint(14, 30); h = random.randint(18, 40)
    d.rectangle([x, 216-h, x+w, 215], fill=col(24, 18, 52), outline=col(14, 10, 34))
    for wy in range(216-h+4, 212, 8):
        if random.random() < 0.3: d.rectangle([x+4, wy, x+6, wy+3], fill=col(255, 214, 120))
    x += w+2
save("ui", "ui_menu_bg.png", im)

# ---------- Chapter 2: neighbourhood ----------
PAVE = col(204, 200, 218); PAVE_D = col(160, 154, 184); ROAD = col(112, 108, 138); GRASS = col(112, 192, 122); GRASS_D = col(76, 156, 98)
def dk(c, k=0.75): return (int(c[0]*k), int(c[1]*k), int(c[2]*k), 255)
im = new(16, 16); d = ImageDraw.Draw(im); d.rectangle([0, 0, 15, 15], fill=PAVE)
d.line([0, 15, 15, 15], fill=PAVE_D); d.line([15, 0, 15, 15], fill=PAVE_D); d.point((4, 5), fill=PAVE_D); d.point((10, 10), fill=PAVE_D)
save("environments", "env_pavement.png", im)
im = new(16, 16); d = ImageDraw.Draw(im); d.rectangle([0, 0, 15, 15], fill=ROAD)
for p_ in [(3, 4), (11, 9), (7, 13), (13, 2)]: d.point(p_, fill=col(136, 132, 162))
save("environments", "env_road.png", im)
im = new(16, 16); d = ImageDraw.Draw(im); d.rectangle([0, 0, 15, 15], fill=GRASS)
for p_ in [(2, 3), (9, 6), (5, 12), (13, 13), (12, 1)]: d.point(p_, fill=GRASS_D); d.point((p_[0], p_[1]-1), fill=GRASS_D)
save("environments", "env_grass.png", im)
im = new(16, 4); d = ImageDraw.Draw(im); d.rectangle([0, 1, 8, 2], fill=CREAM); save("environments", "env_road_line.png", im)

def house(wall, roof, door, porch):
    im = new(64, 80); d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 63, 22], fill=roof, outline=N)
    for x in range(4, 60, 8): d.line([x, 2, x, 20], fill=dk(roof))
    d.rectangle([0, 22, 63, 79], fill=wall, outline=N)
    d.rectangle([26, 50, 37, 79], fill=door, outline=N); d.point((35, 66), fill=YELLOW)
    for x in (6, 44):
        box(d, x, 32, x+13, 46, SKY); d.line([x+6, 32, x+6, 46], fill=N); d.line([x, 39, x+13, 39], fill=N)
    if porch: d.rectangle([20, 44, 43, 48], fill=PINK, outline=N)
    return im
save("environments", "env_house_a.png", house(col(244, 218, 200), col(206, 110, 132), WOOD_D, False))
save("environments", "env_house_b.png", house(col(200, 228, 214), col(110, 130, 204), RED, True))

im = new(64, 80); d = ImageDraw.Draw(im)
d.rectangle([0, 0, 63, 24], fill=TEAL, outline=N)
try:
    from PIL import ImageFont
    f = ImageFont.load_default(size=14)
    d.text((10, 4), "MART", fill=WHITE, font=f)
except Exception:
    d.rectangle([14, 8, 50, 16], fill=WHITE)
d.rectangle([0, 24, 63, 79], fill=CREAM, outline=N)
for i in range(8): d.rectangle([i*8, 25, i*8+7, 31], fill=PINK if i % 2 == 0 else WHITE, outline=N)
box(d, 6, 36, 57, 58, SKY); d.line([6, 47, 57, 47], fill=WHITE); d.line([32, 36, 32, 58], fill=N)
box(d, 24, 58, 39, 79, MINT); d.line([32, 58, 32, 79], fill=N)
save("environments", "env_shop.png", im)

im = new(32, 40); d = ImageDraw.Draw(im)
d.rectangle([13, 26, 18, 39], fill=WOOD_D, outline=N)
d.ellipse([1, 1, 30, 30], fill=GREEN, outline=N); d.ellipse([6, 5, 16, 14], fill=col(140, 220, 150)); d.ellipse([16, 14, 26, 24], fill=GREEN_D)
save("environments", "env_tree.png", im)

im = new(16, 16); d = ImageDraw.Draw(im)
for ln in [[0, 14, 5, 11], [5, 11, 8, 13], [8, 13, 15, 10]]: d.line(ln, fill=N)
d.line([8, 12, 8, 6], fill=GREEN_D, width=1)
for p_ in [(7, 4), (9, 4), (8, 3), (8, 5)]: d.point(p_, fill=PINK)
d.point((8, 4), fill=YELLOW); d.point((6, 9), fill=GREEN); d.point((10, 9), fill=GREEN)
save("environments", "env_flower_crack.png", im)

im = new(32, 16); d = ImageDraw.Draw(im)
d.ellipse([0, 1, 31, 15], fill=col(130, 176, 236), outline=N)
d.ellipse([5, 3, 18, 8], fill=WHITE); d.ellipse([20, 7, 27, 12], fill=GREEN_D); d.line([8, 11, 14, 11], fill=col(200, 226, 250))
save("environments", "env_puddle.png", im)

im = new(16, 24); d = ImageDraw.Draw(im)
d.rectangle([2, 0, 13, 2], fill=WOOD_D, outline=N)
for x, h, c in [(3, 14, TEAL), (6, 18, YELLOW), (9, 12, PINK), (12, 16, LAV)]:
    d.line([x, 3, x, 5], fill=N); d.rectangle([x-1, 5, x, 5+h-5], fill=c, outline=N)
d.ellipse([6, 18, 9, 21], fill=WOOD, outline=N)
save("environments", "env_chime.png", im)

def street(on):
    im = new(16, 40); d = ImageDraw.Draw(im)
    d.rectangle([7, 9, 8, 37], fill=col(120, 120, 150), outline=N); box(d, 4, 36, 11, 39, col(120, 120, 150))
    d.ellipse([2, 1, 13, 10], fill=YELLOW if on else col(190, 190, 206), outline=N)
    if on: d.point((6, 4), fill=WHITE)
    return im
save("environments", "env_streetlamp_off.png", street(False)); save("environments", "env_streetlamp_on.png", street(True))

im = new(16, 16); d = ImageDraw.Draw(im)
d.ellipse([1, 5, 14, 15], fill=col(232, 160, 80), outline=N)
for p_ in [(4, 8), (8, 7), (11, 10), (6, 12)]: d.rectangle([p_[0], p_[1], p_[0]+2, p_[1]+1], fill=col(240, 200, 90))
save("environments", "env_leaves.png", im)

im = new(48, 16); d = ImageDraw.Draw(im)
for i in range(3): d.rectangle([i*16+1, 1, i*16+14, 14], outline=col(236, 120, 170))
d.line([1, 8, 47, 8], fill=col(236, 120, 170))
save("environments", "env_hopscotch.png", im)

im = new(3, 3); d = ImageDraw.Draw(im); d.rectangle([0, 0, 2, 2], fill=WHITE); save("characters", "fx_spark.png", im)
im = new(4, 4); d = ImageDraw.Draw(im); d.rectangle([0, 0, 3, 2], fill=col(230, 150, 70)); d.point((3, 3), fill=col(120, 80, 40)); save("characters", "fx_leaf.png", im)

BIRD = col(168, 116, 84)
im = new(48, 16); d = ImageDraw.Draw(im)
for f in range(3):
    ox = f*16
    d.ellipse([ox+3, 6, ox+12, 13], fill=BIRD, outline=N); d.ellipse([ox+5, 9, ox+10, 12], fill=CREAM)
    d.ellipse([ox+9, 3, ox+14, 8], fill=BIRD, outline=N); d.point((ox+15, 6), fill=YELLOW)
    if f == 1: d.point((ox+15, 7), fill=YELLOW)
    d.point((ox+12, 5), fill=N); d.line([ox+3, 8, ox+0, 10], fill=N)
    d.point((ox+6, 14), fill=col(240, 150, 80)); d.point((ox+9, 14), fill=col(240, 150, 80))
    if f == 2: d.polygon([(ox+5, 7), (ox+8, 0), (ox+11, 7)], fill=col(140, 92, 70), outline=N)
save("characters", "char_bird.png", im)
print("ch2 assets ok")

# ---------- Chapter 3: shop + front + cat ----------
def pastel():
    return random.choice([PINK, YELLOW, SKY, GREEN, LAV, col(250, 190, 140), col(240, 120, 130)])
im = new(48, 32); d = ImageDraw.Draw(im)
d.rectangle([0, 0, 47, 31], fill=WOOD, outline=N)
for y in (3, 17):
    d.rectangle([2, y, 45, y+11], fill=WALL_D)
    x = 3
    while x < 42:
        w = random.randint(4, 7); d.rectangle([x, y+1, x+w-1, y+10], fill=pastel(), outline=N); x += w+1
d.line([0, 15, 47, 15], fill=N)
save("environments", "env_shelf.png", im)

def cooler(on):
    im = new(48, 40); d = ImageDraw.Draw(im)
    box(d, 0, 0, 47, 39, col(170, 170, 194)); d.rectangle([3, 5, 44, 34], fill=col(200, 240, 252) if on else col(84, 84, 108), outline=N)
    if on:
        for x in range(6, 42, 7): d.rectangle([x, 12, x+4, 26], fill=WHITE, outline=N); d.rectangle([x, 18, x+4, 21], fill=col(120, 170, 240))
        d.line([4, 6, 43, 6], fill=YELLOW)
    d.line([3, 37, 44, 37], fill=N)
    return im
save("environments", "env_cooler_off.png", cooler(False)); save("environments", "env_cooler_on.png", cooler(True))
im = new(16, 12); d = ImageDraw.Draw(im)
box(d, 0, 5, 15, 11, TEAL); box(d, 2, 0, 10, 5, CREAM); d.point((12, 8), fill=YELLOW); d.line([3, 9, 9, 9], fill=N)
save("environments", "env_register.png", im)
im = new(10, 12); d = ImageDraw.Draw(im)
d.ellipse([1, 3, 8, 11], fill=WHITE, outline=N); d.ellipse([2, 0, 7, 5], fill=WHITE, outline=N); d.rectangle([2, 6, 7, 6], fill=RED); d.line([8, 2, 9, 0], fill=N)
save("environments", "env_lucky_cat.png", im)
im = new(24, 20); d = ImageDraw.Draw(im)
box(d, 0, 0, 23, 19, WOOD_D); d.rectangle([2, 2, 21, 17], fill=col(214, 176, 124))
d.rectangle([4, 4, 10, 10], fill=WHITE, outline=N); d.rectangle([12, 5, 19, 9], fill=PINK, outline=N); d.rectangle([6, 12, 16, 16], fill=YELLOW, outline=N)
save("environments", "env_board.png", im)
im = new(32, 16); d = ImageDraw.Draw(im)
d.rectangle([0, 0, 31, 15], fill=col(160, 104, 124), outline=N)
for x in (4, 10, 16, 22): d.line([x, 2, x, 13], fill=col(200, 150, 164))
save("environments", "env_mat.png", im)
im = new(16, 16); d = ImageDraw.Draw(im)
box(d, 0, 0, 15, 15, WOOD); d.line([0, 0, 15, 15], fill=WOOD_D); d.line([15, 0, 0, 15], fill=WOOD_D); d.rectangle([2, 2, 13, 13], outline=WOOD_D)
save("environments", "env_crate.png", im)
im = new(32, 16); d = ImageDraw.Draw(im)
d.rectangle([2, 8, 4, 15], fill=WOOD_D, outline=N); d.rectangle([27, 8, 29, 15], fill=WOOD_D, outline=N)
d.rectangle([0, 2, 31, 8], fill=WOOD, outline=N)
for x in (8, 16, 24): d.line([x, 3, x, 7], fill=WOOD_D)
save("environments", "env_bench.png", im)

TAB = col(214, 140, 86); TAB_D = col(140, 86, 60)
def cat_side(d, ox, oy, step):
    lo = 1 if step == 1 else 0; ro = 1 if step == 2 else 0
    d.line([ox+3, oy+9, ox+1, oy+4], fill=TAB_D, width=2)
    d.rectangle([ox+4, oy+11, ox+5, oy+15-lo], fill=TAB, outline=N); d.rectangle([ox+9, oy+11, ox+10, oy+15-ro], fill=TAB, outline=N)
    d.point((ox+4, oy+15-lo), fill=WHITE); d.point((ox+9, oy+15-ro), fill=WHITE)
    d.ellipse([ox+2, oy+7, ox+12, oy+13], fill=TAB, outline=N)
    d.line([ox+5, oy+8, ox+5, oy+10], fill=TAB_D); d.line([ox+8, oy+8, ox+8, oy+10], fill=TAB_D)
    d.ellipse([ox+9, oy+3, ox+15, oy+9], fill=TAB, outline=N)
    d.polygon([(ox+10, oy+4), (ox+10, oy+0), (ox+12, oy+3)], fill=TAB, outline=N)
    d.polygon([(ox+13, oy+3), (ox+15, oy+0), (ox+15, oy+5)], fill=TAB, outline=N)
    d.point((ox+13, oy+5), fill=N); d.point((ox+15, oy+7), fill=PINK)
def cat_front(d, ox, oy, step, back):
    lo = 1 if step == 1 else 0; ro = 1 if step == 2 else 0
    d.line([ox+12, oy+13, ox+14, oy+8], fill=TAB_D, width=2)
    d.rectangle([ox+5, oy+11, ox+6, oy+15-lo], fill=TAB, outline=N); d.rectangle([ox+9, oy+11, ox+10, oy+15-ro], fill=TAB, outline=N)
    d.ellipse([ox+4, oy+8, ox+11, oy+14], fill=TAB, outline=N)
    if not back: d.ellipse([ox+6, oy+10, ox+9, oy+13], fill=WHITE)
    else: d.line([ox+6, oy+9, ox+6, oy+12], fill=TAB_D); d.line([ox+9, oy+9, ox+9, oy+12], fill=TAB_D)
    d.ellipse([ox+3, oy+2, ox+12, oy+9], fill=TAB, outline=N)
    d.polygon([(ox+3, oy+4), (ox+4, oy+0), (ox+7, oy+3)], fill=TAB, outline=N); d.polygon([(ox+8, oy+3), (ox+11, oy+0), (ox+12, oy+4)], fill=TAB, outline=N)
    if not back:
        d.point((ox+5, oy+5), fill=N); d.point((ox+10, oy+5), fill=N); d.rectangle([ox+7, oy+7, ox+8, oy+7], fill=PINK); d.line([ox+7, oy+3, ox+7, oy+4], fill=TAB_D)
im = new(48, 64); d = ImageDraw.Draw(im)
for st in range(3):
    cat_front(d, st*16, 0, st, False); cat_front(d, st*16, 48, st, True)
    tmp = new(16, 16); td = ImageDraw.Draw(tmp); cat_side(td, 0, 0, st)
    im.paste(tmp.transpose(Image.FLIP_LEFT_RIGHT), (st*16, 16)); im.paste(tmp, (st*16, 32))
save("characters", "char_cat.png", im)
print("ch3 assets ok")

# ---------- Chapter 4: back lanes ----------
def planks(w, h, pointed=False):
    im = new(w, h); d = ImageDraw.Draw(im)
    for x in range(0, w, 4):
        d.rectangle([x, 0, x+3, h-1], fill=WOOD if (x//4) % 2 == 0 else col(210, 170, 134), outline=N)
        if pointed: d.point((x+1, 0), fill=(0, 0, 0, 0))
    d.line([0, h//4, w-1, h//4], fill=WOOD_D); d.line([0, h*3//4, w-1, h*3//4], fill=WOOD_D)
    return im
save("environments", "env_fence.png", planks(16, 32)); save("environments", "env_plank.png", planks(16, 16))
im = planks(16, 32); d = ImageDraw.Draw(im); d.line([0, 4, 15, 27], fill=N, width=1); d.rectangle([12, 14, 14, 17], fill=YELLOW, outline=N)
save("environments", "env_gate_closed.png", im)
im = new(16, 32); d = ImageDraw.Draw(im)
for y in range(0, 32, 1): pass
d.rectangle([0, 0, 4, 31], fill=WOOD, outline=N); d.line([2, 4, 2, 27], fill=WOOD_D)
save("environments", "env_gate_open.png", im)
def plate(on):
    im = new(16, 16); d = ImageDraw.Draw(im)
    d.rounded_rectangle([1, 1, 14, 14], 3, fill=YELLOW if on else col(150, 146, 170), outline=N)
    d.ellipse([5, 5, 10, 10], fill=WHITE if on else col(110, 106, 134), outline=N)
    if on:
        for p_ in [(7, 0), (7, 15), (0, 7), (15, 7)]: d.point(p_, fill=WHITE)
    return im
save("environments", "env_plate_off.png", plate(False)); save("environments", "env_plate_on.png", plate(True))
im = new(64, 32); d = ImageDraw.Draw(im)
box(d, 0, 2, 63, 27, col(200, 190, 238)); d.rectangle([2, 5, 20, 14], fill=SKY, outline=N); d.rectangle([24, 5, 40, 14], fill=SKY, outline=N)
d.line([0, 19, 63, 19], fill=PINK); d.rectangle([54, 18, 62, 22], fill=YELLOW, outline=N)
for x in (6, 44): d.ellipse([x, 22, x+11, 31], fill=N)
save("environments", "env_van.png", im)
im = new(16, 20); d = ImageDraw.Draw(im)
box(d, 1, 3, 14, 19, WOOD_D); d.line([1, 8, 14, 8], fill=N); d.line([1, 15, 14, 15], fill=N)
d.ellipse([1, 0, 14, 7], fill=col(130, 176, 236), outline=N); d.line([4, 3, 8, 3], fill=WHITE)
save("environments", "env_barrel.png", im)
im = new(16, 32); d = ImageDraw.Draw(im)
d.line([8, 12, 8, 31], fill=GREEN_D, width=2); d.ellipse([1, 20, 7, 25], fill=GREEN, outline=N); d.ellipse([9, 22, 15, 27], fill=GREEN, outline=N)
for ang in range(0, 360, 40):
    x = 8 + 6*math.cos(math.radians(ang)); y = 7 + 6*math.sin(math.radians(ang)); d.ellipse([x-2, y-2, x+2, y+2], fill=YELLOW, outline=N)
d.ellipse([5, 4, 11, 10], fill=col(120, 80, 50), outline=N)
save("environments", "env_sunflower.png", im)
im = new(64, 32); d = ImageDraw.Draw(im)
d.line([0, 3, 63, 5], fill=N)
for x, c in [(4, WHITE), (24, PINK), (44, SKY)]:
    d.polygon([(x, 4), (x+16, 5), (x+16, 26), (x+8, 29), (x, 25)], fill=c, outline=N)
save("environments", "env_laundry.png", im)
im = new(6, 6); d = ImageDraw.Draw(im); d.ellipse([0, 0, 5, 5], fill=YELLOW, outline=N); d.point((2, 2), fill=WHITE)
save("environments", "env_cap.png", im)
im = new(2, 2); d = ImageDraw.Draw(im); d.rectangle([0, 0, 1, 1], fill=N); save("characters", "fx_ant.png", im)
print("ch4 assets ok")

# ---------- Chapter 5: home ----------
im = new(48, 24); d = ImageDraw.Draw(im)
box(d, 0, 0, 47, 23, WOOD); d.line([0, 18, 47, 18], fill=WOOD_D)
box(d, 8, 4, 25, 16, CREAM); d.line([16, 4, 16, 16], fill=WALL_D)
for y in (7, 10, 13): d.line([10, y, 14, y], fill=WALL_D)
save("environments", "env_desk_nopencil.png", im)
im = new(10, 3); d = ImageDraw.Draw(im)
d.rectangle([0, 0, 6, 2], fill=YELLOW, outline=N); d.rectangle([7, 0, 9, 2], fill=col(240, 200, 160), outline=N); d.point((9, 1), fill=N)
save("environments", "env_pencil.png", im)
im = new(12, 12); d = ImageDraw.Draw(im)
d.ellipse([0, 2, 11, 11], fill=WHITE, outline=N); d.ellipse([2, 3, 9, 7], fill=col(250, 246, 236))
for p_ in [(3, 5), (5, 4), (7, 5), (4, 6), (6, 6)]: d.point(p_, fill=col(214, 170, 120))
save("environments", "env_bowl_milk.png", im)
print("ch5 assets ok")

print("assets ok")
