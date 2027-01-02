------------------------------------------------------------------
-- Le Qi de chaque maison : une seule table pour les couleurs, les effets et le pouvoir. Changer une ligne ici change tout.
-- Main, Second : couleurs ; Kind : matière du Qi (voir QiEcran) ; Air : ce qui tombe du ciel dans le domaine ; Shape : forme des techniques (1 à 8) ;
-- Les couleurs suivent VfxSectes ; Wudang, Hall de la Mort, Vallée de l'Enfer, Forêt Verte et Hao ont ici une teinte plus claire, lisible sur la barre de Qi
-- Element : voir QiElements ; Wide : lames plus larges ; Moves : coup rapide, art de la maison, technique de zone, lame de Qi. L'ultime est Config.Arts[id].Tech.
------------------------------------------------------------------
do
	local c = Color3.fromRGB
	local function qi(main, second, kind, shape, element, air, moves, wide)
		return { Main = main, Second = second, Kind = kind, Shape = shape, Element = element, Air = air, Moves = moves, Wide = wide }
	end
	Config.QiAttr = {
		MontHua = qi(c(244, 114, 182), c(255, 241, 242), "Petale", 2, nil, "Petales", { "Premier bourgeon", "Branche fleurie sous le givre", "Mille pruniers en fleur", "Pétale tranchant" }),
		Shaolin = qi(c(255, 209, 102), c(217, 119, 6), "Lumiere", 8, "Garde", nil, { "Poing droit de l'arhat", "Sceau du bronze", "La cloche résonne", "Paume à distance" }),
		Wudang = qi(c(111, 155, 245), c(248, 250, 252), "Ruban", 4, "Garde", nil, { "Fil de soie", "Le doux vainc le dur", "Grand cercle du yin et du yang", "Ruban du ciel clair" }),
		Tang = qi(c(168, 85, 247), c(132, 204, 22), "Vapeur", 3, "Poison", nil, { "Aiguille d'ombre", "Éventail de venin", "Brume aux cent poisons", "Vol d'aiguilles vertes" }),
		Culte = qi(c(251, 146, 60), c(254, 243, 199), "Flamme", 7, "Brulure", "Cendres", { "Griffe du disciple noir", "Sang qui bout", "Cent mille âmes en colère", "Croissant du démon" }),
		Namgung = qi(c(37, 99, 235), c(224, 242, 254), "Eclair", 1, "Onde", nil, { "Trait d'azur", "L'épée du souverain", "Le ciel s'effondre", "Croissant impérial" }, 1.35),
		Peng = qi(c(239, 68, 68), c(249, 115, 22), "Roche", 6, "Poids", nil, { "Coup d'épaule du tigre", "Sabre qui fend la porte", "La montagne tombe", "Crevasse" }),
		Mendiants = qi(c(245, 158, 11), c(146, 64, 14), "Vent", 4, "Onde", nil, { "Bâton du chien errant", "Le dragon lève la tête", "Ronde des cent bols", "Souffle du dragon" }),
		Glace = qi(c(125, 211, 252), c(255, 255, 255), "Givre", 3, "Gel", "Neige", { "Éclat de givre", "Paume de l'hiver", "Lac gelé", "Croissant de glace" }),
		Murong = qi(c(29, 78, 216), c(203, 213, 225), "Ruban", 8, "Garde", nil, { "Reflet furtif", "Étoiles déplacées", "Le lac se retourne", "Onde du miroir" }),
		Zhuge = qi(c(6, 182, 212), c(253, 224, 71), "Lumiere", 8, "Onde", nil, { "Pion avancé", "Porte de l'effroi", "Formation des huit portes", "Trait du stratège" }),
		Kunlun = qi(c(52, 211, 153), c(236, 254, 255), "Vent", 4, "Gel", "Neige", { "Pas du nuage", "Dragon des neiges", "Tempête des hauts sommets", "Vent coupant" }),
		Emei = qi(c(251, 207, 232), c(253, 230, 138), "Petale", 5, "Garde", "Petales", { "Aiguille de lotus", "Lotus qui s'ouvre", "Neuf lotus sur l'eau", "Pétale d'or" }),
		Kongtong = qi(c(180, 83, 9), c(245, 158, 11), "Roche", 6, "Poids", nil, { "Première blessure", "Quatrième blessure", "Les os du monde", "Poing qui traverse" }),
		Qingcheng = qi(c(16, 185, 129), c(6, 95, 70), "Vent", 3, "Onde", "Feuilles", { "Aiguille de pin", "Vent dans les branches", "La forêt s'éveille", "Lame de sève" }),
		Zhongnan = qi(c(56, 189, 248), c(255, 255, 255), "Eclair", 1, "Onde", nil, { "Coup mille fois répété", "Épée du devoir", "Trois mille coups", "Trait de fer" }),
		ForetVerte = qi(c(47, 158, 91), c(120, 53, 15), "Roche", 6, "Poids", "Feuilles", { "Coup bas", "Fendeur de troncs", "Loi de la forêt", "Hache de vent" }),
		CoursDeau = qi(c(14, 165, 233), c(240, 249, 255), "Ruban", 4, "Onde", nil, { "Harpon", "Courant de fond", "Marée haute", "Lame d'écume" }),
		HallMort = qi(c(45, 212, 191), c(107, 114, 128), "Fumee", 1, "Poison", nil, { "Entre deux côtes", "Trois ombres", "La lampe s'éteint", "Fil invisible" }),
		Sang = qi(c(196, 34, 34), c(31, 41, 55), "Vapeur", 6, "Drain", "Cendres", { "Ongle rouge", "Coupe renversée", "Pluie écarlate", "Faux de sang" }),
		Bete = qi(c(217, 119, 6), c(234, 88, 12), "Vent", 6, "Onde", "Feuilles", { "Coup de patte", "Bond du tigre", "Rugissement", "Griffe de vent" }),
		Soleil = qi(c(250, 204, 21), c(249, 115, 22), "Flamme", 5, "Brulure", nil, { "Étincelle", "Paume de midi", "Couronne solaire", "Croissant de braise" }),
		Potala = qi(c(234, 88, 12), c(251, 191, 36), "Lumiere", 8, "Garde", "Neige", { "Coup du vajra", "Grande main", "Roue des mantras", "Sceau volant" }),
		Hao = qi(c(156, 163, 175), c(127, 29, 29), "Fumee", 1, "Poison", nil, { "Doigts dans la manche", "Pas du voleur", "Mille visages", "Aiguille sous l'éventail" }),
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
	-- Le chef du Culte et son héritier ont leur propre Qi : rouge sang bordé de noir
	local demon = table.clone(Config.QiAttr.Culte)
	demon.Main, demon.Second = c(220, 38, 38), c(9, 9, 11)
	function Config.QiLook(id, high) return id and (high and id == "Culte" and demon or Config.QiAttr[id]) or nil end
	function Config.QiModel(model) return Config.QiLook(model:GetAttribute("Souffle"), model:GetAttribute("Haut")) end
	-- Le Qi que porte quelqu'un : l'art qu'il a choisi, sinon celui de sa faction, sinon celui de sa famille, sinon celui de la tenue de maison qu'il a sur le dos
	function Config.QiOf(p)
		local id = p.art or p.faction and p.faction.Id or Config.BirthHouse(p.birth) or p.town and p.town.Outfit
		return id and Config.QiAttr[id] and id or nil
	end
	-- La couleur de son propre Qi, à partir de l'état envoyé par le serveur : celle de sa maison, sinon celle que l'on a choisie
	function Config.QiColor(s)
		local soul = Config.QiLook(s.Soul, s.High)
		return soul and soul.Main or Config.Colors[s.Color or 1].Color
	end
	-- Ce que laissent les manuels lus
	function Config.HasRead(read, gain)
		for id, books in pairs(Config.Grimoires) do
			for i, book in ipairs(books) do if book.Gain == gain and read and read[id .. i] then return true end end
		end
		for id, book in pairs(Config.RareManuals) do if book.Gain == gain and read and read["Rare" .. id] then return true end end
		return false
	end
end
