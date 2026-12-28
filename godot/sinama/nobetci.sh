#!/bin/bash
# NÖBETÇİ: oyunu gerçekten oynatıp sınar; biri geçmezse çıkış 1. Yerelde: GODOT=/yol/godot bash godot/sinama/nobetci.sh   Rapor: $RAPOR
cd "$(dirname "$0")/.."; G=${GODOT:-godot}; R=${RAPOR:-/tmp/nobetci.txt}; : > "$R"
dene(){ # ad, ne yaptı, beklenen, süre, ortam, sahne
	local b=$SECONDS; timeout $4 env $5 "$G" --headless --fixed-fps 60 --path . res://sinama/$6.tscn > /tmp/nb.txt 2>&1
	if grep -qE "$3" /tmp/nb.txt && ! grep -qE "SCRIPT ERROR|Parse Error" /tmp/nb.txt; then printf '✅ %s\n%s %s Süre %s sn.\n\n' "$1" "$2" "$(grep -oE 'yol=[0-9]+ m|[0-9]+ geçti' /tmp/nb.txt | tail -1)" $((SECONDS-b))
	else printf '❌ %s\n%s Süre %s sn. Bulduğum:\n%s\n\n' "$1" "$2" $((SECONDS-b)) "$( (grep -E "SCRIPT ERROR|Parse Error|at: .*\.gd|^NOBET|^KALDI" /tmp/nb.txt || echo "Test sonuna gelemedi (oyun dondu ya da kapandı).") | awk '!g[$0]++' | cut -c1-260 | head -12)"; fi | tee -a "$R"; }
dene "Beklenen işler" "Yürüme, araçlar, uçaklar, tekneler, işler, tepkiler, dokunuşlar ve trafik sınamalarını çalıştırdım." "SONUÇ [0-9]+ geçti, 0 kaldı" 900 X=1 oyna
for t in 7 21 99; do dene "Rastgele oyun $t" "5 dakika rastgele tuşlara bastım: yürüdüm, araca, uçağa ve tekneye bindim. Yerin altına düşme, bina içinde kalma, kamera, can, para ve hız kurallarını her karede denedim." "NOBET SONUÇ .* hata=0 " 900 "TOHUM=$t NS=300" nobet; done
if grep -q "^❌" "$R"; then echo "SONUÇ: HATA VAR." | tee -a "$R"; exit 1; else echo "SONUÇ: TEMİZ." | tee -a "$R"; fi
