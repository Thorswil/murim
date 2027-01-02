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
	------------------------------------------------------------------
	-- Le répertoire de chaque secte, en quatre paliers. Une ligne : palier, nom, formes, arme, principe, puis Puissance, Portée, Zone, Vitesse.
	-- Total des points : Base 10, Avancé 12, Élite 13, Secret 14. formes : le nombre de formes que les étoiles débloquent (nil : aucune).
	-- Method : méthode de cultivation apprise au même palier. Sans arme, la ligne n'est qu'une méthode.
	-- Identifiant : maison + palier (« ShaolinElite »), suivi de 2 pour une seconde ligne au même palier (« CulteElite2 »).
	------------------------------------------------------------------
	Config.TierOrder = { "Base", "Avance", "Elite", "Secret" }
	Config.Tiers = {
		-- Power : dégâts ; Qi : coût ; Cool : attente avant Vitesse (Config.Compute) ; Cap : % de vie retiré au plus à royaume proche
		Base = { Name = "Base", Power = 1, Qi = 20, Cool = 6, Cap = 36, Seqs = { "LLH" } },
		Avance = { Name = "Avancé", Power = 1.04, Qi = 25, Cool = 7, Cap = 39, Seqs = { "LHLH" } },
		Elite = { Name = "Élite", Power = 1.08, Qi = 32, Cool = 8.5, Cap = 42, Seqs = { "HLLH", "LPLH" } },
		Secret = { Name = "Secret", Power = 1.12, Qi = 40, Cool = 10, Cap = 45, Seqs = { "HHLH", "HLHLH" } },
	}
	-- Le palier d'une technique : celui du répertoire ; un art de manuel sans maison compte comme avancé, une technique de joueur comme une base
	function Config.TierOf(tech) return (Config.TechSpec(tech) or tech).Tier or tech.Book and "Avance" or "Base" end
	Config.TierMargin = 4 -- points au-dessus de ce que permet l'Atelier
	local E, P, L = "Epee", "Poing", "Lance" -- sabre, hache et dague se tiennent comme l'épée ; bâton, trident et éventail comme la lance
	local function t(tier, name, formes, weapon, principle, a, b, c, d, method) return { Tier = tier, Name = name, formes = formes, Weapon = weapon, Principle = principle, P = { a, b, c, d }, Method = method } end
	Config.Repertoire = {
		MontHua = {
			t("Base", "Épée des Six Combinaisons", nil, E, "Rapide", 3, 2, 2, 3),
			t("Avance", "Épée des 24 Fleurs de Prunier", 24, E, "Rapide", 4, 3, 3, 2),
			{ Tier = "Elite", Name = "Qi du Nuage Pourpre", Method = "MontHuaElite" },
			t("Secret", "Technique de l'Aube Pourpre", nil, E, "Rapide", 5, 4, 3, 2),
		},
		Culte = {
			t("Base", "Souffle de la Flamme Sacrée", nil, E, "Rapide", 4, 2, 2, 2),
			t("Avance", "Épée des 24 Démons", 24, E, "Rapide", 5, 2, 3, 2),
			t("Elite", "Lune de Sang", nil, E, "Lourd", 5, 4, 3, 1),
			t("Elite", "Main Démoniaque des Cieux", nil, P, "Lourd", 5, 3, 3, 2),
			t("Secret", "Art Divin du Démon Céleste", nil, P, "Defense", 5, 4, 4, 1),
			t("Secret", "Épée du Ciel Inexistant", nil, E, "Rapide", 5, 4, 2, 3),
		},
		Shaolin = {
			t("Base", "Bâton du Jeune Arhat", 6, L, "Lourd", 4, 3, 2, 1),
			t("Avance", "Poing des Dix-Huit Gardiens", 18, P, "Rapide", 4, 2, 3, 3),
			t("Elite", "Bâton du Gardien Indomptable", nil, L, "Lourd", 5, 3, 4, 1),
			t("Secret", "Paume de l'Éveil Doré", nil, P, "Lourd", 5, 4, 4, 1),
		},
		Mendiants = {
			t("Base", "Bâton du Mendiant", nil, L, "Fluide", 3, 3, 2, 2),
			t("Avance", "Bâton des Sept Déviations", 7, L, "Rapide", 3, 4, 3, 2),
			t("Elite", "Paume de l'Écrasement", nil, P, "Lourd", 5, 3, 3, 2),
			t("Secret", "Paumes des Dix-Huit Souffles Célestes", 18, P, "Lourd", 5, 5, 3, 1),
		},
		Wudang = {
			t("Base", "Épée de la Paix", nil, E, "Defense", 3, 2, 3, 2),
			t("Avance", "Épée des Deux Souffles", 13, E, "Defense", 3, 3, 4, 2),
			t("Elite", "Épée des Deux Polarités", nil, E, "Fluide", 4, 3, 3, 3),
			t("Secret", "Canon du Vide et de la Plénitude", nil, P, "Defense", 4, 4, 5, 1, "WudangSecret"),
		},
		Kunlun = {
			t("Base", "Épée des Nuages Blancs", nil, E, "Fluide", 3, 3, 2, 2),
			t("Avance", "Épée de la Montagne Sacrée", 12, E, "Lourd", 4, 3, 3, 2),
			t("Elite", "Pas des Nuages Immortels", nil, E, "Fluide", 3, 4, 2, 4),
			t("Secret", "Épée Divine de Kunlun", nil, E, "Rapide", 5, 4, 3, 2),
		},
		Emei = {
			t("Base", "Épée du Lotus Blanc", nil, E, "Rapide", 3, 2, 3, 2),
			t("Avance", "Paume de Jade du Lotus", 9, P, "Fluide", 4, 3, 3, 2),
			t("Elite", "Épée des Neuf Cieux", nil, E, "Rapide", 4, 4, 3, 2),
			t("Secret", "Art Interne de la Lune Pure", nil, P, "Defense", 4, 4, 5, 1, "EmeiSecret"),
		},
		Kongtong = {
			t("Base", "Poing de Pierre", nil, P, "Lourd", 5, 1, 2, 2),
			t("Avance", "Sept Poings Destructeurs", 7, P, "Rapide", 5, 2, 2, 3),
			t("Elite", "Poing de la Montagne Brisée", nil, P, "Lourd", 5, 3, 4, 1),
			t("Secret", "Corps de Bronze de Kongtong", nil, P, "Defense", 5, 3, 5, 1),
		},
		Qingcheng = {
			t("Base", "Épée de Bambou", nil, E, "Rapide", 3, 3, 1, 3),
			t("Avance", "Épée du Pin Vert", 9, E, "Rapide", 4, 3, 2, 3),
			t("Elite", "Épée des Feuilles Volantes", nil, E, "Fluide", 3, 4, 3, 3),
			t("Secret", "Art Interne du Vent d'Émeraude", nil, P, "Fluide", 4, 5, 3, 2, "QingchengSecret"),
		},
		Zhongnan = {
			t("Base", "Épée de la Grue Grise", nil, E, "Rapide", 4, 3, 1, 2),
			t("Avance", "Épée des Neuf Grues", 9, E, "Rapide", 4, 3, 3, 2),
			t("Elite", "Épée de la Brume Céleste", nil, E, "Fluide", 4, 3, 4, 2),
			t("Secret", "Épée de la Grande Grue", nil, E, "Lourd", 5, 5, 3, 1),
		},
		Peng = {
			t("Base", "Sabre des Cinq Tigres", 5, E, "Lourd", 5, 2, 2, 1),
			t("Avance", "Sabre Fendant les Montagnes", nil, E, "Lourd", 5, 3, 3, 1),
			t("Elite", "Sabre du Roi Démon", nil, E, "Rapide", 5, 3, 3, 2),
			t("Secret", "Sabre Sanguinaire de Peng", nil, E, "Lourd", 5, 4, 4, 1),
		},
		Namgung = {
			t("Base", "Épée du Tonnerre", nil, E, "Rapide", 4, 2, 2, 2),
			t("Avance", "Épée de la Foudre Céleste", 9, E, "Rapide", 5, 3, 2, 2),
			t("Elite", "Épée de l'Empereur", nil, E, "Lourd", 5, 3, 4, 1),
			t("Secret", "Épée Impériale Divine", nil, E, "Lourd", 5, 5, 3, 1),
		},
		Tang = {
			t("Base", "Aiguilles Volantes", nil, P, "Rapide", 3, 4, 1, 2),
			t("Avance", "Pluie d'Aiguilles Empoisonnées", 12, P, "Rapide", 3, 5, 2, 2),
			t("Elite", "Paume des Mille Poisons", nil, P, "Lourd", 5, 3, 3, 2),
			t("Secret", "Art du Démon de Poison", nil, P, "Defense", 4, 5, 4, 1),
		},
		Murong = {
			t("Base", "Épée du Reflet", nil, E, "Defense", 3, 2, 3, 2),
			t("Avance", "Épée du Miroir d'Eau", 7, E, "Defense", 4, 3, 3, 2),
			t("Elite", "Épée Étoilée", nil, E, "Rapide", 4, 4, 3, 2),
			t("Secret", "Art des Étoiles Renversées", nil, P, "Defense", 5, 4, 4, 1),
		},
		Zhuge = {
			t("Base", "Éventail du Stratège", nil, L, "Defense", 3, 3, 3, 1),
			t("Avance", "Art du Bagua", 8, L, "Defense", 3, 4, 4, 1),
			t("Elite", "Formation des Cinq Éléments", nil, L, "Lourd", 4, 4, 4, 1),
			t("Secret", "Formation Céleste de Zhuge", nil, L, "Defense", 4, 5, 5, 0),
		},
		HallMort = {
			t("Base", "Griffes de l'Ombre", nil, P, "Fluide", 4, 2, 1, 3),
			t("Avance", "Pas du Spectre", nil, P, "Fluide", 4, 3, 1, 4),
			t("Elite", "Poing de l'Âme Morte", 6, P, "Rapide", 5, 3, 2, 3),
			t("Secret", "Art Interdit du Roi des Morts", nil, P, "Defense", 5, 4, 4, 1),
		},
		Sang = {
			t("Base", "Épée Écarlate", nil, E, "Rapide", 4, 2, 2, 2),
			t("Avance", "Paume du Sang Bouillant", 6, P, "Lourd", 5, 3, 2, 2),
			t("Elite", "Danse du Démon de Sang", nil, E, "Fluide", 4, 3, 4, 2),
			t("Secret", "Art du Démon de Sang", nil, P, "Rapide", 5, 4, 3, 2),
		},
		ForetVerte = {
			t("Base", "Hache du Brigand", nil, E, "Lourd", 5, 2, 2, 1),
			t("Avance", "Hache Fendant le Chêne", 5, E, "Lourd", 5, 2, 3, 2),
			t("Elite", "Brise-Roc", nil, P, "Lourd", 5, 3, 4, 1),
			t("Secret", "Rage du Roi de la Forêt", nil, E, "Rapide", 5, 3, 4, 2),
		},
		CoursDeau = {
			t("Base", "Trident du Fleuve", nil, L, "Fluide", 3, 4, 1, 2),
			t("Avance", "Vague Déferlante", 7, L, "Lourd", 4, 4, 3, 1),
			t("Elite", "Tourbillon des Profondeurs", nil, L, "Defense", 4, 3, 5, 1),
			t("Secret", "Art du Dragon d'Eau", nil, L, "Fluide", 5, 5, 3, 1),
		},
		Glace = {
			t("Base", "Épée de Givre", nil, E, "Rapide", 3, 3, 2, 2),
			t("Avance", "Paume de Glace Éternelle", 9, P, "Lourd", 4, 3, 3, 2),
			t("Elite", "Tempête de Cristaux", nil, E, "Rapide", 4, 4, 4, 1),
			t("Secret", "Cœur de Glace", nil, E, "Defense", 5, 4, 4, 1),
		},
		Bete = {
			t("Base", "Griffes du Loup", nil, P, "Fluide", 4, 1, 2, 3),
			t("Avance", "Cinq Griffes du Tigre", 5, P, "Rapide", 5, 2, 2, 3),
			t("Elite", "Rugissement du Roi Bête", nil, P, "Defense", 4, 4, 4, 1),
			t("Secret", "Corps Bestial", nil, P, "Fluide", 5, 3, 3, 3),
		},
		Soleil = {
			t("Base", "Paume de Braise", nil, P, "Rapide", 4, 2, 3, 1),
			t("Avance", "Poing du Soleil Levant", 7, P, "Rapide", 5, 2, 3, 2),
			t("Elite", "Flamme du Yang Pur", nil, P, "Lourd", 5, 4, 3, 1),
			t("Secret", "Soleil Ardent", nil, P, "Lourd", 5, 4, 5, 0),
		},
		Potala = {
			t("Base", "Bâton de Prière", nil, L, "Lourd", 4, 2, 3, 1),
			t("Avance", "Poing du Diamant Inébranlable", 8, P, "Lourd", 5, 2, 4, 1),
			t("Elite", "Corps du Sanctuaire Doré", nil, P, "Defense", 4, 3, 5, 1),
			t("Secret", "Art Tantrique du Grand Vajra", nil, P, "Lourd", 5, 4, 4, 1),
		},
		Hao = {
			t("Base", "Dague des Ruelles", nil, E, "Fluide", 3, 2, 1, 4),
			t("Avance", "Pas Sans Trace", nil, E, "Fluide", 3, 3, 1, 5),
			t("Elite", "Coup dans l'Ombre", 4, E, "Rapide", 5, 2, 1, 5),
			t("Secret", "Art de l'Assassin Invisible", nil, E, "Rapide", 5, 3, 1, 5),
		},
	}
	-- Forme de l'aura de chaque maison
	local SHAPE = { Shaolin = 8, MontHua = 2, Wudang = 4, Kunlun = 4, Emei = 5, Kongtong = 6, Qingcheng = 3, Zhongnan = 1, Mendiants = 4, Peng = 6, Namgung = 1, Tang = 3, Murong = 8, Zhuge = 8, Culte = 7, HallMort = 1, Sang = 6, ForetVerte = 6, CoursDeau = 4, Glace = 3, Bete = 6, Soleil = 5, Potala = 8, Hao = 1 }
	-- HouseTechs : la technique de base, qui prend la place de Premier Souffle. BookTechs : tout le reste, par identifiant.
	Config.HouseTechs = {}
	Config.BookTechs = {
		EpeeDivine = tech("Épée Divine", "Epee", "Rapide", "LHLH", 1, 201, 5, 3, 2, 2),
		PaumePierre = tech("Paume qui fend la pierre", "Poing", "Lourd", "HLH", 8, 202, 5, 2, 2, 2),
	}
	Config.BookTechOrder = { "EpeeDivine", "PaumePierre" }
	local place = 0
	for _, d in ipairs(Config.Domains) do
		local seen = {}
		place += 1
		for i, line in ipairs(Config.Repertoire[d.Id]) do
			seen[line.Tier] = (seen[line.Tier] or 0) + 1
			line.House, line.Id = d.Id, d.Id .. line.Tier .. (seen[line.Tier] > 1 and seen[line.Tier] or "")
			if line.Weapon then
				local spec = tech(line.Name, line.Weapon, line.Principle, Config.Tiers[line.Tier].Seqs[seen[line.Tier]], SHAPE[d.Id], 300 + place * 10 + i, table.unpack(line.P))
				spec.formes, spec.Tier, spec.House, spec.Method = line.formes, line.Tier, d.Id, line.Method
				if line.Tier == "Base" then
					Config.HouseTechs[d.Id] = spec
				else
					Config.BookTechs[line.Id] = spec
					table.insert(Config.BookTechOrder, line.Id)
				end
			end
		end
	end
	-- Les livres de la v38 ne portaient que le nom de la maison : même technique, même étoiles, nouveau nom
	Config.OldTechs = {}
	for _, id in ipairs({ "MontHua", "Shaolin", "Wudang", "Tang", "Namgung", "Culte", "Hao" }) do Config.OldTechs[id] = id .. "Avance" end
	-- La ligne d'une technique rangée dans l'Atelier, si elle vient d'un livre ou d'une maison
	function Config.TechSpec(tech) return tech.Book and Config.BookTechs[tech.Book] or tech.Base and Config.HouseTechs[tech.Base] or nil end
	-- Combien de formes les étoiles ont débloquées, et combien il y en a
	function Config.Forms(tech, stars)
		local spec = Config.TechSpec(tech)
		local all = spec and spec.formes
		if not all then return nil end
		return stars <= 0 and 0 or math.max(1, math.floor(all * math.min(stars, Config.MaxStars) / Config.MaxStars)), all
	end
	function Config.FormText(tech, stars)
		local n, all = Config.Forms(tech, stars)
		return n and "formes " .. n .. " / " .. all or nil
	end
	-- Ce qu'une maison enseigne à ce rang. standing : "Chef", "Heritier", "Elite" ou rien. Les arts d'élite du Culte ne vont qu'aux disciples directs du chef.
	Config.TierRank = { Base = 1, Avance = 2, Elite = 3 }
	function Config.TierOpen(house, tier, rank, standing)
		if tier == "Secret" then return standing == "Chef" or standing == "Heritier" end
		if standing then return true end
		return not (tier == "Elite" and house == "Culte") and rank >= Config.TierRank[tier]
	end
	function Config.TierNeed(house, tier)
		if tier == "Secret" then return "chef ou héritier" end
		if tier == "Elite" and house == "Culte" then return "disciple direct du chef" end
		return "rang " .. Config.TierRank[tier]
	end
	-- Les méthodes de cultivation des livres : mêmes réglages que C.Neigong (Cultivation.lua). Color : leur Qi dans la scène des méridiens
	Config.BookMethods = {
		EpeeDivine = { Name = "Souffle de l'Épée Divine", Speed = 1.22, Qi = 20, Regen = 1.05, Calm = 0.95, Color = Color3.fromRGB(214, 232, 255), Text = "Inspire la lame, expire le tranchant." },
		Grue = { Name = "Souffle de la Grue", Speed = 1.08, Regen = 1.12, Calm = 1.05, Color = Color3.fromRGB(190, 224, 240), Text = "Sur une patte, et sans trembler." },
	}
	-- Celles du répertoire : From et Tier disent quelle maison les enseigne, et à quel palier
	local function art(house, tier, m) m.From, m.Tier = house, tier return m end
	Config.BookMethods.MontHuaElite = art("MontHua", "Elite", { Name = "Qi du Nuage Pourpre", Speed = 1.24, Qi = 15, Regen = 1.1, Calm = 0.92, Color = Color3.fromRGB(168, 110, 224), Text = "À l'aube, le souffle prend la couleur des nuages." })
	Config.BookMethods.WudangSecret = art("Wudang", "Secret", { Name = "Canon du Vide et de la Plénitude", Speed = 1.22, Regen = 1.25, Calm = 1.15, Color = Color3.fromRGB(200, 214, 250), Text = "Le plein devient vide, le vide devient plein." })
	Config.BookMethods.EmeiSecret = art("Emei", "Secret", { Name = "Art Interne de la Lune Pure", Speed = 1.25, Regen = 1.15, Calm = 1.05, Color = Color3.fromRGB(252, 226, 240), Text = "La lune ne force pas la marée." })
	Config.BookMethods.QingchengSecret = art("Qingcheng", "Secret", { Name = "Art Interne du Vent d'Émeraude", Speed = 1.27, Regen = 1.12, Calm = 0.95, Color = Color3.fromRGB(70, 214, 150), Text = "Le pin plie, et le vent passe." })
	Config.BookMethodOrder = { "Grue", "EpeeDivine", "MontHuaElite", "WudangSecret", "EmeiSecret", "QingchengSecret" }
	-- Les manuels rares : aucun tirage ne les donne. Un événement les offre, côté serveur : town.savoir.give(player, "EpeeDivine")
	Config.RareManuals = {
		EpeeDivine = { Name = "Manuel de l'Épée Divine", Gain = "Qi", Text = "+15 Qi maximum", Tech = "EpeeDivine", Method = "EpeeDivine" },
	}
	-- Chaque art avancé, d'élite ou secret a aussi son manuel, prêt pour un événement : town.savoir.give(player, "ShaolinSecret")
	for _, lines in pairs(Config.Repertoire) do
		for _, line in ipairs(lines) do
			if line.Tier ~= "Base" then Config.RareManuals[line.Id] = { Name = "Manuel : " .. line.Name, Text = "Palier " .. Config.Tiers[line.Tier].Name, Tech = line.Weapon and line.Id or nil, Method = line.Method } end
		end
	end
	for _, m in ipairs(Config.Manuals) do
		if m.Id == "Paume" then m.Tech = "PaumePierre" elseif m.Id == "Grue" then m.Method = "Grue" end
	end
	-- Le dernier livre de chaque bibliothèque contient la technique avancée de la maison : qui l'a lu la garde, même s'il s'en va
	for id, books in pairs(Config.Grimoires) do books[#books].Tech = id .. "Avance" end
	-- Ce que dit un livre de lui-même : son bonus, sa technique, sa méthode
	function Config.BookText(b)
		local out = { b.Text }
		if b.Tech then table.insert(out, "technique « " .. Config.BookTechs[b.Tech].Name .. " »") end
		if b.Method then table.insert(out, "méthode de cultivation" .. (Config.BookMethods[b.Method] and " « " .. Config.BookMethods[b.Method].Name .. " »" or "")) end
		return table.concat(out, ", ")
	end
end
