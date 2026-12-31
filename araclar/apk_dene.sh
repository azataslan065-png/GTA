#!/bin/bash
# APK'nın içinden çıkan dosyalarla oyunu açar: şehir, ana sahne ve giriş yükleniyor mu, eksik dosya var mı?
# Kullanım: bash araclar/apk_dene.sh <apk>   (6. APK'da dunya.scn, APK dışında kalan bir modele bağlı olduğu için yüklenemedi)
APK="${1:?apk yolu}"; G="${G:-/home/claude/godot/Godot_v4.8-stable_linux.x86_64}"; D=$(mktemp -d)
unzip -q "$APK" 'assets/*' -d "$D" || exit 2
cat > "$D/assets/zz_dene.gd" <<'GD'
extends SceneTree
var n := 0; var ana
func _init():
	print("DENE dunya ", ResourceLoader.load("res://veri/dunya.scn") != null)
	print("DENE giris ", ResourceLoader.load("res://giris.tscn") != null)
	var p: PackedScene = ResourceLoader.load("res://ana.tscn"); print("DENE ana ", p != null)
	if p: ana = p.instantiate(); root.add_child(ana)
func _process(_d):
	n += 1
	if n == 30 and ana and ana.has_node("."): ana.basla = true
	if n > 240: quit()
	return false
GD
cd "$D/assets" && timeout 300 "$G" --headless --path . -s res://zz_dene.gd > "$D/log.txt" 2>&1
grep "^DENE" "$D/log.txt"; E=$(grep -cE "Resource file not found|Failed loading resource|Can't load dependency|SCRIPT ERROR" "$D/log.txt")
grep -E "Resource file not found|Failed loading resource|SCRIPT ERROR" "$D/log.txt" | sort | uniq -c | head -10
echo "DENE SONUÇ eksik_veya_hata=$E"; rm -rf "$D"; [ "$E" = 0 ]
