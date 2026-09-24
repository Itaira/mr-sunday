"""Reading and writing .glb files by hand: the JSON chunk, the binary chunk, and a repack that
keeps only what is still referenced. Shared by meshy.py and grade.py."""
import io, json, struct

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

def view(js, binc, i):
    bv = js["bufferViews"][i]
    o = bv.get("byteOffset", 0)
    return binc[o:o + bv["byteLength"]]

def jpeg(png):
    try:
        from PIL import Image
    except ImportError:
        return None
    im = Image.open(io.BytesIO(png))
    if im.mode in ("RGBA", "LA") and im.getchannel("A").getextrema()[0] < 255:
        return None  # real transparency: keep the PNG
    buf = io.BytesIO()
    im.convert("RGB").save(buf, "JPEG", quality=88)
    return buf.getvalue()

def repack(js, binc, swap=None):
    """a new binary chunk holding only the views still used; `swap` replaces a view's bytes
    (bufferView index -> bytes); PNG textures without alpha become JPEG"""
    used = {acc["bufferView"] for acc in js["accessors"] if "bufferView" in acc}
    used |= {im["bufferView"] for im in js.get("images", []) if "bufferView" in im}
    swap = dict(swap or {})
    for im in js.get("images", []):
        if im.get("mimeType") == "image/png" and "bufferView" in im:
            jpg = jpeg(bytes(swap.get(im["bufferView"]) or view(js, binc, im["bufferView"])))
            if jpg:
                swap[im["bufferView"]] = jpg
                im["mimeType"] = "image/jpeg"
    out, remap, views = bytearray(), {}, []
    for i, bv in enumerate(js["bufferViews"]):
        if i not in used:
            continue
        data = swap.get(i) or view(js, binc, i)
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
