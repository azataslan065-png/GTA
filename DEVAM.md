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
- [ ] 1. Yol, ada, cephe, çatı, gök, ışık
- [ ] 2. Ağaç, deniz, kumsal, kurumlar, sokak eşyası
- [ ] 3. Araç, insan, kuş modelleri
- [ ] 4. Oynanış: yürüme, sürüş, trafik, polis, görev, iç mekân, kayıt
- [ ] 5. Binilebilir uçanlar, tekneler, motosikletler
- [ ] 6. Garaj, yakıt, envanter, model koyma
- [ ] 7. Arayüz, menü, ayarlar, kaynaklar ekranı
- [ ] 8. İyileştirme turu, uzman eleştirisi, ikinci tur
- [ ] 9. Android test uygulaması
