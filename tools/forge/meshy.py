#!/usr/bin/env python3
"""Fill slots with Meshy (paid API): concept image -> textured model -> rig -> motions.

    MESHY_API_KEY=msy_... tools/forge/meshy.py concept guide cabin   # 6 credits each: look before paying for 3D
    MESHY_API_KEY=msy_... tools/forge/meshy.py model guide cabin     # 30 each (+5 rig, +3 a motion for figures)
    tools/forge/meshy.py balance

Prompts, sizes and motions come from tools/forge/prompts.json. Every task id is kept in
build/sources/meshy/<slot>.json, so a run that stops half-way resumes without paying twice.
Meshy deletes API outputs after 3 days: everything is downloaded the moment it is ready.

Things (no "figure"): the model goes to build/sources/meshy/<slot>.glb and into the forge manifest;
then `godot --headless --path . res://tools/forge/forge.tscn -- <slot>` cuts it into the slot.
Figures (humanoid): rigged, their motions baked in and named after the motions the Actor asks for
("idle", "sit", "row"), and written straight to assets/models/<slot>.glb. Library motions are ids
from Meshy's animation library; anything else is a text prompt for Text to Motion.
"""
import base64, json, os, struct, sys, time, urllib.request, urllib.error

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT = os.path.join(ROOT, "build", "sources", "meshy")
API = "https://api.meshy.ai/openapi/"
KEY = os.environ.get("MESHY_API_KEY", "")
IMAGE_MODEL = "nano-banana-2"

# --- the API --------------------------------------------------------------------------------------
def call(method, path, body=None):
    req = urllib.request.Request(API + path, method=method,
                                 data=json.dumps(body).encode() if body is not None else None,
                                 headers={"Authorization": "Bearer " + KEY, "Content-Type": "application/json"})
    for attempt in range(6):
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                return json.load(r)
        except urllib.error.HTTPError as e:
            msg = e.read().decode(errors="replace")[:300]
            if e.code == 429 or e.code >= 500:  # queue full or a hiccup: wait, then again
                time.sleep(10 * (attempt + 1))
                continue
            sys.exit(f"{method} {path}: {e.code} {msg}")
    sys.exit(f"{method} {path}: gave up")

def run(kind, body, label):
    """create a task and wait for it; returns the finished task"""
    tid = call("POST", kind, body)["result"]
    print(f"  {label}: task {tid}", flush=True)
    return wait(kind, tid, label)

def wait(kind, tid, label):
    while True:
        t = call("GET", f"{kind}/{tid}")
        if t["status"] in ("SUCCEEDED", "FAILED", "CANCELED"):
            if t["status"] != "SUCCEEDED":
                sys.exit(f"  {label}: {t['status']} {t.get('task_error', {}).get('message', '')}")
            print(f"  {label}: done ({t.get('consumed_credits', '?')} credits)", flush=True)
            return t
        time.sleep(8)

def fetch(url, dst):
    with urllib.request.urlopen(url, timeout=300) as r, open(dst, "wb") as f:
        f.write(r.read())
    print("  saved", os.path.relpath(dst, ROOT), flush=True)
    return dst

# --- state, so nothing is paid for twice -----------------------------------------------------------
def load_state(slot):
    p = os.path.join(OUT, slot + ".json")
    return json.load(open(p)) if os.path.exists(p) else {}

def save_state(slot, st):
    json.dump(st, open(os.path.join(OUT, slot + ".json"), "w"), indent=2)

# --- steps ----------------------------------------------------------------------------------------
def concept(slot, spec, prompts, st):
    png = os.path.join(OUT, slot + "_concept.png")
    if st.get("concept") and os.path.exists(png):
        return
    fig = spec.get("figure")
    body = {"ai_model": IMAGE_MODEL, "remove_background": True,
            "prompt": spec["prompt"] + (prompts["_figure"] if fig else "") + prompts["_style"]}
    if fig:
        body["pose_mode"] = "a-pose"
    t = run("v1/text-to-image", body, slot + " concept")
    fetch(t["image_urls"][0], png)
    st["concept"] = t["id"]
    save_state(slot, st)

def model(slot, spec, st):
    glb = os.path.join(OUT, slot + ".glb")
    if not (st.get("model") and os.path.exists(glb)):
        body = {"input_task_id": st["concept"], "ai_model": "latest", "should_texture": True,
                "enable_pbr": False, "texture_resolution": "2k", "should_remesh": True,
                "topology": "triangle", "target_polycount": max(spec.get("tris", 3000), 100),
                "target_formats": ["glb"]}
        if spec.get("figure"):
            body["pose_mode"] = "a-pose"
        t = run("v1/image-to-3d", body, slot + " model")
        fetch(t["model_urls"]["glb"], glb)
        st["model"] = t["id"]
        save_state(slot, st)
    return glb

def to_manifest(slot, spec, glb):
    path = os.path.join(HERE, "models.json")
    manifest = json.load(open(path))
    entry = {"src": "res://" + os.path.relpath(glb, ROOT), "tris": spec.get("tris", 3000)}
    for k in ("height", "yaw"):
        if k in spec:
            entry[k] = spec[k]
    if "scale_xyz_to" in spec:
        entry["scale_xyz_to"] = spec["scale_xyz_to"]
    manifest[slot] = entry
    json.dump(manifest, open(path, "w"), indent=2)
    print(f"  forge manifest: {slot}")

def figure(slot, spec, st):
    """rig the model, give it its motions, write assets/models/<slot>.glb"""
    if not st.get("rig"):
        t = run("v1/rigging", {"input_task_id": st["model"], "height_meters": spec.get("height", 1.7)},
                slot + " rig")
        st["rig"] = t["id"]
        save_state(slot, st)
    motions = spec.get("motions", {})
    library = {m: a for m, a in motions.items() if isinstance(a, int)}
    clips = []  # (file, [motion names in clip order])
    if library:
        f = os.path.join(OUT, slot + "_library.glb")
        if not os.path.exists(f):
            t = run("v1/animations", {"rig_task_id": st["rig"], "action_ids": list(library.values())},
                    slot + " motions " + ",".join(library))
            fetch(t["result"]["animation_glb_url"], f)
        clips.append((f, list(library)))
    for m, text in motions.items():
        if isinstance(text, int):
            continue
        f = os.path.join(OUT, f"{slot}_{m}.glb")
        if not os.path.exists(f):
            key = "motion_" + m
            if not st.get(key):
                t = run("v1/text-to-motion", {"prompt": text["prompt"], "mode": text.get("mode", "prime"),
                                           "duration": text.get("duration", 4)}, f"{slot} {m} motion")
                st[key] = t["id"]
                save_state(slot, st)
            t = run("v1/animations", {"rig_task_id": st["rig"], "motion_task_id": st[key]}, f"{slot} {m} on rig")
            fetch(t["result"]["animation_glb_url"], f)
        clips.append((f, [m]))
    if not clips:  # no motions asked for: the plain rig
        f = os.path.join(OUT, slot + "_rigged.glb")
        if not os.path.exists(f):
            fetch(wait("v1/rigging", st["rig"], slot + " rig")["result"]["rigged_character_glb_url"], f)
        clips.append((f, []))
    dst = os.path.join(ROOT, "assets", "models", slot + ".glb")
    merge(clips, dst)
    print("  wrote", os.path.relpath(dst, ROOT))

# --- glb: rename clips after motions, and gather clips from files that share one rig ----------------
def read_glb(path):
    data = open(path, "rb").read()
    assert data[:4] == b"glTF", path + " is not a glb"
    js, binc, off = None, b"", 12
    while off < len(data):
        n, kind = struct.unpack_from("<II", data, off)
        chunk = data[off + 8: off + 8 + n]
        if kind == 0x4E4F534A:
            js = json.loads(chunk)
        elif kind == 0x004E4942:
            binc = chunk
        off += 8 + n
    return js, bytearray(binc)

def write_glb(path, js, binc):
    j = json.dumps(js, separators=(",", ":")).encode()
    j += b" " * (-len(j) % 4)
    binc = bytes(binc) + b"\0" * (-len(binc) % 4)
    js_len = 12 + 8 + len(j) + (8 + len(binc) if binc else 0)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, js_len))
        f.write(struct.pack("<II", len(j), 0x4E4F534A) + j)
        if binc:
            f.write(struct.pack("<II", len(binc), 0x004E4942) + binc)

def merge(clips, dst):
    """the first file is the base (mesh, skin, its clips); later files add only their clips, whose
    channels point at nodes by index, so every file must be the same rig exported the same way"""
    base, binc = read_glb(clips[0][0])
    _rename(base, clips[0][1])
    names = [n.get("name") for n in base["nodes"]]
    for path, motions in clips[1:]:
        js, b = read_glb(path)
        if [n.get("name") for n in js["nodes"]] != names:
            sys.exit(f"{path}: not the same rig as {clips[0][0]}; can't merge its clip")
        _rename(js, motions)
        binc += b"\0" * (-len(binc) % 4)
        shift = len(binc)
        binc += b
        views, accs = {}, {}
        for anim in js.get("animations", []):
            for s in anim["samplers"]:
                for k in ("input", "output"):
                    a = s[k]
                    if a not in accs:
                        acc = dict(js["accessors"][a])
                        v = acc["bufferView"]
                        if v not in views:
                            bv = dict(js["bufferViews"][v])
                            bv["byteOffset"] = bv.get("byteOffset", 0) + shift
                            bv["buffer"] = 0
                            base["bufferViews"].append(bv)
                            views[v] = len(base["bufferViews"]) - 1
                        acc["bufferView"] = views[v]
                        base["accessors"].append(acc)
                        accs[a] = len(base["accessors"]) - 1
                    s[k] = accs[a]
            base.setdefault("animations", []).append(anim)
    _metres(base, binc)
    write_glb(dst, base, _repack(base, binc))

def _floats(js, binc, a):
    """(offset, count) of an accessor's float data, for editing in place"""
    acc = js["accessors"][a]
    assert acc["componentType"] == 5126 and "sparse" not in acc
    bv = js["bufferViews"][acc["bufferView"]]
    assert bv.get("byteStride", 0) in (0, {"SCALAR": 4, "VEC3": 12, "VEC4": 16, "MAT4": 64}[acc["type"]])
    n = {"SCALAR": 1, "VEC3": 3, "VEC4": 4, "MAT4": 16}[acc["type"]]
    return bv.get("byteOffset", 0) + acc.get("byteOffset", 0), acc["count"] * n

def _metres(js, binc):
    """Meshy's rig is in centimetres under an armature scaled 0.01. Godot sizes a model (collision,
    framing) by mesh bounds times node transforms, which that makes a hundred times too small, so
    fold the 0.01 into the bones: their translations, the bind matrices and animated translations"""
    for root in js["scenes"][0]["nodes"]:
        node = js["nodes"][root]
        s = node.get("scale", [1, 1, 1])
        if abs(s[0] - s[1]) > 1e-6 or abs(s[0] - s[2]) > 1e-6 or abs(s[0] - 1) < 1e-6:
            continue
        k = s[0]
        del node["scale"]
        joints = set(j for sk in js.get("skins", []) for j in sk["joints"])
        for j in joints:
            if "translation" in js["nodes"][j]:
                js["nodes"][j]["translation"] = [v * k for v in js["nodes"][j]["translation"]]
        done = set()
        for sk in js.get("skins", []):  # IBM' = S(k) * IBM: rows 0-2 of each column-major matrix
            a = sk["inverseBindMatrices"]
            if a in done:
                continue
            done.add(a)
            off, n = _floats(js, binc, a)
            vals = list(struct.unpack_from(f"<{n}f", binc, off))
            for i in range(n):
                if i % 4 != 3:
                    vals[i] *= k
            struct.pack_into(f"<{n}f", binc, off, *vals)
        for anim in js.get("animations", []):
            for ch in anim["channels"]:
                a = anim["samplers"][ch["sampler"]]["output"]
                if ch["target"]["path"] != "translation" or ch["target"].get("node") not in joints or a in done:
                    continue
                done.add(a)
                off, n = _floats(js, binc, a)
                vals = [v * k for v in struct.unpack_from(f"<{n}f", binc, off)]
                struct.pack_into(f"<{n}f", binc, off, *vals)

def _repack(js, binc):
    """a new binary chunk holding only the views still used; PNG textures without alpha become JPEG"""
    used = {acc["bufferView"] for acc in js["accessors"] if "bufferView" in acc}
    used |= {im["bufferView"] for im in js.get("images", []) if "bufferView" in im}
    swap = {}
    for im in js.get("images", []):
        if im.get("mimeType") == "image/png" and "bufferView" in im:
            jpg = _jpeg(bytes(_view(js, binc, im["bufferView"])))
            if jpg:
                swap[im["bufferView"]] = jpg
                im["mimeType"] = "image/jpeg"
    out, remap, views = bytearray(), {}, []
    for i, bv in enumerate(js["bufferViews"]):
        if i not in used:
            continue
        data = swap.get(i) or _view(js, binc, i)
        out += b"\0" * (-len(out) % 4)
        nb = dict(bv, byteOffset=len(out), byteLength=len(data), buffer=0)
        out += data
        remap[i] = len(views)
        views.append(nb)
    js["bufferViews"] = views
    for acc in js["accessors"]:
        if "bufferView" in acc:
            acc["bufferView"] = remap[acc["bufferView"]]
    for im in js.get("images", []):
        if "bufferView" in im:
            im["bufferView"] = remap[im["bufferView"]]
    js["buffers"] = [{"byteLength": len(out)}]
    return out

def _view(js, binc, i):
    bv = js["bufferViews"][i]
    o = bv.get("byteOffset", 0)
    return binc[o:o + bv["byteLength"]]

def _jpeg(png):
    try:
        from PIL import Image
        import io
    except ImportError:
        return None
    im = Image.open(io.BytesIO(png))
    if im.mode in ("RGBA", "LA") and im.getchannel("A").getextrema()[0] < 255:
        return None  # real transparency: keep the PNG
    buf = io.BytesIO()
    im.convert("RGB").save(buf, "JPEG", quality=88)
    return buf.getvalue()

def _rename(js, motions):
    anims = js.get("animations", [])
    if motions and len(anims) != len(motions):
        print(f"  warning: {len(anims)} clips for {len(motions)} motions; names kept")
        return
    for a, m in zip(anims, motions):
        a["name"] = m

# --------------------------------------------------------------------------------------------------
def main(args):
    if not KEY:
        sys.exit("set MESHY_API_KEY")
    os.makedirs(OUT, exist_ok=True)
    print("balance:", call("GET", "v1/balance")["balance"])
    if not args or args[0] == "balance":
        return
    stage, slots = args[0], args[1:]
    prompts = json.load(open(os.path.join(HERE, "prompts.json")))
    for slot in slots:
        spec, st = prompts[slot], load_state(slot)
        print(slot, flush=True)
        concept(slot, spec, prompts, st)
        if stage == "model":
            glb = model(slot, spec, st)
            if spec.get("figure") and spec.get("rig", True):
                figure(slot, spec, st)
            else:
                to_manifest(slot, spec, glb)
    print("balance:", call("GET", "v1/balance")["balance"])

if __name__ == "__main__":
    main(sys.argv[1:])
