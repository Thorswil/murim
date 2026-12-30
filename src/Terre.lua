-- Le murim entier, autour de Luoyang, d'après la carte de Lionel : mêmes directions, distances resserrées.
-- X vers l'est, Z vers le sud, Y : altitude du plateau (multiple de 4). L'entrée regarde Luoyang.
-- Front : du centre à la porte. Arena : place des duels, dans le repère du domaine. Kind : école, clan, ombre, culte, lointain.
do
	local c, v = Color3.fromRGB, Vector3.new
	Config.Domains = {
		{ Id = "Shaolin", Name = "Monastère Shaolin", Mount = "Mont Song", Sub = "Mille arts sous le ciel, tous nés ici", X = 900, Z = 270, Y = 16, R = 350, Front = 345, Glyph = "少", Arena = v(0, 36, -84), Color = c(226, 150, 60), Kind = "Secte" },
		{ Id = "MontHua", Name = "Secte du Mont Hua", Mount = "Mont Hua", Sub = "Là où l'épée fleurit", X = -920, Z = -70, Y = 32, R = 320, Front = 285, Glyph = "華", Arena = v(0, 54, -66), Color = c(240, 140, 175), Kind = "Secte" },
		{ Id = "Peng", Name = "Clan Peng", Mount = "Hebei", Sub = "Le sabre lourd du nord", X = 620, Z = -1100, Y = 12, R = 270, Front = 235, Glyph = "彭", Arena = v(0, 0.6, -62), Color = c(180, 60, 45), Kind = "Clan" },
		{ Id = "Namgung", Name = "Clan Namgung", Mount = "Anhui", Sub = "Les empereurs de l'épée", X = 1500, Z = 1150, Y = 16, R = 310, Front = 275, Glyph = "南", Arena = v(0, 21.6, -58), Color = c(60, 110, 190), Kind = "Clan" },
		{ Id = "Tang", Name = "Clan Tang", Mount = "Sichuan", Sub = "Aiguilles, poisons et bambous", X = -1650, Z = 900, Y = 28, R = 310, Front = 278, Glyph = "唐", Arena = v(0, 25.2, -66), Color = c(60, 140, 80), Kind = "Clan" },
		{ Id = "Murong", Name = "Clan Moyong", Mount = "Liaoning", Sub = "Chaque coup y est rendu", X = 1750, Z = -1650, Y = 8, R = 290, Front = 250, Glyph = "慕", Arena = v(0, 3, -70), Color = c(70, 160, 170), Kind = "Clan" },
		{ Id = "Zhuge", Name = "Clan Zhuge", Mount = "Hubei", Sub = "Huit portes, une seule est la bonne", X = 180, Z = 1350, Y = 8, R = 290, Front = 255, Glyph = "諸", Arena = v(0, 3, -84), Color = c(130, 90, 170), Kind = "Clan" },
		{ Id = "Culte", Name = "Culte du Démon céleste", Mount = "Les Cent Mille Monts", Sub = "Fais demi-tour tant que tu peux", X = -500, Z = 3080, Y = 60, R = 350, Front = 320, Glyph = "火", Arena = v(0, 22.6, -62), Color = c(190, 30, 40), Kind = "Culte", Hidden = true },
		{ Id = "Wudang", Name = "Secte de Wudang", Mount = "Monts Wudang", Sub = "Le mou vainc le dur", X = -480, Z = 1220, Y = 88, R = 320, Front = 285, Glyph = "武", Arena = v(0, 54, -62), Color = c(60, 120, 130), Kind = "Secte" },
		{ Id = "Kunlun", Name = "Secte de Kunlun", Mount = "Monts Kunlun", Sub = "Le toit du monde a des épées", X = -2650, Z = -650, Y = 152, R = 270, Front = 235, Glyph = "崑", Arena = v(0, 0.6, -92), Color = c(150, 200, 230), Kind = "Secte" },
		{ Id = "Emei", Name = "Secte d'Emei", Mount = "Mont Emei", Sub = "Une aiguille suffit", X = -2050, Z = 1780, Y = 108, R = 260, Front = 230, Glyph = "峨", Arena = v(0, 0.6, -92), Color = c(230, 170, 190), Kind = "Secte" },
		{ Id = "Kongtong", Name = "Secte de Kongtong", Mount = "Mont Kongtong", Sub = "Sept blessures, un seul poing", X = -1680, Z = -330, Y = 64, R = 250, Front = 220, Glyph = "崆", Arena = v(0, 0.6, -80), Color = c(170, 90, 60), Kind = "Secte" },
		{ Id = "Qingcheng", Name = "Secte de Qingcheng", Mount = "Mont Qingcheng", Sub = "Tu l'as vue bouger ? Trop tard", X = -2270, Z = 1130, Y = 64, R = 240, Front = 210, Glyph = "青", Arena = v(0, 0.6, -80), Color = c(90, 150, 110), Kind = "Secte" },
		{ Id = "Zhongnan", Name = "Secte de Zhongnan", Mount = "Monts Zhongnan", Sub = "Second du Mont Hua ? Répète.", X = -1000, Z = 660, Y = 60, R = 250, Front = 220, Glyph = "終", Arena = v(0, 0.6, -84), Color = c(110, 120, 150), Kind = "Secte" },
		{ Id = "Mendiants", Name = "Secte des Mendiants", Mount = "Kaifeng", Sub = "Ils savent déjà ton nom", X = 1520, Z = -190, Y = 4, R = 210, Front = 180, Glyph = "丐", Arena = v(0, 0.6, -40), Color = c(150, 120, 70), Kind = "Secte" },
		{ Id = "ForetVerte", Name = "Forteresse de la Forêt Verte", Mount = "Nokrim", Sub = "Ta bourse ou ta bourse", X = 850, Z = 950, Y = 40, R = 200, Front = 170, Glyph = "綠", Arena = v(0, 0.6, -50), Color = c(80, 120, 60), Kind = "Ombre" },
		{ Id = "CoursDeau", Name = "Clan des Cours d'Eau", Mount = "Lac Dongting", Sub = "Ici, le fleuve se paie", X = 480, Z = 2070, Y = 0, R = 230, Front = 200, Glyph = "水", Arena = v(0, 3, -60), Color = c(50, 100, 150), Kind = "Ombre" },
		{ Id = "HallMort", Name = "Hall de la Mort", Mount = "Gorge sans nom", Sub = "Ton nom est déjà gravé", X = -1230, Z = 2420, Y = 8, R = 210, Front = 180, Glyph = "死", Arena = v(0, 0.6, -60), Color = c(90, 90, 105), Kind = "Ombre", Hidden = true },
		{ Id = "Sang", Name = "Vallée de l'Enfer", Mount = "Secte du Sang", Sub = "La rivière n'est pas rouge à cause de l'argile", X = -1950, Z = 2900, Y = 20, R = 230, Front = 200, Glyph = "血", Arena = v(0, 0.6, -64), Color = c(160, 20, 30), Kind = "Ombre", Hidden = true },
		{ Id = "Glace", Name = "Palais de Glace", Mount = "Mer du Nord", Sub = "Même le vent y gèle", X = -250, Z = -2700, Y = 0, R = 260, Front = 225, Glyph = "冰", Arena = v(0, 0.6, -84), Color = c(130, 200, 240), Kind = "Lointain" },
		{ Id = "Bete", Name = "Palais de la Bête", Mount = "Mer du Sud", Sub = "Ne cours pas. Surtout, ne cours pas.", X = 900, Z = 3280, Y = 12, R = 250, Front = 220, Glyph = "獸", Arena = v(0, 0.6, -76), Color = c(200, 130, 50), Kind = "Lointain" },
		{ Id = "Soleil", Name = "Palais du Soleil", Mount = "Monts Huoyan", Sub = "Le sable y brûle encore la nuit", X = -2600, Z = -1560, Y = 40, R = 250, Front = 220, Glyph = "日", Arena = v(0, 0.6, -80), Color = c(240, 180, 60), Kind = "Lointain" },
		{ Id = "Potala", Name = "Palais du Potala", Mount = "Plateau du Tibet", Sub = "Mille marches, mille prières", X = -2650, Z = 1760, Y = 140, R = 260, Front = 225, Glyph = "藏", Arena = v(0, 0.6, -110), Color = c(190, 60, 50), Kind = "Lointain" },
		-- Toujours en dernier : les relais déjà visités sont sauvés par leur numéro
		{ Id = "Hao", Name = "Secte Hao", Mount = "Vallon des Lanternes", Sub = "Ici, tout le monde écoute", X = -1250, Z = -1350, Y = 24, R = 250, Front = 215, Glyph = "耳", Arena = v(0, 10.8, -58), Color = c(180, 60, 110), Kind = "Secte", Hidden = true },
	}
	-- Lieux à découvrir entre les domaines
	Config.Spots = {
		{ Kind = "Bataille", Name = "Plaine des Mille Lames", Sub = "Personne n'a gagné, ce jour-là", X = 330, Z = 690, Y = 0, R = 105 },
		{ Kind = "Pics", Name = "Forêt des Pics", Sub = "On y grimpe, ou on s'y perd", X = -450, Z = 2330, Y = 8, R = 155 },
		{ Kind = "Ginkgo", Name = "Le Ginkgo millénaire", Sub = "Il a vu naître les neuf sectes", X = 1720, Z = 420, Y = 12, R = 90 },
		{ Kind = "Hameau", Name = "Hameau des Potiers", Sub = "Terre rouge et mains patientes", X = 1080, Z = -420, Y = 8, R = 120 },
		{ Kind = "Ruine", Name = "Temple oublié", Sub = "Son dieu a perdu la tête", X = -1480, Z = -860, Y = 40, R = 95 },
		{ Kind = "Sources", Name = "Sources de la Grue", Sub = "Eaux chaudes, trêve obligatoire", X = -1250, Z = 1480, Y = 32, R = 105 },
		{ Kind = "Bambous", Name = "Mer de bambous", Sub = "Le vent y chuchote", X = -1900, Z = 420, Y = 40, R = 150 },
		{ Kind = "Hameau", Name = "Hameau de la Brume", Sub = "On y ferme sa porte la nuit", X = -870, Z = 2130, Y = 16, R = 120, Turn = 180 },
		{ Kind = "Hameau", Name = "Port de la Mer du Sud", Sub = "Le poisson ment moins que les hommes", X = 1000, Z = 2600, Y = 8, R = 120, Turn = 180 },
		{ Kind = "Hameau", Name = "Oasis de Turfan", Sub = "La route de la soie boit ici", X = -2150, Z = -1340, Y = 32, R = 120 },
		-- Lieux spirituels et cour du corps : ils regardent Luoyang. Arcane : la technique gravée sur leur stèle
		{ Kind = "Cascade", Name = "Cascade du Dragon d'argent", Sub = "La lune s'y baigne", X = -1050, Z = -750, Y = 32, R = 70, Arcane = "Tonnerre" },
		{ Kind = "Cascade", Name = "Chute des Neuf Brumes", Sub = "On y compte jusqu'à huit", X = -2475, Z = 425, Y = 104, R = 70, Arcane = "Brumes" },
		{ Kind = "Falaise", Name = "Falaise de l'Aube", Sub = "Le soleil y monte avant toi", X = -350, Z = -1950, Y = 28, R = 70, Arcane = "Ciel" },
		{ Kind = "Falaise", Name = "Rocher du Corbeau d'or", Sub = "Pas d'escalier. C'est voulu.", X = 1450, Z = -1250, Y = 8, R = 70, Arcane = "Sang" },
		{ Kind = "Grotte", Name = "Grotte du Souffle ancien", Sub = "Quelqu'un y respire encore", X = 950, Z = 2050, Y = 12, R = 70, Arcane = "Meridiens" },
		{ Kind = "Grotte", Name = "Grotte des Cent Veines", Sub = "La pierre a un pouls", X = -1525, Z = 1550, Y = 32, R = 70, Arcane = "Dernier" },
		{ Kind = "Corps", Name = "Cour du Corps de Fer", Sub = "La pierre ne se soulève pas toute seule", X = 770, Z = -480, Y = 12, R = 70 },
	}
	for _, s in ipairs(Config.Spots) do if s.Kind == "Cascade" or s.Kind == "Falaise" or s.Kind == "Grotte" or s.Kind == "Corps" then s.Turn = math.deg(math.atan2(s.X, s.Z)) end end
	-- Monts nommés de la carte : hauteur et rayon
	Config.Mounts = {
		{ Name = "Mont Taibai", X = -1390, Z = 200, H = 300, R = 210 }, { Name = "Mont Tai", X = 2030, Z = -330, H = 330, R = 250 }, { Name = "Mont Heng du Nord", X = -100, Z = -1560, H = 300, R = 270 },
		{ Name = "Mont Heng du Sud", X = 60, Z = 2640, H = 270, R = 250 }, { Name = "Mont Huang", X = 2010, Z = 1210, H = 320, R = 210 }, { Name = "Mont Lu", X = 1420, Z = 2100, H = 250, R = 220 },
		{ Name = "Monts Qilian", X = -2160, Z = -620, H = 330, R = 190 }, { Name = "Monts Tian", X = -2800, Z = -2180, H = 380, R = 320 }, { Name = "Mont Huoyan", X = -2180, Z = -1700, H = 190, R = 200 },
		{ Name = "Qomolangma", X = -2780, Z = 2480, H = 520, R = 390 }, { Name = "Mont Mingsha", X = -1750, Z = -1650, H = 90, R = 260 }, { Name = "Monts Changbai", X = 2060, Z = -2350, H = 340, R = 330 },
		{ Name = "Monts Yin", X = -1180, Z = -2400, H = 260, R = 300 }, { Name = "Monts Yan", X = 850, Z = -1800, H = 230, R = 260 },
	}
end
Config.Bounds = { X0 = -3150, X1 = 2560, Z0 = -3150, Z1 = 3860 } -- depuis Luoyang
-- Fleuves : largeur, puis points
Config.Rivers = {
	{ 30, "Fleuve Jaune", { -2420, -1010 }, { -1900, -1130 }, { -1560, -1500 }, { -1180, -1930 }, { -700, -1900 }, { -560, -1300 }, { -420, -760 }, { 0, -650 }, { 640, -660 }, { 1250, -730 }, { 1700, -980 }, { 2300, -1000 }, { 2700, -1000 } },
	{ 38, "Yangtsé", { -2450, 2250 }, { -1950, 2190 }, { -1500, 1960 }, { -900, 1830 }, { -300, 1860 }, { 230, 2010 }, { 700, 1960 }, { 1080, 1740 }, { 1500, 1620 }, { 2100, 1660 }, { 2700, 1600 } },
}
Config.Lakes = { { Name = "Lac Dongting", X = 480, Z = 2070, R = 270 }, { Name = "Lac Poyang", X = 1080, Z = 1720, R = 120 }, { Name = "Lac Qinghai", X = -2330, Z = -900, R = 110 } }
Config.WaterY = -2
function Config.DomainFrame(d)
	local at = Config.Plains + Vector3.new(d.X, d.Y + 0.2, d.Z)
	return CFrame.lookAt(at, Vector3.new(Config.Plains.X, at.Y, Config.Plains.Z))
end
-- Un point d'un domaine, en coordonnées du monde
function Config.DomainPoint(d, x, y, z) return (Config.DomainFrame(d) * CFrame.new(x, y, z)).Position end
for _, s in ipairs(Config.Spots) do table.insert(Config.Places, { Name = s.Name, Sub = s.Sub, X = Config.Plains.X + s.X, Z = s.Z, R = s.R, Spot = true, Kind = s.Kind }) end
for _, d in ipairs(Config.Domains) do
	table.insert(Config.Places, { Name = d.Name, Sub = d.Mount .. "  ·  " .. d.Sub, X = Config.Plains.X + d.X, Z = d.Z, R = d.R, Domain = d.Id, Hidden = d.Hidden })
end
for _, m in ipairs(Config.Mounts) do table.insert(Config.Places, { Name = m.Name, Sub = "Montagne", X = Config.Plains.X + m.X, Z = m.Z, R = m.R * 0.85, Mount = m.H }) end
Config.Town = Vector3.new(0, 0, 300)
Config.Market = Vector3.new(0, 0, 352)
-- Les six terrains fixes des anciennes versions, pour retrouver les sectes déjà installées
Config.OldPlots = {
	{ X = -230, Z = -300 }, { X = 0, Z = -390 }, { X = 240, Z = -330 }, { X = -420, Z = 260 }, { X = 400, Z = 270 }, { X = -220, Z = 450 },
}
Config.Camps = {
	{ X = -350, Z = 10, Count = 4 },
	{ X = 235, Z = 95, Count = 3, Boss = true },
	{ X = 4470, Z = 480, Count = 4, Boss = true },
	{ X = 3480, Z = -430, Count = 4 },
	-- Les avant-postes du culte, sur le sentier du sud ; puis des bandits le long des routes
	{ X = 3560, Z = 2560, Y = 40, Count = 4, Kind = "Culte", Boss = true },
	{ X = 3150, Z = 2760, Y = 40, Count = 4, Kind = "Culte" },
	{ X = 5320, Z = 720, Y = 12, Count = 4 }, { X = 2560, Z = 620, Y = 36, Count = 4, Boss = true }, { X = 3180, Z = -900, Y = 24, Count = 4 }, { X = 5180, Z = -1300, Y = 12, Count = 4 },
	{ X = 1950, Z = 60, Y = 72, Count = 4 }, { X = 4760, Z = 1560, Y = 12, Count = 4, Boss = true },
}
