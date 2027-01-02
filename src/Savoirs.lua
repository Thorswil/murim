------------------------------------------------------------------
-- Ce qu'un livre ou une maison enseigne pour de vrai : des techniques et des méthodes de cultivation.
-- N'importe quel manuel (Config.Manuals, Config.Grimoires, Config.RareManuals) peut porter Tech = une ligne de BookTechs et Method = une méthode
-- de cultivation (BookMethods, ou le neigong d'une maison), en plus de son bonus éventuel. Le module Savoir s'occupe du reste.
------------------------------------------------------------------
do
	local function tech(name, weapon, principle, seq, shape, style, power, reach, zone, speed)
		return { Name = name, Weapon = weapon, Principle = principle, Flaw = "Aucune", Seq = seq, Start = "Neutre", Shape = shape, Style = style, Stats = { Puissance = power, Portee = reach, Zone = zone, Vitesse = speed } }
	end
	-- La première technique, pour qui n'a pas de maison
	Config.FirstTech = tech("Premier Souffle", "Epee", "Rapide", "LLH", 1, 1, 4, 2, 2, 2)
	-- La technique de base de chaque secte : elle prend la place de Premier Souffle. Toutes valent dix points, comme lui.
	Config.HouseTechs = {
		Shaolin = tech("Bâton du jeune arhat", "Lance", "Lourd", "LLH", 8, 101, 4, 3, 2, 1),
		MontHua = tech("Premier bourgeon de prunier", "Epee", "Rapide", "LLH", 2, 102, 3, 2, 2, 3),
		Wudang = tech("Premier cercle du Taiji", "Epee", "Defense", "LLH", 4, 103, 3, 2, 3, 2),
		Kunlun = tech("Pas sur le nuage", "Epee", "Fluide", "LLH", 4, 104, 3, 3, 2, 2),
		Emei = tech("Lotus qui s'éveille", "Epee", "Rapide", "LLH", 5, 105, 3, 2, 3, 2),
		Kongtong = tech("Première blessure", "Poing", "Lourd", "LLH", 6, 106, 5, 1, 2, 2),
		Qingcheng = tech("Aiguille de pin", "Epee", "Rapide", "LLH", 3, 107, 3, 3, 1, 3),
		Zhongnan = tech("Envol de la grue", "Epee", "Rapide", "LLH", 1, 108, 4, 3, 1, 2),
		Mendiants = tech("Bâton du chien errant", "Lance", "Fluide", "LLH", 4, 109, 3, 3, 2, 2),
		Peng = tech("Sabre du jeune tigre", "Epee", "Lourd", "LLH", 6, 110, 5, 2, 2, 1),
		Namgung = tech("Trait d'azur", "Epee", "Rapide", "LLH", 1, 111, 4, 2, 2, 2),
		Tang = tech("Aiguille d'ombre", "Poing", "Rapide", "LLH", 3, 112, 3, 4, 1, 2),
		Murong = tech("Reflet sur le lac", "Epee", "Defense", "LLH", 8, 113, 3, 2, 3, 2),
		Zhuge = tech("Première porte du Bagua", "Lance", "Defense", "LLH", 8, 114, 3, 3, 3, 1),
		Culte = tech("Étincelle sacrée", "Epee", "Rapide", "LLH", 7, 115, 4, 2, 2, 2),
		HallMort = tech("Entre deux côtes", "Epee", "Fluide", "LLH", 1, 116, 4, 2, 1, 3),
		Sang = tech("Ongle rouge", "Poing", "Rapide", "LLH", 6, 117, 4, 2, 2, 2),
		ForetVerte = tech("Coup du bûcheron", "Epee", "Lourd", "LLH", 6, 118, 5, 2, 2, 1),
		CoursDeau = tech("Harpon des hauts-fonds", "Lance", "Fluide", "LLH", 4, 119, 3, 4, 1, 2),
		Glace = tech("Éclat de givre", "Epee", "Rapide", "LLH", 3, 120, 3, 3, 2, 2),
		Bete = tech("Coup de patte", "Poing", "Fluide", "LLH", 6, 121, 4, 1, 2, 3),
		Soleil = tech("Étincelle de midi", "Lance", "Rapide", "LLH", 5, 122, 4, 2, 3, 1),
		Potala = tech("Coup du vajra", "Poing", "Lourd", "LLH", 8, 123, 4, 2, 3, 1),
		Hao = tech("Doigts dans la manche", "Epee", "Fluide", "LLH", 1, 124, 3, 2, 1, 4),
	}
	-- Les techniques que l'on n'apprend que dans un livre : deux points de plus que celles de l'Atelier
	Config.BookTechs = {
		EpeeDivine = tech("Épée Divine", "Epee", "Rapide", "LHLH", 1, 201, 5, 3, 2, 2),
		PaumePierre = tech("Paume qui fend la pierre", "Poing", "Lourd", "HLH", 8, 202, 5, 2, 2, 2),
		MontHua = tech("Vingt-quatre saisons", "Epee", "Rapide", "LHLH", 2, 211, 4, 3, 3, 2),
		Shaolin = tech("Bâton des dix-huit arhats", "Lance", "Lourd", "HLLH", 8, 212, 4, 3, 4, 1),
		Wudang = tech("Retour au sans-forme", "Epee", "Defense", "LPLH", 4, 213, 3, 3, 4, 2),
		Tang = tech("Pluie de cent aiguilles", "Poing", "Rapide", "LLLH", 3, 214, 3, 5, 2, 2),
		Namgung = tech("Ciel immense", "Epee", "Lourd", "HLLH", 1, 215, 5, 3, 3, 1),
		Culte = tech("Feu qui ne s'éteint pas", "Epee", "Rapide", "LHLH", 7, 216, 5, 2, 3, 2),
		Hao = tech("Le vrai nom", "Epee", "Fluide", "LPLH", 1, 217, 4, 2, 2, 4),
	}
	Config.BookTechOrder = { "EpeeDivine", "PaumePierre", "MontHua", "Shaolin", "Wudang", "Tang", "Namgung", "Culte", "Hao" }
	-- Les méthodes de cultivation des livres : mêmes réglages que C.Neigong (Cultivation.lua). Color : leur Qi dans la scène des méridiens
	Config.BookMethods = {
		EpeeDivine = { Name = "Souffle de l'Épée Divine", Speed = 1.22, Qi = 20, Regen = 1.05, Calm = 0.95, Color = Color3.fromRGB(214, 232, 255), Text = "Inspire la lame, expire le tranchant." },
		Grue = { Name = "Souffle de la Grue", Speed = 1.08, Regen = 1.12, Calm = 1.05, Color = Color3.fromRGB(190, 224, 240), Text = "Sur une patte, et sans trembler." },
	}
	Config.BookMethodOrder = { "Grue", "EpeeDivine" }
	-- Les manuels rares : aucun tirage ne les donne. Un événement les offre, côté serveur : town.savoir.give(player, "EpeeDivine")
	Config.RareManuals = {
		EpeeDivine = { Name = "Manuel de l'Épée Divine", Gain = "Qi", Text = "+15 Qi maximum", Tech = "EpeeDivine", Method = "EpeeDivine" },
	}
	for _, m in ipairs(Config.Manuals) do
		if m.Id == "Paume" then m.Tech = "PaumePierre" elseif m.Id == "Grue" then m.Method = "Grue" end
	end
	-- Le dernier livre de chaque bibliothèque contient la grande technique de la maison
	for id, books in pairs(Config.Grimoires) do if Config.BookTechs[id] then books[#books].Tech = id end end
	-- Ce que dit un livre de lui-même : son bonus, sa technique, sa méthode
	function Config.BookText(b)
		local out = { b.Text }
		if b.Tech then table.insert(out, "technique « " .. Config.BookTechs[b.Tech].Name .. " »") end
		if b.Method then table.insert(out, "méthode de cultivation" .. (Config.BookMethods[b.Method] and " « " .. Config.BookMethods[b.Method].Name .. " »" or "")) end
		return table.concat(out, ", ")
	end
end
