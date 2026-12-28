#!/bin/bash
# sınama geçmeden APK çıkmaz
cd /home/claude/gta/godot; G=/home/claude/godot/Godot_v4.8-stable_linux.x86_64
timeout 200 $G --headless --fixed-fps 60 --path . res://sinama/oyna.tscn > /tmp/s.txt 2>&1; grep "KALDI\|SONUÇ" /tmp/s.txt; grep -q " 0 kaldı" /tmp/s.txt && ! grep -q "SCRIPT ERROR" /tmp/s.txt || { grep -A3 "SCRIPT ERROR" /tmp/s.txt | head; echo "DERLENMEDİ"; exit 1; }
: "${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:?imza bilgileri ortamdan verilmeli, depoya yazilmaz}"
timeout 300 $G --headless --path . --export-release "Android Test" /home/claude/out/Yalikent-Godot-Test.apk > /tmp/ex.txt 2>&1; grep -i "error" /tmp/ex.txt | head -4; ls -la /home/claude/out/*.apk
