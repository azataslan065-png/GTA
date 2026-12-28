#!/bin/bash
# derle + çek
cd /home/claude/gta/kaynak; node derle.mjs gor 2>&1 | grep -A6 -m3 "ERROR\|KB" | head -20; timeout 560 node araclar/gor.mjs "$1"
