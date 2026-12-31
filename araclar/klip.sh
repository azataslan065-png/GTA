cd /home/claude/gta/godot; export VK_ICD_FILENAMES=$(ls /opt/lavapipe/lvp_icd.json /usr/share/vulkan/icd.d/lvp_icd.json 2>/dev/null | head -1)
timeout 170 xvfb-run -a -s "-screen 0 1400x1500x24" /home/claude/godot/Godot_v4.8-stable_linux.x86_64 --resolution ${R:-1200x1000} --audio-driver Dummy --path . res://sinama/klip.tscn -- "$1" $2 $3 2>&1 | grep -A3 "çizim\|ERROR" | head -12
