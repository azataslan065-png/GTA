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
- [ ] 2b. Kurum yapıları/tabelalar (cami, benzinlik, liman, inşaat; yapi.js referans), trafik ışığı modeli, balkon, sokak eşyası, tepeler, plaj şemsiyesi
- [ ] 3b. Süs kuşlar (martı, kartal, karga, ördek, papağan), köpek
- [ ] 4b. Görevler, iç mekânlar, yağmur, ses, konuşma, kol ayarları
- [ ] 5b. Tekneler
- [ ] 6. Garaj, yakıt, envanter, model koyma
- [ ] 7b. Ayarların tamamı, Kaynaklar (CC BY adları: veri/kaynaklar.json), marka temizliği (otobüs, tanker, pompa, plaka)
- [ ] 8. Performans (kare başı ~4-6 M üçgen, 900-1500 çizim: telefona göre düşürülmeli), hareket bulanıklığı, uzman eleştirisi, ikinci tur
- [ ] 9. Android test uygulaması (derleme akışı, imza), ortak hesap/yönetici ayarı bağlantısı
## Şu an
2b ve 9'dan devam. Telefonda hiç denenmedi.
