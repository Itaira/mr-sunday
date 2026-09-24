#!/usr/bin/env python3
"""Download Poly Haven (CC0) models as glTF with their textures, for tools/forge to convert.

    tools/forge/polyhaven.py barrel_stove wall_clock        -> build/sources/polyhaven/<id>/<id>_1k.gltf
    tools/forge/polyhaven.py --res 2k barrel_stove

Poly Haven assets are CC0: no attribution required, commercial use allowed (polyhaven.com/license).
"""
import json, os, sys, urllib.request

ROOT = os.path.join(os.path.dirname(__file__), "..", "..", "build", "sources", "polyhaven")

def get(url):
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "mr-sunday-forge"})) as r:
        return r.read()

def fetch(asset, res="1k"):
    files = json.loads(get(f"https://api.polyhaven.com/files/{asset}"))
    entry = files["gltf"][res]["gltf"]
    out = os.path.join(ROOT, asset)
    os.makedirs(out, exist_ok=True)
    main = os.path.join(out, os.path.basename(entry["url"]))
    if not os.path.exists(main):
        open(main, "wb").write(get(entry["url"]))
    for rel, inc in entry.get("include", {}).items():
        p = os.path.join(out, rel)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        if not os.path.exists(p):
            open(p, "wb").write(get(inc["url"]))
    print("fetched", os.path.relpath(main))

if __name__ == "__main__":
    args = sys.argv[1:]
    res = "1k"
    if args[:1] == ["--res"]:
        res, args = args[1], args[2:]
    for a in args:
        fetch(a, res)
