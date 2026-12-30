cd /home/user/murim; for f in test test_rancune test_v21 test_ecran test_portes test_ombres test_combat test_qi test_corps test_duel test_lignee test_eveil test_confort; do python3 $f.py & done; wait
for p in t:to tr:tr tv:tv te:te tp:tp tq:tq tc:tc tk:tk tk2:tk2 tb:tb td:td td2:td2 tl:tl tj:tj tw:tw tw2:tw2 tw3:tw3 tz:tz tz2:tz2; do timeout 100 /home/user/luau/luau -O2 /tmp/${p%%:*}.lua > /tmp/${p##*:}.txt 2>&1 & done; wait
for f in to tr tv te tp tq tc tk tk2 tb td td2 tl tj tw tw2 tw3 tz tz2; do grep -v "^ok" /tmp/$f.txt | cut -c1-600; grep -c "^ok" /tmp/$f.txt; done
