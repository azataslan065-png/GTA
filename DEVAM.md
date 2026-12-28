# Görev: Yalıkent büyük güncelleme (v1.0) — görünüm, yaşayan şehir, yeni oynanış, yeni arayüz
Repo: GTA  Dal: wip/buyuk-guncelleme  Başlangıç: 2026-12-28 17:00
Kural: yalnız TEST klasörüne çıkar; köke AZAT onayı olmadan dokunma.
## MOTOR KARARI (28.12.2026 17:23, AZAT): oyun GODOT ile yapılacak ("Godot 8" dedi; öyle sürüm yok, en yeni kararlı 4.8 kullanılıyor)
- Yeni oyun: `godot/` klasörü. Şehir planı `kaynak/src/harita.js` → `kaynak/src/aktar.js` → `godot/veri/sehir.json`.
- `kaynak/` + `test/varlik/` altındaki three.js taslağı REFERANS (gölgeleyici, yerleşim, modeller); yayına çıkmaz.
- Web v0.11 olduğu gibi kalır. Godot sürümü Android test uygulaması olarak çıkar.
- Uçanlar (AZAT 17:26-17:27): BİNİLEBİLİR: ciftkanat, pervaneli, yolcuucagi, roketucak, helikopter, uzaygemisi, uzayavcisi. Ejderha YOK; arı, kelebek, anka, oyuncak uçak, uydu YOK.
- Süs kuşlar: martı, kartal (beyazkartal, ucankartal), karga, ördek, papağan.
- Kare çekimi: xvfb + lavapipe, `ana.gd` içindeki `_cek`.
## Adımlar (Godot)
- [x] 1. Yol, ada, cephe, çatı, gök, ışık (kaba)
- [x] 2a. Ağaç, palmiye, deniz, kumsal, direk
- [x] 3a. Sivil araçlar, hazır araçlar, insanlar
- [x] 4a. Yürüme, sürüş, trafik (ışığa uyar), polis kovalaması, basit kayıt
- [x] 5a. 7 binilebilir uçan araç; motosikletler
- [x] 7a. Ana menü, HUD, sağ üst harita (dokununca büyür, hedef konur), kapak
- [x] Sınama: `godot --headless --fixed-fps 60 --path godot res://sinama/oyna.tscn` → 31/31
- [x] 2b. Kurum yapıları, tabela, balkon, sokak eşyası, tepeler, plaj, liman, havaalanı, trafik ışığı, gece ışıkları
- [x] Açılış: video (giris/acilis.ogv) → kapak (giris/kapak.webp) → oyun. Godot açılış ekranı kapalı.
- [x] Şehir hazır sahne: değişince `godot --headless --path godot res://sinama/pisir.tscn` yeniden pişir. Ayrıntılar: kaynak/src/ayrinti_aktar.js + araclar/ayrinti_yaz.py
- [x] APK burada derleniyor (gradle gerekmez): sınama geçmeden derleme yok. Test imzası geçici (depoda YOK); kalıcı imza için YALIKENT_IMZA ile GitHub akışı yazılacak.
- [x] 4c. (AZAT 28.12 19:22) takılan düğme düzeltildi (kod/dugme.gd: değerler parmaklardan hesaplanır), direksiyon/gaz/fren/ileri-geri, iskeletli insan + 50 hareket (kaynak/araclar/insan_aktar.mjs → sinama/insan_pisir.gd → godot/insan), yüzme, karşılıklı tepki (kod/tepki.gd), video her açılışta ve dokununca GEÇİLMEZ
- [x] 4b-1. İşler: taksi, ambulans, otobüs, tanker, kurye, deniz devriyesi, para çantası (kod/gorev.gd)
- [x] 5b. 5 binilebilir tekne (kod/tekne.gd), iskelelerde yürüme
- [ ] 3b. Süs kuşlar (martı, kartal, karga, ördek, papağan), köpek
- [ ] 4b-2. İç mekânlar, yağmur, seslendirme, kol ayarları
- [ ] 6. Garaj, yakıt, tamirci, envanter/market, model koyma
- [ ] AZAT'ın üreteceği modeller/hareketler (liste sohbette 28.12 19:37): polis_erkek, itfaiye, arabaya_bin ... gelince ekle; lisansı/planı sor
- [ ] 7b. Ayarların tamamı, marka temizliği (otobüs, tanker, pompa, plaka)
- [ ] 8. Performans (telefon FPS'i), hareket bulanıklığı, uzman eleştirisi (alt ajan), ikinci tur
- [ ] 9. Kalıcı imza (YALIKENT_IMZA, GitHub akışı), ortak hesap/yönetici, Uygulama Merkezi
- [x] N. Nöbetçi (AZAT 29.12 00:33): `.github/workflows/nobetci.yml` + `godot/sinama/nobetci.sh` (oyna.tscn + 3 tohumla `nobet.tscn` rastgele oyun). godot/** her push'ta çalışır, raporu "Yalıkent denetim grubu"na 🛡️ **Nöbetçi** olarak yazar (grup sayfası bu işareti de tanımalı). AZAT'ın bulduğu her hata için önce buraya onu yakalayan sınama eklenir.
- [ ] D. Denetim (AZAT 29.12 00:20): Gemini+Groq kör kod denetimi, kare denetimi, tuzak hata. Kuruldu (denetim/, .github/workflows/denetim.yml); rapor "Yalıkent denetim grubu" issue'suna düşer. Anahtarlar eklendi (29.12 00:37). Tur 1 çalışması: Actions run 52390857702. Görüntü raporu geldi, 12 madde. Grup sayfası: https://claude.ai/artifact/B5dNGitPZFHGhqjBKMppig (db: mesaj, is, kare, bilgi/oyun); HER yanıtın sonuna bu bağlantı konur. Yaya yoluna 0,8 m'den yakın 2 ağaç: (686.8,394.1) ve (297.9,458.8), kaydırılacak. "gruba bak" denince mesaj koleksiyonundaki AZAT mesajlarını oku, okundu:true yap, cevapla
- [x] D1. Denetim tur 1 (29.12): Gemini 11 kod maddesinden 4'ü gerçek, düzeltildi ve sınaması eklendi; görüntü: köpük, gece ışığı, düğme düzeni, havaalanı çimi+çiti yapıldı. KALAN: vitrin/pencere içi, apron eşyaları, konuşurken kol duruşu. Rapor konusu artık issue #2 (AZAT hesabıyla açıldı; e-postası gruba düşer). Tur 2 başlatıldı 29.12 01:20
## Şu an
2. test APK'sı gönderildi (28.12 21:00). Sınama 120/120. AZAT'tan FPS sayısı bekleniyor. Sıradaki: 6 (garaj, yakıt), 3b (kuşlar), 4b-2 (iç mekân).
Uyarı: GDScript'te tek satırda `if a: b; if c: d` + `else` yanlış bağlanır; hep alt satıra aç.
