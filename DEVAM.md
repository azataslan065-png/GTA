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
- [ ] 3b. Süs kuşlar (martı, kartal, karga, ördek, papağan), köpek
- [ ] 4b. Görevler, iç mekânlar, yağmur, ses, konuşma, kol ayarları
- [ ] 5b. Tekneler
- [ ] 6. Garaj, yakıt, envanter, model koyma
- [ ] 7b. Ayarların tamamı, Kaynaklar (CC BY adları: veri/kaynaklar.json), marka temizliği (otobüs, tanker, pompa, plaka)
- [ ] 8. Performans (kare başı ~4-6 M üçgen, 900-1500 çizim: telefona göre düşürülmeli), hareket bulanıklığı, uzman eleştirisi, ikinci tur
- [ ] 9. Android test uygulaması (derleme akışı, imza), ortak hesap/yönetici ayarı bağlantısı
## Şu an
Test APK'sı 28.12 19:10 AZAT'a gönderildi (com.azat.yalikent.godot.test). Telefondan sonuç bekleniyor. Sıradaki: 4b görev/iç mekân, 5b tekne, 3b kuşlar, 6 garaj/yakıt.
