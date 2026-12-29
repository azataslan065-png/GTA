# Model dokularındaki marka ve yabancı yazıları siler, Türkçe yazı koyar. Kullanım: python3 -I araclar/marka_temizle.py godot/model  (yalnız özgün dokulara bir kez uygulanır)
import sys, statistics
from PIL import Image, ImageDraw, ImageFont
D = sys.argv[1]; FB = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
def zemin(im, r):
    # yazının altındaki zemin: kutunun içinden, en koyu ve en açık uçlar atılarak orta parlaklıktaki piksellerin ortancası
    x0, y0, x1, y1 = r; px = sorted((im.getpixel((x, y)) for x in range(x0, x1) for y in range(y0, y1)), key=sum)
    n = len(px); px = px[n // 5: n * 3 // 5] or px
    return tuple(int(statistics.median(c[i] for c in px)) for i in range(3))
def yaz(im, r, metin, renk, cevir="dikey", bg=None):
    x0, y0, x1, y1 = r; w, h = x1 - x0, y1 - y0; b = bg or zemin(im, r)
    k = Image.new("RGB", (w, h), b)
    if metin:
        d = ImageDraw.Draw(k); s = h
        while s > 4:
            f = ImageFont.truetype(FB, s); bb = d.textbbox((0, 0), metin, font=f)
            if bb[2] - bb[0] <= w * .94 and bb[3] - bb[1] <= h * .8: break
            s -= 1
        d.text(((w - (bb[2] - bb[0])) / 2 - bb[0], (h - (bb[3] - bb[1])) / 2 - bb[1]), metin, font=f, fill=renk)
    if cevir == "dikey": k = k.transpose(Image.FLIP_TOP_BOTTOM)
    elif cevir == "yatay": k = k.transpose(Image.FLIP_LEFT_RIGHT)
    im.paste(k, (x0, y0))
def is_(ad, isler):
    p = f"{D}/{ad}.webp"; im = Image.open(p).convert("RGB")
    for i in isler: yaz(im, *i)
    im.save(p, quality=92)
BEYAZ = (245, 245, 240)
is_("otobus_0", [
    ((880, 6, 1020, 25), "", BEYAZ, "dikey", (255, 255, 255)),                       # satıcı filigranı
    ((524, 190, 746, 207), "YALIKENT BELEDİYESİ", BEYAZ),  # yan yazı
    ((500, 470, 724, 487), "YALIKENT BELEDİYESİ", BEYAZ),
    ((52, 118, 132, 138), "Yalıkent", (40, 90, 150)),       # ön/arka yazı
    ((56, 330, 136, 350), "Yalıkent", (40, 90, 150)),
    ((74, 46, 114, 66), "35 YK 300", (20, 20, 20), "dikey", (236, 236, 230)),  # plaka
    ((78, 306, 118, 326), "35 YK 300", (20, 20, 20), "dikey", (236, 236, 230)),
    ((46, 178, 142, 200), "YALIKENT", (255, 150, 40), "dikey", (30, 22, 18)),   # tabela
    ((44, 462, 150, 486), "HAT 3", (255, 150, 40), "dikey", (30, 22, 18)),
])
is_("pompa_0", [
    ((10, 20, 125, 58), "AKARYAKIT", BEYAZ, "dikey"),
    ((10, 400, 125, 440), "AKARYAKIT", BEYAZ, "yatay"),
    ((14, 153, 46, 165), "DİZEL", BEYAZ, "dikey"), ((51, 153, 84, 165), "SÜPER", BEYAZ, "dikey"), ((89, 153, 121, 165), "BENZİN", BEYAZ, "dikey"),
    ((14, 297, 46, 309), "DİZEL", BEYAZ, "yatay"), ((51, 297, 84, 309), "SÜPER", BEYAZ, "yatay"), ((89, 297, 121, 309), "BENZİN", BEYAZ, "yatay"),
])
is_("tanker_0", [
    ((30, 118, 292, 154), "YANICI MADDE", (235, 225, 205)),
    ((70, 348, 266, 382), "AKARYAKIT", (235, 225, 205)),
])
print("tamam")
