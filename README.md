# murim
roblox game murim

## Structure du code

Le jeu tient dans `src/`. `build.py` part de `src/Installer.lua` et remplace chaque repère `@@NOM@@` par le module correspondant, pour produire un seul fichier à coller dans Roblox Studio.

| Partie | Modules de `src/` |
| --- | --- |
| Assemblage | `Installer` |
| Règles et données communes | `Config`, `Terre` (carte), `Carte` (brouillard, maux, escouade), `Relief`, `Sectes`, `Lieux` (calculé par `lieux.py`) |
| Serveur | `Server` (cœur), `Tenue` (habits), `Chantiers`, `Services`, `Essais` (admin), `Adversaires`, `Trades` (métiers), `Sects` (défis), `Law` (loi et gardes), `Escouade`, `Confort` (zones parcourues, discrétion), `Formations`, `Maitres` (maîtres cachés), `Meridiens`, `Journal`, `Manuscrits`, `Voie` (cultivation), `Fiefs` (factions et villages), `Portes` (laissez-passer), `Ombres` (espionnage), `Combat` (techniques des PNJ), `Quartiers` (manuels, alchimie, forge de secte) |
| Écran du joueur | `Client` (départ), `JournalEcran`, `Qualite`, `Ecran*` (17 modules : outils, affichage, commandes, menus, atelier, secte, ville, panneaux, tableau, corps, effets, réseau, voyage, escalade, placement, bulles), `SecretsEcran` (brume, cercle, foudre, manuscrits), `World` (carte et sons), `Town`, `Sheet` (personnage), `Smithy` (forge), `VoieEcran`, `ConfortEcran` (mini-carte, escouade), `Birth` (naissance) |
| Partagé serveur et écran | `Cultivation`, `Factions`, `Style` (animations), `People`, `Folk` (habitants) |
| Décor | `Build`, `Kit`, `City`, `Shops`, `Domains`, `Domaines2`, `Ailes` (éléments communs des grandes sectes), `Hua`, `Shaolin`, `Wudang`, `Tang`, `Namgung`, `Culte`, `Hao`, `Siege`, `Wilds`, `Terrain` |

À la racine :

- `build.py` assemble le jeu et `comp.py` vérifie que tout compile.
- `t.sh` lance `test.py`, `test_rancune.py`, `test_v21.py`, `test_ecran.py`, `test_portes.py`, `test_ombres.py`, `test_combat.py`, `test_qi.py`, `test_corps.py` `test_duel.py`, `test_quetes.py`, `test_lignee.py`, `test_eveil.py` (position, vol, techniques secrètes, exercices du corps) , `test_client.py` (tout l'écran assemblé, plus `test_client_plus.lua`), `test_secrets.py` (formations, maîtres, méridiens, foudre, manuscrits) et `test_confort.py` (brouillard, maux privés, escouade, discrétion, mini-carte). Le Qi des maisons est dans `QiAttr.lua`, ses effets dans `QiEcran.lua`, les constitutions spéciales dans `Corps.lua`. `terr_test.py`, `folk.py` et `inwall.py` vérifient le terrain et les habitants.
- `cycle.sh` et `geo.py` recalculent la géométrie, puis `lieux.py` replace les habitants.
- Les autres scripts Python dessinent des aperçus.

Les scripts attendent le dépôt dans `/home/user/murim` et Luau dans `/home/user/luau`.
- `poses.py tenues|gardes|poses` dessine les combattants (même corps que l'habitant) et les poses par arme.
- Emblèmes des sectes : remplir `EmblemId` dans `src/Emblemes.lua`, puis `python3 build.py`.
- `scene_culte.py` dessine la porte, le brasier et la Salle des lames du Culte (après `cycle.sh`).
- `decoupe.py planche.jpg sortie/` découpe la planche des emblèmes ; `emblemes/<Cle>.png` : les 24 images à envoyer sur Roblox.
