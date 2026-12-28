cd /home/claude/gta/godot; G=/home/claude/godot/Godot_v4.8-stable_linux.x86_64
timeout 60 $G --headless --path . --import 2>&1 | grep -A2 "SCRIPT ERROR" | head -12 > /tmp/pe.txt; if [ -s /tmp/pe.txt ]; then cat /tmp/pe.txt; exit; fi
timeout ${S:-400} $G --headless --fixed-fps 60 --resolution 1600x900 --path . res://sinama/${1:-oyna}.tscn 2>&1 | head -c 3000000 > /tmp/s.txt; grep -A2 "SCRIPT ERROR\|Parse" /tmp/s.txt | sort | uniq -c | sort -rn | head -12; grep "KALDI\|SONUÇ\|${2:-xxx}" /tmp/s.txt
