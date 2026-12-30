cd /home/user/murim; python3 build.py && python3 geo.py && timeout 100 /home/user/luau/luau -O2 /tmp/g.lua > /tmp/g.txt 2>/tmp/ge; head -5 /tmp/ge; grep -c "^P " /tmp/g.txt
