------------------------------------------------------------------
-- Le Qi de chaque maison : une seule table pour les couleurs, les effets et le pouvoir. Changer une ligne ici change tout.
-- Main, Second : couleurs ; Kind : matière du Qi (voir QiEcran) ; Air : ce qui tombe du ciel dans le domaine ; Shape : forme des techniques (1 à 8) ;
-- Element : voir QiElements ; Wide : lames plus larges ; Moves : coup rapide, art de la maison, technique de zone, lame de Qi. L'ultime est Config.Arts[id].Tech.
------------------------------------------------------------------
do
	local c = Color3.fromRGB
	local function qi(main, second, kind, shape, element, air, moves, wide)
		return { Main = main, Second = second, Kind = kind, Shape = shape, Element = element, Air = air, Moves = moves, Wide = wide }
	end
	Config.QiAttr = {
		MontHua = qi(c(255, 170, 200), c(255, 245, 248), "Petale", 2, nil, "Petales", { "Premier bourgeon", "Branche fleurie sous le givre", "Mille pruniers en fleur", "Pétale tranchant" }),
		Shaolin = qi(c(255, 190, 60), c(255, 236, 170), "Lumiere", 8, "Garde", nil, { "Poing droit de l'arhat", "Sceau du bronze", "La cloche résonne", "Paume à distance" }),
		Wudang = qi(c(150, 210, 255), c(255, 255, 255), "Ruban", 4, "Garde", nil, { "Fil de soie", "Le doux vainc le dur", "Grand cercle du yin et du yang", "Ruban du ciel clair" }),
		Tang = qi(c(40, 190, 110), c(140, 70, 190), "Vapeur", 3, "Poison", nil, { "Aiguille d'ombre", "Éventail de venin", "Brume aux cent poisons", "Vol d'aiguilles vertes" }),
		Culte = qi(c(190, 20, 35), c(25, 12, 18), "Flamme", 7, "Brulure", "Cendres", { "Griffe du disciple noir", "Sang qui bout", "Cent mille âmes en colère", "Croissant du démon" }),
		Namgung = qi(c(50, 95, 230), c(215, 225, 240), "Eclair", 1, "Onde", nil, { "Trait d'azur", "L'épée du souverain", "Le ciel s'effondre", "Croissant impérial" }, 1.35),
		Peng = qi(c(225, 120, 45), c(150, 95, 50), "Roche", 6, "Poids", nil, { "Coup d'épaule du tigre", "Sabre qui fend la porte", "La montagne tombe", "Crevasse" }),
		Mendiants = qi(c(200, 160, 75), c(240, 220, 160), "Vent", 4, "Onde", nil, { "Bâton du chien errant", "Le dragon lève la tête", "Ronde des cent bols", "Souffle du dragon" }),
		Glace = qi(c(110, 225, 255), c(245, 252, 255), "Givre", 3, "Gel", "Neige", { "Éclat de givre", "Paume de l'hiver", "Lac gelé", "Croissant de glace" }),
		Murong = qi(c(70, 190, 200), c(225, 245, 245), "Ruban", 8, "Garde", nil, { "Reflet furtif", "Étoiles déplacées", "Le lac se retourne", "Onde du miroir" }),
		Zhuge = qi(c(150, 100, 215), c(235, 220, 255), "Lumiere", 8, "Onde", nil, { "Pion avancé", "Porte de l'effroi", "Formation des huit portes", "Trait du stratège" }),
		Kunlun = qi(c(170, 205, 240), c(250, 252, 255), "Vent", 4, "Gel", "Neige", { "Pas du nuage", "Dragon des neiges", "Tempête des hauts sommets", "Vent coupant" }),
		Emei = qi(c(245, 180, 205), c(255, 220, 130), "Petale", 5, "Garde", "Petales", { "Aiguille de lotus", "Lotus qui s'ouvre", "Neuf lotus sur l'eau", "Pétale d'or" }),
		Kongtong = qi(c(190, 95, 55), c(235, 200, 140), "Roche", 6, "Poids", nil, { "Première blessure", "Quatrième blessure", "Les os du monde", "Poing qui traverse" }),
		Qingcheng = qi(c(95, 175, 120), c(220, 240, 215), "Vent", 3, "Onde", "Feuilles", { "Aiguille de pin", "Vent dans les branches", "La forêt s'éveille", "Lame de sève" }),
		Zhongnan = qi(c(100, 125, 185), c(230, 235, 245), "Eclair", 1, "Onde", nil, { "Coup mille fois répété", "Épée du devoir", "Trois mille coups", "Trait de fer" }),
		ForetVerte = qi(c(105, 140, 65), c(150, 105, 65), "Roche", 6, "Poids", "Feuilles", { "Coup bas", "Fendeur de troncs", "Loi de la forêt", "Hache de vent" }),
		CoursDeau = qi(c(45, 120, 190), c(190, 230, 245), "Ruban", 4, "Onde", nil, { "Harpon", "Courant de fond", "Marée haute", "Lame d'écume" }),
		HallMort = qi(c(120, 125, 150), c(20, 20, 28), "Fumee", 1, "Poison", nil, { "Entre deux côtes", "Trois ombres", "La lampe s'éteint", "Fil invisible" }),
		Sang = qi(c(200, 20, 40), c(90, 5, 20), "Vapeur", 6, "Drain", "Cendres", { "Ongle rouge", "Coupe renversée", "Pluie écarlate", "Faux de sang" }),
		Bete = qi(c(225, 140, 50), c(90, 60, 35), "Vent", 6, "Onde", "Feuilles", { "Coup de patte", "Bond du tigre", "Rugissement", "Griffe de vent" }),
		Soleil = qi(c(255, 170, 40), c(255, 80, 30), "Flamme", 5, "Brulure", nil, { "Étincelle", "Paume de midi", "Couronne solaire", "Croissant de braise" }),
		Potala = qi(c(185, 45, 50), c(240, 185, 70), "Lumiere", 8, "Garde", "Neige", { "Coup du vajra", "Grande main", "Roue des mantras", "Sceau volant" }),
		Hao = qi(c(200, 70, 130), c(250, 205, 160), "Fumee", 1, "Poison", nil, { "Doigts dans la manche", "Pas du voleur", "Mille visages", "Aiguille sous l'éventail" }),
		-- Les gardes des villes et le chef de l'Alliance
		Alliance = qi(c(235, 235, 245), c(200, 60, 50), "Lumiere", 1, "Onde", nil, { "Pique droite", "Lance du guet", "Mur de lances", "Trait du tigre blanc" }),
	}
	-- Ce que le Qi fait en plus sur une technique qui touche. Petit exprès : l'art porté (Config.Arts[id].Fx) reste le gros du pouvoir.
	Config.QiElements = {
		Poison = { Dot = 2, Ticks = 3, Every = 1, Word = "Poison" }, Brulure = { Dot = 3, Ticks = 2, Every = 0.6, Word = "Brûlure" },
		Gel = { Slow = 0.9 }, Poids = { Slow = 0.45, Push = 10 }, Onde = { Push = 20 }, Drain = { Leech = 5 }, Garde = { Guard = 0.7 },
	}
	-- Combattants du jeu : ce que chaque niveau sait faire. Qi : réserve ; Regen : par seconde ; Gap : repos entre deux techniques.
	Config.FoeTiers = {
		{ Name = "Disciple externe", Qi = 60, Regen = 1.8, Gap = 3.2, Moves = { "Estoc" } },
		{ Name = "Disciple interne", Qi = 100, Regen = 2.8, Gap = 2.6, Moves = { "Estoc", "Art" }, Aura = 1 },
		{ Name = "Ancien", Qi = 160, Regen = 4, Gap = 2.1, Moves = { "Art", "Enchainement", "Zone", "Intention" }, Aura = 2 },
		{ Name = "Chef", Qi = 240, Regen = 5.5, Gap = 1.6, Moves = { "Art", "Enchainement", "Zone", "Intention", "Ultime" }, Aura = 2 },
	}
	-- Cost : Qi ; Cool : secondes avant de pouvoir recommencer ; Wind : temps pour le voir venir ; Power : part du coup lourd
	Config.FoeMoves = {
		Pas = { Cost = 10, Cool = 6 }, Contre = { Cost = 8, Cool = 6 }, Esquive = { Cost = 12, Cool = 5 },
		Estoc = { Cost = 18, Cool = 6, Wind = 0.6, Power = 0.9, Range = 11, Angle = 45, Hits = 1 },
		Art = { Cost = 30, Cool = 9, Wind = 0.8, Power = 1.25, Range = 13, Angle = 110, Hits = 1 },
		Enchainement = { Cost = 35, Cool = 10, Wind = 0.6, Power = 1.5, Range = 9, Angle = 110, Hits = 3 },
		Zone = { Cost = 45, Cool = 13, Wind = 1.2, Power = 1.2, Range = 13, Angle = 360, Hits = 1, Break = true },
		Intention = { Cost = 20, Cool = 25, Wind = 0.7, Range = 18, Slow = 1.5 },
		Geomgi = { Cost = 40, Cool = 7, Wind = 0.7, Power = 1.1, Range = 60, Speed = 70 },
		Ultime = { Cost = 80, Cool = 28, Wind = 1.3, Power = 1.6, Range = 16, Angle = 150, Hits = 3, Break = true },
	}
	-- Le Qi que porte quelqu'un : l'art qu'il a choisi, sinon celui de sa faction, sinon celui de sa famille, sinon celui de la tenue de maison qu'il a sur le dos
	function Config.QiOf(p)
		local id = p.art or p.faction and p.faction.Id or Config.BirthHouse(p.birth) or p.town and p.town.Outfit
		return id and Config.QiAttr[id] and id or nil
	end
	-- La couleur de son propre Qi, à partir de l'état envoyé par le serveur : celle de sa maison, sinon celle que l'on a choisie
	function Config.QiColor(s)
		local soul = s.Soul and Config.QiAttr[s.Soul]
		return soul and soul.Main or Config.Colors[s.Color or 1].Color
	end
	-- Ce que laissent les manuels lus
	function Config.HasRead(read, gain)
		for id, books in pairs(Config.Grimoires) do
			for i, book in ipairs(books) do if book.Gain == gain and read and read[id .. i] then return true end end
		end
		return false
	end
end
