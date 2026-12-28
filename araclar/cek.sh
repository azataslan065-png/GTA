#!/bin/bash
cd /home/claude/gta/godot; export VK_ICD_FILENAMES=$(ls /opt/lavapipe/lvp_icd.json /usr/share/vulkan/icd.d/lvp_icd.json 2>/dev/null | head -1)
timeout ${S:-560} xvfb-run -a -s "-screen 0 1280x720x24" /home/claude/godot/Godot_v4.8-stable_linux.x86_64 --resolution ${R:-960x540} --audio-driver Dummy ${RM:+--rendering-method $RM} --path . ${SN:-res://ana.tscn} -- "$1" > /tmp/g.txt 2>&1; grep "çizim" /tmp/g.txt; grep -A3 "ERROR" /tmp/g.txt | cut -c1-200 | sort | uniq -c | sort -rn | head -${L:-6}
