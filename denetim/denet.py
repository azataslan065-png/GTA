"""Yalıkent kör denetimi (ortak-oyun deposundaki düzenin uyarlaması). Gemini ve Groq aynı kodu ayrı ayrı okur, birbirinin iddiasını çürütür;
Gemini ayrıca oyun karelerine bakar. İstek: denetim/istek.json. Sonuç: issue yorumu + günlük + denetim_<kim>.json. Oyunu değiştirmez, yayın yapmaz."""
import base64, glob, json, os, re, subprocess, sys, time, urllib.error, urllib.request
KIM = os.environ.get("KIM", "gemini"); P = json.load(open("denetim/istek.json", encoding="utf-8")); DENE = "--dene" in sys.argv
GEM = os.environ.get("GEMINI_API_KEY", "").strip(); GRQ = os.environ.get("GROQ_API_KEY", "").strip(); AD = {"gemini": "Gemini", "groq": "Groq"}; DIGER = "groq" if KIM == "gemini" else "gemini"
def hata(e):
    try: m = json.loads(e.read())["error"]["message"]
    except Exception: m = type(e).__name__
    for k in (GEM, GRQ): m = m.replace(k, "***") if k else m
    return f"{getattr(e, 'code', '')} {m[:220]}"
def al(url, veri, bas):
    r = urllib.request.Request(url, data=json.dumps(veri).encode() if veri else None, headers={"Content-Type": "application/json", "User-Agent": "yalikent-denetim/1", **bas})
    with urllib.request.urlopen(r, timeout=100) as c: return json.load(c)
G = "https://generativelanguage.googleapis.com/v1beta/"; _ml = []
def modeller():
    if not _ml:
        L = []
        for m in al(G + "models?pageSize=1000", None, {"x-goog-api-key": GEM}).get("models", []):
            a = m["name"].split("/")[-1]; s = re.match(r"gemini-(\d+(?:\.\d+)?)", a)
            if s and "generateContent" in m.get("supportedGenerationMethods", []) and not re.search(r"image|tts|audio|live|embed|robot|computer|omni|research|latest|custom", a): L.append(("flash" in a, "lite" not in a, float(s.group(1)), a))
        _ml.extend(x[-1] for x in sorted(L, reverse=True)[:8])
    return _ml
def gemini(parcalar):
    if not GEM: return None, None
    for tur in range(2):
        try: ML = modeller()
        except Exception as e: print("model listesi", hata(e)); time.sleep(20); continue
        for m in list(ML):
            try:
                c = (al(G + f"models/{m}:generateContent", {"contents": [{"role": "user", "parts": parcalar}]}, {"x-goog-api-key": GEM}).get("candidates") or [{}])[0]
                y = "".join(p.get("text", "") for p in c.get("content", {}).get("parts", []) if not p.get("thought")).strip()
                if y and c.get("finishReason") == "STOP": return m, y
                print(m, "eksik", c.get("finishReason"))
            except Exception as e:
                print(m, hata(e))
                if getattr(e, "code", 0) in (404, 429) and m in _ml and len(_ml) > 1: _ml.remove(m)
        time.sleep(30)
    return None, None
_son = [0.]
def groq(metin):
    if not GRQ: return None, None
    m = "openai/gpt-oss-120b"
    for i in range(4):
        time.sleep(max(0, 62 - (time.time() - _son[0]))); _son[0] = time.time()   # ücretsiz yolun dakikalık sınırı
        try:
            c = al("https://api.groq.com/openai/v1/chat/completions", {"model": m, "messages": [{"role": "user", "content": metin}], "max_completion_tokens": 3000, "reasoning_effort": "medium"}, {"Authorization": "Bearer " + GRQ})
            y = (c["choices"][0]["message"].get("content") or "").strip()
            if y: return m, y
            print("groq boş", c["choices"][0].get("finish_reason"))
        except Exception as e:
            print("groq", hata(e))
            if getattr(e, "code", 0) == 401: return None, "ANAHTAR"
    return None, None
def sor(metin, kim): return groq(metin) if kim == "groq" else gemini([{"text": metin}])
def jsn(y): return json.loads(re.search(r"\{.*\}", y or "", re.S).group(0))
ISTEM = """Sen bir Godot 4.8 (GDScript) kod denetçisisin. Aşağıda Türkçe, telefonda oynanan bir açık dünya şehir oyunundan (Yalıkent) kod var. İSTENEN davranış:
%s

Kodu satır satır oku; isteğe ya da kodun kendi açıklamalarına aykırı davranan, oyuncunun göreceği GERÇEK hataları bul. Hata olmayabilir de: emin olmadığını, üslubu, "olabilir" türü uyarıları yazma. Verilmeyen fonksiyonların doğru çalıştığını varsay. Yeni özellik önerme. Her maddeyi yazmadan önce KENDİN ÇÜRÜTMEYE çalış. İddian diğer denetçiye çürüttürülecek; kanıtsız madde silinir.
Notlar: +Z ileri, yön (sin yaw, cos yaw); dt saniye; o = oyun kökü; e = yaya kaydı; dk = dokunmatik düğmeler; al(ad) = basılma anı (bir kez), bas(ad) = basılı mı.
YALNIZ şu JSON'u yaz: {"bulgular": [{"fonksiyon": "ad", "satir": "hatalı satırın aynısı", "neden": "oyuncu ne görür", "kanit": "adım adım somut değerler", "sinama": "nasıl denenir"}]} (hata yoksa boş liste)

=== KOD ===
%s"""
CURUT = """Sen kıdemli bir Godot 4.8 (GDScript) uzmanısın. Başka bir denetçi aşağıdaki kod için hata iddiaları yazdı; sık sık yanılır. Her iddiayı ÇÜRÜTMEYE çalış: kodu izle, somut değer koyup hesapla.
İstenen davranış: %s
İddialar (JSON): %s
YALNIZ şu JSON'u yaz: {"karar": [{"no": 1, "gercek": true ya da false, "neden": "en fazla 30 kelime, somut"}]}. Kodda gösterilemeyen, varsayıma dayanan ya da isteğe zaten uyan iddia false'tur.

=== KOD ===
%s"""
GOZ = """Sen AAA oyun stüdyosunda çalışan titiz bir sanat yönetmenisin. Ekteki görüntüler Yalıkent adlı Türkçe mobil açık dünya oyununun gerçek kareleri. Hedef: bu işi meslek edinmiş birini etkileyecek gerçekçilik ve düzen.
Karelere acımasız ama dürüst bak: ışık, gölge, malzeme, ölçek, insan duruşu, su, bitki, boşluk, arayüz okunurluğu, düğme yerleşimi. Yalnız GÖRDÜĞÜNÜ yaz, hangi karede ve nerede olduğunu söyle. Övgüyle yer doldurma.
YALNIZ şu JSON'u yaz: {"genel": "2 cümle", "maddeler": [{"kare": "dosya adı", "yer": "karede neresi", "sorun": "ne yanlış görünüyor", "oneri": "somut düzeltme", "onem": 1-5}]} (en önemliden başla, en çok 12 madde)"""
duz = lambda t: re.sub(r"\s+", "", re.sub(r"#.*", "", str(t)))
def bol(dosyalar, tuzaklar, sinir=8500):
    out = []
    for d in dosyalar:
        yol, _, secim = d.partition("#"); s = open("godot/kod/" + yol, encoding="utf-8").read()
        for t in tuzaklar:
            if t["dosya"] == yol: assert s.count(t["eski"]) == 1, t["eski"]; s = s.replace(t["eski"], t["yeni"])
        F = re.split(r"(?m)^(?=(?:static )?func )", s); bas = F[0][:1800]; sec = secim.split(",") if secim else None; g = ""
        for f in F[1:]:
            if sec and re.match(r"(?:static )?func (\w+)", f).group(1) not in sec: continue
            if g and len(g) + len(f) > sinir: out.append(f"# DOSYA {yol} (değişkenler)\n{bas}\n# ...\n{g}"); g = ""
            g += f
        if g: out.append(f"# DOSYA {yol} (değişkenler)\n{bas}\n# ...\n{g}")
    return out
def kod():
    parca = bol(P["dosyalar"], P.get("tuzak", [])); kal, el, bozuk, mod = [], [], 0, None
    if DENE: print(len(parca), [len(x) for x in parca]); return
    for i, k in enumerate(parca):
        m, y = sor(ISTEM % (P["istek"], k), KIM); mod = m or mod
        try: B = jsn(y)["bulgular"]
        except Exception: bozuk += 1; print("okunamadı", i, (y or "")[:200]); continue
        ad = []
        for b in B:
            st = [duz(x) for x in str(b.get("satir", "")).splitlines() if len(duz(x)) > 5]
            if not st or not all(x in duz(k) for x in st): el.append(dict(b, eleme="gösterdiği satır kodda yok"))
            elif len(str(b.get("kanit", ""))) < 25: el.append(dict(b, eleme="kanıt yok"))
            else: ad.append(b)
        if not ad: continue
        _, c = sor(CURUT % (P["istek"], json.dumps([{"no": n, **{a: b.get(a, "") for a in ("fonksiyon", "satir", "neden", "kanit")}} for n, b in enumerate(ad, 1)], ensure_ascii=False), k), DIGER)
        try: K = {int(x["no"]): x for x in jsn(c)["karar"]}
        except Exception: K = {}
        for n, b in enumerate(ad, 1):
            v = K.get(n)
            if v and v.get("gercek") is not True: el.append(dict(b, eleme=f"{AD[DIGER]} çürüttü: {v.get('neden', '')}"))
            else: kal.append(dict(b, dogrulama=f"{AD[DIGER]} de doğruladı: {v.get('neden', '')}" if v else f"{AD[DIGER]} bakamadı"))
    izi = lambda t, b: duz(t["iz"]) in duz(b.get("satir", "")); T = P.get("tuzak", [])
    yak = [t["ad"] for t in T if any(izi(t, b) for b in kal + el)]; ger = [b for b in kal if not any(izi(t, b) for t in T)]
    son = {"tur": P["ad"], "kim": KIM, "model": mod, "parca": len(parca), "okunamayan": bozuk, "tuzak": [len(yak), len(T), yak], "bulgular": ger, "elenen": el}
    g = "\n\n".join(f"**{i}. {b.get('fonksiyon')}**\n`{str(b.get('satir', '')).strip()[:300]}`\nNe olur: {b.get('neden')}\nKanıt: {b.get('kanit')}\n{b['dogrulama']}\nDeneme: {b.get('sinama', '')}" for i, b in enumerate(ger, 1)) or "Kanıtlanabilen hata bulmadım."
    if bozuk == len(parca): g = "Denetim yapılamadı: anahtar yok ya da servis yoğun."
    bitir(son, f"kod denetimi · {P['ad']}\n\n{g}\n\nOkunan parça {len(parca) - bozuk}/{len(parca)} · elenen iddia {len(el)} · tuzak hata yakalama {len(yak)}/{len(T)}")
def goz():
    R = []
    for f in sorted(glob.glob("denetim/kare/*.jpg")): R += [{"text": "KARE: " + os.path.basename(f)}, {"inlineData": {"mimeType": "image/jpeg", "data": base64.b64encode(open(f, "rb").read()).decode()}}]
    if DENE: print(len(R) // 2, "kare"); return
    m, y = gemini([{"text": GOZ}] + R)
    try: j = jsn(y)
    except Exception: j = None
    t = "Görüntü denetimi yapılamadı: anahtar yok ya da servis yoğun." if not j else j["genel"] + "\n\n" + "\n".join(f"{i}. **{x['kare']}** ({x['yer']}, önem {x['onem']}): {x['sorun']} → {x['oneri']}" for i, x in enumerate(j["maddeler"], 1))
    bitir({"tur": P["ad"], "kim": "goz", "model": m, "sonuc": j}, f"görüntü denetimi · {P['ad']}\n\n{t}")
def yorum(kim, govde):
    R = f"repos/{os.environ['REPO']}"; BAS = "Yalıkent denetim grubu"
    gh = lambda *a, veri=None: json.loads(subprocess.run(["gh", "api", *a], input=json.dumps(veri) if veri else None, text=True, check=True, capture_output=True).stdout)
    L = [x["number"] for x in gh(f"{R}/issues?state=open&per_page=100") if x["title"] == BAS]; no = L[0] if L else gh(f"{R}/issues", "--input", "-", veri={"title": BAS, "body": "Denetim raporları buraya düşer."})["number"]
    gh(f"{R}/issues/{no}/comments", "--input", "-", veri={"body": ("🟢 **Groq**" if kim == "groq" else "🔵 **Gemini**") + " · " + govde[:60000]})
def bitir(son, govde):
    json.dump(son, open(f"denetim_{son['kim']}.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1); print("SONUC", json.dumps(son, ensure_ascii=False)); yorum("groq" if son["kim"] == "groq" else "gemini", govde)
if __name__ == "__main__" and not DENE and not (GRQ if KIM == "groq" else GEM): sys.exit(f"{AD[KIM]} anahtarı bu depoda yok: Settings > Secrets > Actions")
if __name__ == "__main__": (goz if os.environ.get("IS") == "goz" else kod)()
