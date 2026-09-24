#!/usr/bin/env python3
"""The one look every model shares, whatever made it: Poly Haven scan, Meshy, the free route.

    tools/forge/grade.py                      every assets/models/*.glb not yet graded
    tools/forge/grade.py assets/models/stove.glb

Grounded realism (decided 2026-09-24): real materials, but nothing glossy and nothing loud.
  - roughness never below ROUGH_MIN (a roughness map is remapped, not dropped); metal stays metal
  - base colour, texture and factor, pulled SATURATION of the way to grey
A graded file is marked in asset.extras, so running it twice changes nothing; tests/smoke.gd
fails any model that was never graded. meshy.py grades its figures itself; after
forge.tscn, run this.
"""
import glob, io, os, sys
from glb import read_glb, write_glb, repack, view

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
ROUGH_MIN = 0.7
SATURATION = 0.8   # 1 keeps the colour, 0 is grey

def grade(path):
    from PIL import Image, ImageEnhance
    js, binc = read_glb(path)
    extras = js.setdefault("asset", {}).setdefault("extras", {})
    if extras.get("graded"):
        return "already graded"
    roles = {}  # image index -> "base" | "mr"
    for m in js.get("materials", []):
        pbr = m.setdefault("pbrMetallicRoughness", {})
        c = pbr.get("baseColorFactor", [1, 1, 1, 1])
        grey = 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
        pbr["baseColorFactor"] = [grey + (v - grey) * SATURATION for v in c[:3]] + [c[3]]
        if "baseColorTexture" in pbr:
            roles.setdefault(js["textures"][pbr["baseColorTexture"]["index"]]["source"], set()).add("base")
        if "metallicRoughnessTexture" in pbr:
            img = js["textures"][pbr["metallicRoughnessTexture"]["index"]]["source"]
            roles.setdefault(img, set()).add(("mr", pbr.get("roughnessFactor", 1.0)))
            pbr["roughnessFactor"] = 1.0
        else:
            pbr["roughnessFactor"] = max(pbr.get("roughnessFactor", 1.0), ROUGH_MIN)
    swap = {}
    for i, rs in roles.items():
        im_js = js["images"][i]
        if "bufferView" not in im_js or len(rs) != 1:
            continue  # an external file, or one image in two roles: leave it alone
        role = next(iter(rs))
        im = Image.open(io.BytesIO(bytes(view(js, binc, im_js["bufferView"]))))
        im.load()
        if role == "base":
            alpha = im.getchannel("A") if im.mode == "RGBA" else None
            out = ImageEnhance.Color(im.convert("RGB")).enhance(SATURATION)
            if alpha is not None:
                out.putalpha(alpha)
        else:  # glTF: G is roughness; R (occlusion) and B (metalness) stay
            f = role[1]
            r, g, b = im.convert("RGB").split()
            g = g.point(lambda v: round(255 * (ROUGH_MIN + (1 - ROUGH_MIN) * min(v * f / 255, 1))))
            out = Image.merge("RGB", (r, g, b))
        buf = io.BytesIO()
        if out.mode == "RGBA":
            out.save(buf, "PNG")
            im_js["mimeType"] = "image/png"
        else:
            out.save(buf, "JPEG", quality=88)
            im_js["mimeType"] = "image/jpeg"
        swap[im_js["bufferView"]] = buf.getvalue()
    extras["graded"] = {"roughness_min": ROUGH_MIN, "saturation": SATURATION}
    write_glb(path, js, repack(js, binc, swap))
    return "graded %d materials, %d textures" % (len(js.get("materials", [])), len(swap))

if __name__ == "__main__":
    for p in sys.argv[1:] or sorted(glob.glob(os.path.join(ROOT, "assets", "models", "*.glb"))):
        print(os.path.relpath(p, ROOT), grade(p))
