# murim
roblox game murim

## Structure du code

Le jeu tient dans `src/`. `build.py` part de `src/Installer.lua` et remplace chaque repère `@@NOM@@` par le module correspondant, pour produire un seul fichier à coller dans Roblox Studio.

| Partie | Modules de `src/` |
| --- | --- |
| Assemblage | `Installer` |
| Règles et données communes | `Config`, `Terre` (carte), `Relief`, `Sectes`, `Lieux` (calculé par `lieux.py`) |
| Serveur | `Server`, `Trades` (métiers), `Sects` (défis), `Law` (loi et gardes), `Voie` (cultivation), `Fiefs` (factions et villages), `Portes` (laissez-passer) |
| Écran du joueur | `Client`, `World` (carte et sons), `Town`, `Sheet` (personnage), `Smithy` (forge), `VoieEcran`, `Birth` (naissance) |
| Partagé serveur et écran | `Cultivation`, `Factions`, `Style` (animations), `People`, `Folk` (habitants) |
| Décor | `Build`, `Kit`, `City`, `Shops`, `Domains`, `Domaines2`, `Siege`, `Wilds`, `Terrain` |

À la racine :

- `build.py` assemble le jeu et `comp.py` vérifie que tout compile.
- `t.sh` lance `test.py`, `test_rancune.py`, `test_v21.py`, `test_ecran.py` et `test_portes.py`. `terr_test.py`, `folk.py` et `inwall.py` vérifient le terrain et les habitants.
- `cycle.sh` et `geo.py` recalculent la géométrie, puis `lieux.py` replace les habitants.
- Les autres scripts Python dessinent des aperçus.

Les scripts attendent le dépôt dans `/home/user/murim` et Luau dans `/home/user/luau`.
