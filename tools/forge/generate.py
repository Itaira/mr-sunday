#!/usr/bin/env python3
"""Generate models from text with free Hugging Face Spaces, then hand them to the forge.

    HF_TOKEN=... tools/forge/generate.py guide cabin tree_a     # -> build/sources/generated/<slot>.glb
    tools/forge/generate.py --concept-only guide                # just the concept images

Pipeline per slot (prompts in tools/forge/prompts.json):
  1. concept image: FLUX.1-schnell (Apache-2.0) on its official Space, two seeds
  2. image to 3D:   TRELLIS.2 (MIT) on microsoft/TRELLIS.2 -> textured .glb
  3. forge entry:   adds/updates tools/forge/models.json so `forge.tscn -- <slot>` converts it

Needs a free Hugging Face token in HF_TOKEN: anonymous ZeroGPU quota is usually already spent.
Figures come out unrigged; rig them (Mixamo / AccuRig / Meshy) before they can play motions.
"""
import json, os, shutil, sys, time
from gradio_client import Client, handle_file

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT = os.path.join(ROOT, "build", "sources", "generated")
TOKEN = os.environ.get("HF_TOKEN") or None

def _client(space):  # gradio_client 2.x renamed hf_token to token
    try:
        return Client(space, token=TOKEN, verbose=False)
    except TypeError:
        return Client(space, hf_token=TOKEN, verbose=False)

def _path(r):
    if isinstance(r, (list, tuple)):
        r = r[0]
    if isinstance(r, dict):
        r = r.get("path") or r.get("value")
    return r

def concept(slot, spec, prompts, seeds=(11, 23)):
    paths = [os.path.join(OUT, f"{slot}_concept_{i}.webp") for i in range(len(seeds))]
    if all(os.path.exists(p) for p in paths):  # drawn already: don't spend quota again
        return paths
    c = _client("black-forest-labs/FLUX.1-schnell")
    text = spec["prompt"] + (prompts["_figure"] if spec.get("figure") else "") + prompts["_style"]
    paths = []
    for i, seed in enumerate(seeds):
        img, _ = c.predict(text, seed, False, 1024, 1024, 4, api_name="/infer")
        dst = os.path.join(OUT, f"{slot}_concept_{i}.webp")
        shutil.copy(_path(img), dst)
        paths.append(dst)
        print("concept", os.path.relpath(dst, ROOT))
    return paths

def to_3d(slot, image):
    c = _client("microsoft/TRELLIS.2")
    c.predict(api_name="/start_session")
    image = _path(c.predict(handle_file(image), api_name="/preprocess_image"))  # cuts the background
    c.predict(handle_file(image), 0, "1024", api_name="/image_to_3d")
    # the Space won't decimate below 100k faces; the forge cuts it to the slot's budget
    glb = c.predict(100000, 1024, api_name="/extract_glb")
    dst = os.path.join(OUT, f"{slot}.glb")
    shutil.copy(_path(glb), dst)
    print("model  ", os.path.relpath(dst, ROOT))
    return dst

def main(args):
    only_concept = "--concept-only" in args
    slots = [a for a in args if not a.startswith("--")]
    prompts = json.load(open(os.path.join(HERE, "prompts.json")))
    manifest_path = os.path.join(HERE, "models.json")
    manifest = json.load(open(manifest_path))
    os.makedirs(OUT, exist_ok=True)
    for slot in slots:
        spec = prompts[slot]
        for attempt in range(3):
            try:
                images = concept(slot, spec, prompts)
                if only_concept:
                    break
                glb = to_3d(slot, images[0])
                entry = {"src": "res://" + os.path.relpath(glb, ROOT), "tris": spec.get("tris", 3000)}
                if "height" in spec:
                    entry["height"] = spec["height"]
                manifest[slot] = entry
                json.dump(manifest, open(manifest_path, "w"), indent=2)
                break
            except Exception as e:  # a busy Space: wait and try again
                print(f"{slot}: {e!r}"[:300])
                if "quota" in str(e).lower():  # retrying only burns what's left
                    sys.exit("ZeroGPU quota spent; it refills over the day (or with HF PRO)")
                time.sleep(30)

if __name__ == "__main__":
    main(sys.argv[1:])
