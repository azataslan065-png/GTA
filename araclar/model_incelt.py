# Model Üretme'den gelen GLB'leri telefona göre inceltir: dokuları küçültür, AO dokusunu atar, kullanılmayan görüntüleri siler.
# Kullanım: python3 -I araclar/model_incelt.py <kaynak yalikent klasörü> godot/model/y
import json, struct, io, sys, os, glob
from PIL import Image
KAT = {"insanlar": (512, 256, 256), "hayvanlar": (512, 256, 256), "esyalar": (256, 256, 128), "araclar": (1024, 512, 256),
       "tekneler": (1024, 512, 256), "binalar": (1024, 512, 256), "hareketler": (64, 64, 64)}
def oku(p):
    b = open(p, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); o = 20 + n
    bn = b[o + 8:o + 8 + struct.unpack("<I", b[o:o + 4])[0]] if o < len(b) else b""
    return j, bn
def yaz(p, j, bn):
    js = json.dumps(j, separators=(",", ":")).encode(); js += b" " * (-len(js) % 4); bn += b"\0" * (-len(bn) % 4)
    out = b"glTF" + struct.pack("<II", 2, 12 + 8 + len(js) + 8 + len(bn)) + struct.pack("<I", len(js)) + b"JSON" + js + struct.pack("<I", len(bn)) + b"BIN\0" + bn
    open(p, "wb").write(out)
def incelt(src, dst, kat):
    B, N, M = KAT[kat]; j, bn = oku(src); rol = {}
    for m in j.get("materials", []):
        m.pop("occlusionTexture", None)
        pb = m.get("pbrMetallicRoughness", {})
        for k, s in (("baseColorTexture", B), ("metallicRoughnessTexture", M)):
            if k in pb: rol[j["textures"][pb[k]["index"]]["source"]] = max(rol.get(j["textures"][pb[k]["index"]]["source"], 0), s)
        for k, s in (("normalTexture", N), ("emissiveTexture", B // 2)):
            if k in m: rol[j["textures"][m[k]["index"]]["source"]] = max(rol.get(j["textures"][m[k]["index"]]["source"], 0), s)
    # yeni ikili: görüntü dışındaki görünümler aynen, görüntüler küçültülmüş
    bvs = j.get("bufferViews", []); imgbv = {im["bufferView"]: i for i, im in enumerate(j.get("images", [])) if "bufferView" in im}
    yeni = b""; kullanilan = set(rol)
    for i, bv in enumerate(bvs):
        d = bn[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]
        if i in imgbv:
            ii = imgbv[i]
            if ii not in kullanilan: d = b""
            else:
                im = Image.open(io.BytesIO(d)); s = rol[ii]; w, h = im.size; k = min(1., s / max(w, h))
                if k < 1: im = im.resize((max(4, int(w * k)), max(4, int(h * k))), Image.LANCZOS)
                buf = io.BytesIO(); alfa = im.mode in ("RGBA", "LA") and im.getextrema()[-1][0] < 250
                if alfa: im.save(buf, "PNG", optimize=True); j["images"][ii]["mimeType"] = "image/png"
                else: im.convert("RGB").save(buf, "JPEG", quality=85); j["images"][ii]["mimeType"] = "image/jpeg"
                d = buf.getvalue()
        yeni += b"\0" * (-len(yeni) % 4); bv["byteOffset"] = len(yeni); bv["byteLength"] = len(d); yeni += d
    j["buffers"][0]["byteLength"] = len(yeni) + (-len(yeni) % 4)
    yaz(dst, j, yeni)
src, dst = sys.argv[1], sys.argv[2]; t0 = t1 = 0
for f in sorted(glob.glob(src + "/*/*.glb")):
    kat = os.path.basename(os.path.dirname(f)); os.makedirs(dst + "/" + kat, exist_ok=True); o = dst + "/" + kat + "/" + os.path.basename(f)
    incelt(f, o, kat); t0 += os.path.getsize(f); t1 += os.path.getsize(o)
print("önce %.0f MB, sonra %.0f MB" % (t0 / 1e6, t1 / 1e6))
