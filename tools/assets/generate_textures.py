import os
import math
import random
from PIL import Image

def generate_water_foam(filename):
    # Generates a 256x256 seamless organic water foam texture
    width, height = 256, 256
    data = bytearray(width * height * 4)
    
    # Harmonic Voronoi-like foam cell synthesis
    random.seed(1234)
    for y in range(height):
        v = y / float(height) * math.tau
        for x in range(width):
            u = x / float(width) * math.tau
            
            # 3 overlapping rotating sinusoidal cellular lattices
            f1 = math.sin(u * 5.0 + math.sin(v * 4.0)) + math.cos(v * 5.0 - math.sin(u * 4.0))
            f2 = math.sin((u + v) * 4.0 + math.cos(u * 3.0)) + math.cos((u - v) * 4.0)
            f3 = math.sin(u * 9.0 + v * 7.0) * 0.5
            
            val = (f1 + f2 + f3) * 0.35
            
            # Sharp cell boundary ridge filter
            ridge = abs(val)
            foam = 1.0 - smoothstep(0.12, 0.45, ridge)
            
            idx = (y * width + x) * 4
            if foam > 0.05:
                alpha = int(clamp(foam * 240.0, 0.0, 240.0))
                data[idx] = 245
                data[idx+1] = 250
                data[idx+2] = 255
                data[idx+3] = alpha
            else:
                data[idx] = 0
                data[idx+1] = 0
                data[idx+2] = 0
                data[idx+3] = 0
                
    im = Image.frombytes("RGBA", (width, height), bytes(data))
    im.save(filename, optimize=True)
    print(f"Generated {filename} ({os.path.getsize(filename)/1024:.1f} KB)")

def generate_shore_foam_strip(filename):
    # Generates a 256x128 seamless leading shoreline wash foam strip
    width, height = 256, 128
    data = bytearray(width * height * 4)
    
    for y in range(height):
        v = y / float(height) # 0 = deep, 1 = crest / leading edge
        for x in range(width):
            u = x / float(width) * math.tau
            
            # Scalloped wave crest edge
            edge = 0.65 + math.sin(u * 3.0) * 0.12 + math.sin(u * 7.0 + 1.2) * 0.06
            dist = abs(v - edge)
            
            # Bubbly trailing foam lace
            noise = math.sin(u * 14.0 + v * 12.0) * 0.25 + math.cos(u * 22.0 - v * 18.0) * 0.15
            
            if v <= edge + 0.08:
                fade = math.exp(-dist * 12.0) + noise
                alpha = int(clamp(fade * 255.0, 0.0, 255.0))
                idx = (y * width + x) * 4
                data[idx] = 252
                data[idx+1] = 254
                data[idx+2] = 255
                data[idx+3] = alpha
            else:
                idx = (y * width + x) * 4
                data[idx] = 0
                data[idx+1] = 0
                data[idx+2] = 0
                data[idx+3] = 0
                
    im = Image.frombytes("RGBA", (width, height), bytes(data))
    im.save(filename, optimize=True)
    print(f"Generated {filename} ({os.path.getsize(filename)/1024:.1f} KB)")

def smoothstep(edge0, edge1, x):
    t = clamp((x - edge0) / (edge1 - edge0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)

def clamp(v, mn, mx):
    return max(mn, min(mx, v))

if __name__ == '__main__':
    os.makedirs('assets/textures', exist_ok=True)
    generate_water_foam('assets/textures/water_foam.png')
    generate_shore_foam_strip('assets/textures/shore_foam.png')
    print("All foam textures created successfully!")
