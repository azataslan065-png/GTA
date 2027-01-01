#!/bin/bash
# Oyuna girince ekran belleğini ölçer (telefonun kullandığı mobil çizimle). Sınır aşılırsa hata verir.
# 7. test APK'sı telefonda şehir kurulurken kapandı: 620 MB ekran belleği; sorunsuz çalışan 5. APK 430 MB idi.
# 01.01.2027: kapanmanın nedeni bellek değilmiş (ikiz düğümler); 13. APK ~480 MB ile telefonda sorunsuz, sınır 520.
SINIR="${SINIR:-520}"; G="${G:-/home/claude/godot/Godot_v4.8-stable_linux.x86_64}"
cd "$(dirname "$0")/../godot" && VK_ICD_FILENAMES=$(ls /opt/lavapipe/lvp_icd.json /usr/share/vulkan/icd.d/lvp_icd.json 2>/dev/null | head -1) timeout 300 xvfb-run -a -s "-screen 0 1280x720x24" "$G" --rendering-method mobile --resolution 1280x576 --audio-driver Dummy --fixed-fps 30 --path . -s res://sinama/bellek.gd > /tmp/bellek.txt 2>&1
S=$(grep BELLEK /tmp/bellek.txt | tail -1); echo "$S" | cut -c1-200; V=$(echo "$S" | grep -o 'video=[0-9]*' | cut -d= -f2)
[ -n "$V" ] && [ "$V" -le "$SINIR" ] && echo "BELLEK SONUÇ geçti ($V MB ≤ $SINIR MB)" || { echo "BELLEK SONUÇ KALDI (${V:-ölçülemedi} MB > $SINIR MB)"; exit 1; }
