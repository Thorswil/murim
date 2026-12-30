# STATUS_CLAUDE.md — jeu murim (v33, 2026-12-30)
Dépôt : Thorswil/murim (main). Rien n'a encore été joué dans Studio depuis la v17.

## Implémenté
- v19 : carte 8 domaines, sons, carte du monde (M), téléport (K)
- v20 : 23 domaines avec vrai relief, Culte caché au sud, 1 576 PNJ occupés, objets de chefs, système « recherché » par secte
- v21 : cultivation (7 royaumes x 3 stades, percée, déviation de Qi, toxicité des pilules, épiphanie, jaugeage V, neigong, talent x1 à x1,5) ; factions jusqu'à chef ; 5 villages (protection, tribut, raids)
- v21b : arrivée Porte corrigée (7 studs sous la route), filet sous la carte, terrain baissé de 2 studs
- v22 : herbe retirée sous le bâti, vrais étages et dortoirs, chefs en haut, plaques, laissez-passer, gardes
- v23 : Respiration de la Tortue (X), déguisement et fausse plaque (Secte Hao), jauge de soupçon, missions d'espionnage, agents doubles
- v24 : Mont Hua pilote en 8 niveaux (3 973 pièces), IA de combat PNJ par rang (Qi + recharges), Qi visuel par faction (23)
- c9fbb3f : résistances (`brain.getResist`, `brain.dot`), pilule de purge, dégâts d'aura et d'épée de Qi, serveur du masque d'aura et de l'intention meurtrière
- v25 : 11 constitutions spéciales (`Corps.lua`, `Config.Constitutions`, `Config.BodyFx`, sauvées dans `town.Constitution`) : mythiques 2 %, légendaires 6 %, épiques 15 % par palier ; touches J (masque d'aura) et I (intention) ; l'attribut public `Vitesse` n'existe plus (`state.Speed`, privé)
- v26 : le Qi et son maximum partent en privé (`town.qi`, événement `qi`) ; sous un masque, la vie publique prend l'échelle du royaume montré (`e.veil`, `C.HpShown`). Tout nouveau soin ou dégât en points sur un joueur doit être multiplié par `e.veil or 1`
- v27 : Shaolin (3 933 pièces) et Wudang (3 639) refaits sur le modèle du Mont Hua, chacun avec bibliothèque, alchimie, forge, grotte et 3 manuels ; éléments communs dans `Ailes.lua`, emplacements dans `Config.Quarters` ; escaliers intérieurs de 6 studs dans les grandes salles. `CASE=1 python3 lieux.py <Id>` contrôle finement les trajets à pied (couloir de 4 studs) sans rien écrire
- v28 : clan Tang (`Tang.lua`, 3 952 pièces) et famille Namgung (`Namgung.lua`, 3 998) refaits sur le même modèle, chacun avec bibliothèque, alchimie, forge, grotte et 3 manuels ; rayon des deux domaines porté à 310
- v29 : Culte refait (`Culte.lua`, 3 781 pièces : forteresse de la Flamme Sacrée, autel vénéré, glyphe 火) ; Secte Hao = 24e domaine (`Hao.lua`, 3 318 pièces, caché, Vallon des Lanternes), rejoignable, avec chef, arts, manuels, quartiers et second point d'écoute. Rien au bord de la route à moins de 130 studs des grandes portes (`gateNear` dans `Wilds.lua`), sabres des Peng écartés de la porte. Un nouveau domaine se met toujours en dernier dans `Config.Domains` (relais sauvés par numéro)
- v30 : un PNJ frappé garde son corps (`People.Wear` coud le corps de l'habitant sur le R15, `town.skin` côté serveur, `Folk.Master`), emblème de maison dans le dos ; né dans une famille = tenue, emblème et Qi de la maison (`Config.BirthHouse`) ; gestes par arme (`Style.Stances/Guards/Swing`, attribut `Geste`, événement `swing`) ; module écran `Duel.lua` (attitudes, ralenti, posture, verrouillage touche Cible) ; posture et défenses parfaites (`town.strain`, `town.perfect`, `Config.Posture`) ; allure x0,55 en frappant ; `C.Pace` (marche, pas léger, saut par royaume, envoyés en privé) ; `Config.WallLeap`. Server.lua assemblé : 195,6 ko sur 200, tout nouveau code serveur va dans un module
- v31 : `Emblemes.lua` (table `Config.Emblems` : `EmblemId` par secte, vide = signe peint ; `Config.EmblemImage(id)` ; bannières, portes, stèle du défi, dos des membres, plaque, carte) ; Culte (3 986 pièces) : logo de la Flamme en gouttes nettes (`k.drop`), feux vivants (`k.fire` : flammes, braises, lumière marquée `Braise` animée par `QiEcran`), huit vrais fidèles à genoux (`Folk.lua`), Salle des lames remplie
- v31b : les 24 `EmblemId` sont remplis (médaillons `emblemes/<Cle>.png`, envoyés sur le compte Roblox de Lionel le 2026-12-30). Studio n'accepte pas les adresses GitHub pour l'envoi.
- v32 (Lot C) : saut mural direct (`Client.lua`, `Config.Leaps` : 3 au départ ; le serveur vérifie le mur avec `town.walled`) ; Espace gardé = grimper. `Lignee.lua` (serveur) et `LigneeEcran.lua` : `p.line` (maître, disciples directs, affiliation, prime de joueur), `line.reborn` à la renaissance, `F.Secret` / `F.Demonic` dans `Factions.lua`. `Folk.Voice` : la voix des 24 maisons. Une prime de joueur (`p.line.Prize`) est séparée de celle de la garde (`p.wanted`). Tests : `test_lignee.py`.
- v33b : journal « [Murim] » dans la Sortie (Studio seulement) pour L et P, refus toujours dits, menu ouvert fermé au lieu d'avaler la touche.
- v33 (Lot D) : dernière position sauvée (`At`, relue par `Eveil.back`, qui cherche une place libre et le sol du jour). `Arcanes.lua` (données) : 6 lieux spirituels avec pôle Yin/Yang (`Config.Havens`), Cour du Corps de Fer (haltères, mannequins), bains, `Config.Air`, 6 techniques secrètes à 3 paliers. `Eveil.lua` (serveur) et `EveilEcran.lua` (écran) : Pas du vide [L] dès le royaume 6, vol sur l'épée [P] dès la maîtrise 4, technique secrète [8], choix [9], emblèmes (jamais sous le masque), gestes d'entraînement. `C.Tide` et `C.Stealth(c, nuit)`. Coup sur un méditant ×1,8. Un nouveau lieu de `Config.Spots` doit rester à plus de 100 studs d'un chemin ou d'un fleuve, sinon le relief déborde (vérifier l'écart de hauteur sur 60 studs). `Server.lua` assemblé : 198 ko sur 200, sortir du code avant d'y ajouter quoi que ce soit. test_eveil.py.

## Règle d'architecture (Lionel, 2026-12-30)
- L'infrastructure d'une secte refaite est proportionnelle à sa renommée et à sa puissance : une petite secte a moins de bâtiments, moins hauts et moins riches qu'une grande. 4 000 pièces est un plafond réservé aux plus grandes, pas un but.

## Restant / bugs connus
- Non testé dans Studio : v18 à v33 (sauf ce que Lionel a validé en jeu) (surtout fluidité, StreamingEnabled à cocher à la main)
- Contrôle d'épée des chefs absent
- Pas codés : Respiration/capacités avancées (marche sur l'eau, lame de Qi joueur, Sens du Qi, Cloche d'Or, Pas Fantôme, gain hors ligne)
- Absents : Palais Impérial, tombeaux, élixirs de saut de niveau, maîtres errants, bas-fonds, karma
- Invitations dans la secte : pas faites
- Autres sectes à refaire comme le Mont Hua (étape 2, reste : Zhuge, Murong, Peng, Kunlun, Emei et les autres)
- Zhuge : un escalier intérieur passe à 3 studs de large mais pas à 4 (à reprendre avec sa refonte)
