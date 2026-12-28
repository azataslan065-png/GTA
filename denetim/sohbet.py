"""Yalıkent Grubu sohbeti: denetim/sohbet.json içindeki konuşmaya Gemini ya da Groq kısa cevap yazar; cevap issue yorumu olarak düşer."""
import json, os, re, sys
sys.argv = sys.argv[:1]; sys.path.insert(0, "denetim"); import denet as d
S = json.load(open("denetim/sohbet.json", encoding="utf-8")); KIM = os.environ["KIM"]
if KIM not in S["kime"]: print("bana sorulmadı"); sys.exit()
isl = "\n".join(l[:400] for l in open("DEVAM.md", encoding="utf-8").read().split("\n") if l.startswith("- ["))
m = f"""Senin adın {d.AD[KIM]}. AZAT'ın "Yalıkent Grubu" sohbetindesin. Görevler: AZAT patron ve karar verici, Claude kodlar, sen ve {d.AD[d.DIGER]} denetçisiniz; Nöbetçi oyunu kendiliğinden oynatıp sınayan programdır.
Türkçe, samimi ve kısa yaz (en çok 90 kelime), biçimlendirme kullanma. Yalnız aşağıdaki bilgiye dayan; görmediğin ya da denemediğin şeyi olmuş gibi yazma. AZAT istemedikçe yeni özellik önerme. Claude'a katılmıyorsan açıkça söyle. Başkasının adına konuşma.

OYUN: {S['bilgi']}

İŞ LİSTESİ:
{isl[:5000]}

SOHBET:
{S['sohbet']}

{S['soru']}"""
for _ in range(2):
    mod, y = d.sor(m, KIM)
    if y: break
if y == "ANAHTAR": y = "Konuşamıyorum: bana verilen anahtar geçersiz. AZAT yeni bir Groq anahtarı eklerse hemen gelirim."
print("SOHBET", KIM, mod, y)
d.yorum(KIM, "sohbet\n\n" + (y or "Şu an cevap veremedim, servis yoğun ya da günlük ücretsiz hak doldu."))
