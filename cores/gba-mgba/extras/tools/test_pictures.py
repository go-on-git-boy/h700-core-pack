#!/usr/bin/env python3
"""Draws eight numbered test pictures (our own shapes). PolyForm Noncommercial 1.0.0 (../LICENSE.txt). Needs Pillow.
    python3 test_pictures.py pictures/"""
import os, sys
from PIL import Image, ImageDraw

COLOURS = [(200, 60, 60), (60, 160, 80), (60, 100, 200), (200, 160, 40),
           (140, 80, 180), (40, 160, 170), (220, 110, 40), (110, 120, 130)]
os.makedirs(sys.argv[1], exist_ok=True)
for n, colour in enumerate(COLOURS, 1):
    image = Image.new('RGB', (640, 427))
    d = ImageDraw.Draw(image)
    for y in range(427):
        d.line([(0, y), (639, y)], fill=tuple(c * (427 - y // 2) // 427 for c in colour))
    for i in range(n):
        x = 320 + (i - (n - 1) / 2) * 70
        d.ellipse([x - 28, 186, x + 28, 242], fill=(255, 255, 255), outline=(0, 0, 0), width=3)
    for r in range(0, 200, 20):
        d.arc([320 - r, 213 - r, 320 + r, 213 + r], 200, 340, fill=(255, 255, 255), width=1)
    d.rectangle([4, 4, 635, 422], outline=(255, 255, 255), width=8)
    image.save(os.path.join(sys.argv[1], '%d.png' % n))
