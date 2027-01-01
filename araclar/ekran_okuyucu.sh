#!/bin/bash
# Ekran okuyucu açıkken oyunu açar (telefondaki 6.–12. APK çökmesinin aynısı). Kullanım: bash araclar/ekran_okuyucu.sh "--accessibility always"   Gerekli: at-spi2-core gir1.2-atspi-2.0
cd /home/claude/gta/godot; export VK_ICD_FILENAMES=/yok; U=/root/.local/share/godot/app_userdata/YALIKENT; rm -f $U/tani.json $U/cizim.cfg
cat > /tmp/ic.sh <<'I'
mkdir -p /tmp/xr; export XDG_RUNTIME_DIR=/tmp/xr GTK_MODULES=
/usr/libexec/at-spi-bus-launcher --launch-immediately & sleep 2
for p in IsEnabled ScreenReaderEnabled; do gdbus call --session --dest org.a11y.Bus --object-path /org/a11y/bus --method org.freedesktop.DBus.Properties.Set org.a11y.Status $p "<true>"; done
# ekran okuyucu yerine geçen istemci: ağacı sürekli okur
python3 - <<'P' &
import gi,time
gi.require_version('Atspi','2.0')
from gi.repository import Atspi
Atspi.init()
L=Atspi.EventListener.new(lambda e,*a:None)
for x in ('object:children-changed','window:activate'): L.register(x)
def g(n,d=0):
    k=1
    try:
        for i in range(min(n.get_child_count(),400)):
            c=n.get_child_at_index(i)
            if c: k+=g(c,d+1)
    except Exception as e: pass
    return k
for t in range(60):
    try: print('OKUYUCU',g(Atspi.get_desktop(0)),flush=True)
    except Exception as e: print('OKUYUCU hata',e,flush=True)
    time.sleep(2)
P
/home/claude/godot/Godot_v4.8-stable_linux.x86_64 $1 --rendering-method gl_compatibility --resolution 640x288 --audio-driver Dummy --path . -- --cek-giris --temelsiz; echo "GODOT çıkış $?"; kill %1 %2 2>/dev/null
I
timeout 170 dbus-run-session -- xvfb-run -a -s "-screen 0 1280x720x24" bash /tmp/ic.sh "$1" > /tmp/er.txt 2>&1; grep -a "GODOT\|TreeUpdate\|panicked\|other_ae\|g[1-4] çizim" /tmp/er.txt | cut -c1-260 | sort | uniq -c | sort -rn | head; grep -a OKUYUCU /tmp/er.txt | sort | uniq -c | sort -rn | head -4; grep -o '"adim":"[^"]*"' $U/tani.json
