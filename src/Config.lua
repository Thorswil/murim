-- Règles communes au serveur et à l'écran. Le serveur recalcule toujours tout lui-même.
local Config = {}

Config.RingCenter = Vector3.new(0, 1, -20)
Config.RingRadius = 27
Config.MaxQi = 100
Config.Budget = 10 -- points à répartir
Config.MaxStat = 5 -- maximum par ligne
Config.DamageCap = 45 -- plafond le plus haut, en % de la vie d'un joueur ; chaque palier a le sien (Config.Tiers, Cap : 36, 39, 42, 45)
Config.CapTotal = true -- ce plafond compte aussi les bonus du combat (contre, garde brisée, royaume, aura) et les trois frappes d'une technique rapide. false : il ne vaut qu'avant les bonus
function Config.CapOf(tech) return Config.Tiers[Config.TierOf(tech)].Cap end
-- Grand écart de royaume (From royaumes ou plus) : le plafond se lève, les dégâts grandissent de Step par royaume au-delà du premier.
-- Une cible qui avait encore Full de sa vie au début du lancer en garde Floor : elle sent l'écart, et peut fuir.
Config.Gap = { From = 3, Step = 0.25, Full = 0.8, Floor = 0.12 }
function Config.GapPower(gap) return gap >= Config.Gap.From and 1 + Config.Gap.Step * (gap - 1) or 1 end
-- Mode photo : vitesse de la caméra (studs par seconde), sensibilité, distance la plus grande au personnage
Config.Photo = { Speed = 24, Min = 2, Max = 160, Turn = 0.004, Reach = 400 }
Config.Slots = 10 -- au plus. On commence avec 3, le reste s'ouvre avec l'expérience martiale
Config.SlotNeed = { 0, 0, 0, 8, 16, 26, 38, 52, 68, 86 }
-- Expérience martiale : les étoiles de ses techniques, plus ses arts externes
function Config.Martial(techs, body)
	local total = body
	for _, tech in pairs(techs) do
		local best = 0
		for _, m in pairs(tech.Mastery) do best = math.max(best, m.Stars) end
		total += best
	end
	return total
end
function Config.SlotsFor(martial)
	local n = 0
	for i, need in ipairs(Config.SlotNeed) do if martial >= need then n = i end end
	return n
end
-- Départs : la même suite peut servir à plusieurs techniques selon ce qu'on fait à la première touche
Config.StartOrder = { "Neutre", "Avant", "Arriere", "Cote", "Air" }
Config.Starts = {
	Neutre = { Name = "Libre", Sign = "", Desc = "Marche dans toutes les positions, sauf si une autre technique a un départ plus précis." },
	Avant = { Name = "En avançant", Sign = "↑ ", Desc = "Avance pendant la première touche." },
	Arriere = { Name = "En reculant", Sign = "↓ ", Desc = "Recule pendant la première touche." },
	Cote = { Name = "De côté", Sign = "↔ ", Desc = "Va sur le côté pendant la première touche." },
	Air = { Name = "En l'air", Sign = "⤒ ", Desc = "Saute, puis commence la suite." },
}
Config.MinSeq, Config.MaxSeq, Config.ChainWait = 3, 6, 0.3
-- Quelle technique répond à ces touches ? La plus longue gagne, puis le départ le plus précis.
-- keys, starts : dernières touches et position à chaque touche. Deuxième réponse : une suite plus longue est encore possible.
function Config.Match(techs, keys, starts)
	local best, more = nil, false
	local function fits(tech, at) return (tech.Start or "Neutre") == "Neutre" or tech.Start == starts[at] end
	for i = 1, Config.Slots do
		local tech = techs[i]
		if tech then
			local at = #keys - #tech.Seq + 1
			if at >= 1 and string.sub(keys, at) == tech.Seq and fits(tech, at) then
				local gain = #tech.Seq * 2 + ((tech.Start or "Neutre") ~= "Neutre" and 1 or 0)
				if not best or gain > best.Gain then best = { Tech = tech, Gain = gain } end
			end
		end
	end
	local least = best and #best.Tech.Seq or Config.MinSeq
	for i = 1, Config.Slots do
		local tech = techs[i]
		if tech then
			for n = least, math.min(#keys, #tech.Seq - 1) do
				if string.sub(keys, #keys - n + 1) == string.sub(tech.Seq, 1, n) and fits(tech, #keys - n + 1) then more = true end
			end
		end
	end
	return best and best.Tech, more
end
-- Pas léger (qinggong). Avec du Qi on file, sans Qi on court comme tout le monde.
Config.WalkSpeed, Config.RunSpeed, Config.LightCost = 16, 23, 3
function Config.LightSpeed(qi, qiMax) return Config.RunSpeed + 0.15 * math.min(qiMax, Config.LightQiMax) * math.clamp(qi / (0.4 * qiMax), 0, 1) end
-- Saut mural : on part vers là où l'on se dirige, sinon vers là où l'on regarde, sans jamais rentrer dans le mur
function Config.WallLeap(normal, move, look)
	local wish = move.Magnitude > 0.1 and move or look
	wish = Vector3.new(wish.X, 0, wish.Z)
	if wish.Magnitude > 0.05 then wish = wish.Unit end
	local away = wish.X * normal.X + wish.Z * normal.Z
	local least = 0.45 -- toujours assez d'élan pour décoller du mur
	if away < least then wish = wish + normal * (least - away) end
	wish = Vector3.new(wish.X, 0, wish.Z)
	return wish.Unit
end
Config.LightQiMax = 200 -- au-delà, plus de Qi dure plus longtemps mais ne fait plus courir plus vite
-- Touches : chacun peut les changer
Config.KeyOrder = { "L", "H", "P", "Leger", "Esquive", "Cible", "Mediter", "Perso", "Carte", "Aide", "Atelier", "Secte", "QG", "Epee", "Poing", "Lance", "Pilule1", "Pilule2", "Pilule3", "Pilule4", "Percee", "Jauger", "Tortue", "Masque", "Intention", "Transmis", "Lignee", "Vide", "Vol", "Interdit", "Arcanes", "Tech1", "Tech2", "Tech3", "Tech4", "Escouade", "Formation", "Quetes", "Discret" }
Config.KeyActions = {
	L = { "Attaque légère", "Clic" }, H = { "Attaque lourde", "R" }, P = { "Parade", "F" }, Leger = { "Pas léger (maintenir)", "LeftShift" }, Esquive = { "Esquive", "Q" }, Cible = { "Verrouiller une cible", "Z" },
	Mediter = { "Méditer", "G" }, Perso = { "Mon personnage", "C" }, Carte = { "Carte du monde", "M" }, Aide = { "Afficher l'aide", "H" }, Atelier = { "Atelier de techniques", "T" }, Secte = { "Secte", "Y" }, QG = { "Quartier général", "U" },
	Epee = { "Prendre l'épée", "One" }, Poing = { "Combattre à mains nues", "Two" }, Lance = { "Prendre la lance", "Three" },
	Pilule1 = { "Pilule de sang", "Four" }, Pilule2 = { "Pilule de Qi", "Five" }, Pilule3 = { "Pilule du tigre", "Six" }, Pilule4 = { "Pilule de purge", "Seven" },
	Percee = { "Percée et respiration", "B" }, Jauger = { "Jauger quelqu'un", "V" }, Tortue = { "Respiration de la Tortue", "X" },
	Masque = { "Masquer son aura", "J" }, Intention = { "Intention meurtrière", "I" },
	Transmis = { "Art transmis par mon maître", "N" }, Lignee = { "Ma lignée et ma secte", "O" },
	Vide = { "Pas du vide", "L" }, Vol = { "Vol sur l'épée", "P" }, Interdit = { "Technique secrète", "Eight" }, Arcanes = { "Mes techniques secrètes", "Nine" },
	Tech1 = { "Lancer la technique 1", "Zero" }, Tech2 = { "Lancer la technique 2", "Minus" }, Tech3 = { "Lancer la technique 3", "Equals" }, Tech4 = { "Lancer la technique 4", "BackSlash" },
	Quetes = { "Journal des quêtes", "RightBracket" },
	Formation = { "Former le cercle d'escouade", "Quote" },
	Escouade = { "Escouade et discrétion", "Comma" }, Discret = { "Cacher ses couleurs", "Period" },
}
Config.KeyTaken = { "W", "A", "S", "D", "Up", "Down", "Left", "Right", "Space", "Escape", "Slash", "Tab", "K", "E", "Unknown", "Return", "LeftSuper", "RightSuper" }
Config.LearnNeeded = 8 -- essais pour réapprendre une technique avec une autre arme
Config.MaxStars = 12
Config.ComboWindow = 1.2 -- temps maximum entre deux touches d'une suite
Config.ParryWindow = 0.35
Config.DodgeWindow = 0.2 -- esquivé pile à temps : l'autre est déséquilibré
Config.CounterTime, Config.CounterPower = 1.6, 1.3 -- le premier coup après une défense parfaite
Config.SwingSpeed = 0.55 -- allure pendant qu'on frappe
-- Posture : elle monte à chaque coup encaissé, bien plus vite en garde. Pleine, elle cède.
Config.Posture = { Light = 5, Heavy = 12, Tech = 12, Guard = 2.3, Parry = 34, Dodge = 18, Rest = 1.5, Heal = 14, Break = 1.6, Power = 1.35, Tiers = { 70, 100, 150, 220 } }

Config.WeaponOrder = { "Epee", "Poing", "Lance" }
Config.Weapons = {
	Epee = { Name = "Épée", Range = 8, Light = 8, Heavy = 15, LightTime = 0.4, HeavyTime = 0.75, Tech = 1 },
	Poing = { Name = "Poing", Range = 6, Light = 6, Heavy = 13, LightTime = 0.28, HeavyTime = 0.6, Tech = 1.1 },
	Lance = { Name = "Lance", Range = 11, Light = 8, Heavy = 16, LightTime = 0.52, HeavyTime = 0.9, Tech = 0.95 },
}

Config.PrincipleOrder = { "Rapide", "Lourd", "Fluide", "Defense" }
Config.Principles = {
	Rapide = { Name = "Rapide", Desc = "Trois coups enchaînés, préparation courte." },
	Lourd = { Name = "Lourd", Desc = "Brise la garde et repousse, préparation plus longue." },
	Fluide = { Name = "Fluide", Desc = "Tu glisses vers l'avant sans pouvoir être touché." },
	Defense = { Name = "Défense inébranlable", Desc = "Une onde autour de toi, puis 3 s de dégâts réduits de moitié." },
}

Config.StatOrder = { "Puissance", "Portee", "Zone", "Vitesse" }
Config.StatNames = { Puissance = "Puissance", Portee = "Portée", Zone = "Zone", Vitesse = "Vitesse" }

Config.FlawOrder = { "Aucune", "Lente", "Blessure", "Gourmande" }
Config.Flaws = {
	Aucune = { Name = "Aucune", Bonus = 0, Desc = "Pas de point en plus." },
	Lente = { Name = "Longue préparation", Bonus = 2, Desc = "+2 points, mais l'ennemi te voit venir." },
	Blessure = { Name = "Blessure en retour", Bonus = 2, Desc = "+2 points, mais tu perds 10 de vie." },
	Gourmande = { Name = "Dévore le Qi", Bonus = 2, Desc = "+2 points, mais coûte 20 Qi de plus." },
}

Config.Colors = {
	{ Name = "Azur", Color = Color3.fromRGB(70, 170, 255) },
	{ Name = "Prunier", Color = Color3.fromRGB(255, 95, 160) },
	{ Name = "Or", Color = Color3.fromRGB(255, 200, 60) },
	{ Name = "Jade", Color = Color3.fromRGB(60, 220, 150) },
	{ Name = "Démon", Color = Color3.fromRGB(150, 60, 255) },
	{ Name = "Sang", Color = Color3.fromRGB(230, 30, 45) },
}

Config.ShapeCount = 8
Config.MaxStyle = 999999

-- Sectes
Config.PhilosophyOrder = { "Force", "Liberte", "Justice", "Instant" }
Config.Philosophies = {
	Force = { Name = "La force", Principle = "Lourd", Desc = "« Une montagne ne s'excuse pas. »" },
	Liberte = { Name = "La liberté", Principle = "Fluide", Desc = "« Le vent n'a pas de maître. »" },
	Justice = { Name = "La justice", Principle = "Defense", Desc = "« Protéger avant de frapper. »" },
	Instant = { Name = "L'instant", Principle = "Rapide", Desc = "« Une fleur tombe, la lame est déjà rentrée. »" },
}
Config.BanOrder = { "Aucun", "Esquive", "Dos", "Arme" }
Config.Bans = {
	Aucun = { Name = "Aucun", Desc = "Pas d'interdit, pas de bonus." },
	Esquive = { Name = "Ne jamais esquiver", Desc = "+10 % de dégâts tant que tu n'esquives pas." },
	Dos = { Name = "Jamais dans le dos", Desc = "-10 % de dégâts reçus tant que tu ne frappes personne dans le dos." },
	Arme = { Name = "Une seule arme", Desc = "Ton Qi revient 25 % plus vite si tu ne te bats qu'avec l'arme de la secte." },
}
Config.BanPenalty = 45 -- secondes sans bonus après une faute
Config.EmblemShapes = { "Cercle", "Carré", "Losange", "Sceau" }
Config.Glyphs = { "劍", "拳", "龍", "虎", "花", "月", "山", "雷", "火", "蓮" }
Config.GlyphNames = { "Épée", "Poing", "Dragon", "Tigre", "Fleur", "Lune", "Montagne", "Foudre", "Feu", "Lotus" }
Config.DefaultRanks = { "Disciple externe", "Disciple interne", "Disciple principal", "Ancien", "Maître" }

-- Région : tout ce qui a une place sur la carte (le dojo est au centre)
Config.Places = {
	{ Name = "Dojo de la Vallée", Sub = "Terre d'entraînement", X = 0, Z = -15, R = 95 },
	{ Name = "Ville de Qinghe", Sub = "Marché et maisons", X = 0, Z = 300, R = 115 },
	{ Name = "Forêt de bambous", Sub = "Bois · bandits", X = -330, Z = 0, R = 150 },
	{ Name = "Mont de Fer", Sub = "Pierre et fer · bandits", X = 340, Z = -20, R = 185 },
}
-- Les Plaines centrales, loin à l'est de la vallée. Coordonnées de la ville : autour de Config.Plains.
Config.Plains = Vector3.new(4000, 0, 0)
do
	local x = Config.Plains.X
	for _, place in ipairs({
		{ Name = "Luoyang", Sub = "La grande ville des Plaines centrales", X = x, Z = 0, R = 285 },
		{ Name = "Village des Saules", Sub = "Rizières et gens simples", X = x - 560, Z = 330, R = 120 },
		{ Name = "Collines du Loup", Sub = "Bandits", X = x + 470, Z = 420, R = 80 },
		{ Name = "Bois des Pendus", Sub = "Bandits · bois", X = x - 520, Z = -430, R = 110 },
	}) do table.insert(Config.Places, place) end
end
@@TERRE@@
-- Ressources et quartier général
Config.ResOrder = { "Or", "Bois", "Pierre", "Fer" }
Config.MaxRes = 9999
Config.StartRes = { Or = 40, Bois = 0, Pierre = 0, Fer = 0 }
Config.PlotCost = 40 -- or
Config.Harvest = { Bois = 3, Pierre = 3, Fer = 2 }
Config.HarvestDelay = 25
Config.BuildingOrder = { "Dojo", "Biblio", "Meditation" }
Config.MaxLevel = 3
Config.Buildings = {
	Dojo = { Name = "Dojo", X = 0, Z = 26, Turn = 0, Cost = { Or = 30, Bois = 12, Pierre = 6 }, Desc = "Des mannequins chez toi, et tes techniques y progressent plus vite." },
	Biblio = { Name = "Bibliothèque", X = -30, Z = -6, Turn = -90, Cost = { Or = 40, Bois = 10, Pierre = 8 }, Desc = "Moins d'essais pour réapprendre une technique avec une autre arme." },
	Meditation = { Name = "Salle de méditation", X = 29, Z = -6, Turn = 90, Cost = { Or = 40, Bois = 6, Pierre = 12 }, Desc = "Ton Qi revient plus vite quand tu médites à ton QG." },
}
-- Prix pour passer au niveau donné, ou nil s'il n'existe pas
function Config.BuildCost(id, level)
	if level > Config.MaxLevel then return nil end
	local cost = {}
	for res, n in pairs(Config.Buildings[id].Cost) do cost[res] = math.floor(n * ({ 1, 2.5, 5 })[level]) end
	if level > 1 then cost.Fer = level == 2 and 6 or 16 end
	return cost
end
function Config.LearnNeed(library) return Config.LearnNeeded - 2 * (library or 0) end
function Config.BuildingEffect(id, level)
	if level == 0 then return "Pas encore construit" end
	if id == "Dojo" then return "+" .. level .. " maîtrise par coup réussi au QG" end
	if id == "Biblio" then return Config.LearnNeed(level) .. " essais au lieu de " .. Config.LearnNeeded end
	return "Qi +" .. level * 50 .. " % en méditant au QG"
end
Config.Offers = {
	{ Name = "Acheter 3 bois", Give = { Or = 12 }, Get = { Bois = 3 } },
	{ Name = "Acheter 3 pierres", Give = { Or = 12 }, Get = { Pierre = 3 } },
	{ Name = "Acheter 2 fers", Give = { Or = 18 }, Get = { Fer = 2 } },
	{ Name = "Vendre 3 bois", Give = { Bois = 3 }, Get = { Or = 5 } },
	{ Name = "Vendre 3 pierres", Give = { Pierre = 3 }, Get = { Or = 5 } },
	{ Name = "Vendre 2 fers", Give = { Fer = 2 }, Get = { Or = 8 } },
}
function Config.CostText(cost)
	local t = {}
	for _, id in ipairs(Config.ResOrder) do if cost[id] then table.insert(t, cost[id] .. " " .. string.lower(id)) end end
	return table.concat(t, ", ")
end

-- Chemins : largeur, puis points
Config.Roads = {
	{ 14, { 0, 64 }, { 0, 335 } },
	{ 9, { 0, 130 }, { -140, 70 }, { -150, -180 }, { 0, -265 }, { 150, -180 }, { 145, 85 }, { 0, 130 } },
	{ 9, { -140, 70 }, { -335, 10 } },
	{ 9, { 145, 85 }, { 240, 90 }, { 275, 10 } },
	{ 16, { 4000, 262 }, { 4000, 480 }, { 4000, 760 } },
	{ 14, { 4262, 0 }, { 4420, 40 }, "Shaolin" },
	{ 12, { 4420, 40 }, { 4640, -210 }, { 4960, -290 }, { 5200, -240 }, "Mendiants" },
	{ 6, { 3080, -1120 }, { 2990, -1150 }, "Hao" }, -- il commence dans l'herbe, à l'écart de la route du nord
	{ 12, { 4640, -210 }, { 4620, -480 }, { 4560, -700 }, "Peng" },
	{ 12, { 4960, -290 }, { 5080, -560 }, { 5060, -900 }, { 5250, -1200 }, "Murong" },
	{ 12, { 3738, 0 }, { 3560, 20 }, "MontHua" },
	{ 12, { 3560, 20 }, { 3440, 180 }, { 3440, 262 } },
	{ 8, { 3560, 20 }, { 3500, -180 }, { 3480, -390 } },
	{ 12, { 3440, 400 }, { 3310, 440 }, "Zhongnan" },
	{ 12, { 3500, -180 }, { 3240, -460 }, { 2820, -440 }, "Kongtong" },
	{ 10, { 2820, -440 }, { 2550, -690 }, { 2100, -880 }, { 1770, -720 }, "Kunlun" },
	{ 10, { 2100, -880 }, { 1940, -1040 }, { 1880, -1190 } },
	{ 10, { 1940, -1040 }, { 2000, -1330 }, "Soleil" },
	{ 12, { 4000, 760 }, { 3840, 880 }, "Wudang" },
	{ 12, { 4000, 760 }, { 4120, 930 }, "Zhuge" },
	{ 12, { 4000, 480 }, { 4270, 520 }, { 4470, 480 }, { 4620, 640 }, "ForetVerte" },
	{ 12, { 4470, 480 }, { 4500, 560 }, { 5060, 660 }, { 5180, 860 }, "Namgung" },
	{ 12, { 3310, 440 }, { 2780, 450 }, { 2640, 640 }, "Tang" },
	{ 10, { 2640, 640 }, { 2340, 530 }, { 2050, 680 }, { 1990, 860 }, "Qingcheng" },
	{ 10, { 2050, 680 }, { 1440, 900 }, { 1440, 1300 }, { 1530, 1480 }, "Potala" },
	{ 10, { 2640, 640 }, { 2730, 1100 }, { 2670, 1320 }, { 2350, 1400 }, "Emei" },
	{ 10, { 2730, 1100 }, { 2920, 1560 }, { 3100, 1760 }, { 3140, 2000 } },
	{ 12, { 4120, 930 }, { 4520, 1260 }, { 4560, 1700 }, "CoursDeau" },
	{ 10, { 4520, 1260 }, { 5000, 1420 }, { 4860, 1880 }, { 4860, 2300 }, { 4980, 2490 } },
	{ 10, { 4960, 2700 }, { 4900, 2850 }, "Bete" },
	{ 10, { 2940, -460 }, { 3100, -900 }, { 3140, -1500 }, { 3440, -2050 }, "Glace" },
	{ 7, { 3010, 2130 }, { 2910, 2180 }, "HallMort" },
	{ 6, { 3140, 2260 }, { 3350, 2540 }, { 3440, 2660 }, "Culte" },
	{ 7, { 3010, 2130 }, { 2500, 2250 }, "Sang" },
}
-- Un nom de domaine au bout d'un chemin : la route va jusqu'à sa porte
for _, road in ipairs(Config.Roads) do
	if type(road[#road]) == "string" then
		for _, d in ipairs(Config.Domains) do
			if d.Id == road[#road] then
				local gate = Config.DomainPoint(d, 0, 0, -d.Front)
				road[#road] = { gate.X, gate.Z }
				break
			end
		end
	end
end
@@RELIEF@@
-- Endroits où l'on ne peut pas fonder de secte
Config.NoBuild = {
	{ Name = "du dojo", X = 0, Z = -15, R = 150 }, { Name = "de la ville", X = 0, Z = 300, R = 155 },
	{ Name = "du camp de bandits", X = -350, Z = 10, R = 85 }, { Name = "du camp de bandits", X = 235, Z = 95, R = 85 },
	{ Name = "des Falaises jumelles", X = 195, Z = -60, R = 78 },
	{ Name = "de Luoyang", X = 4000, Z = 0, R = 425 }, 
	{ Name = "du village", X = 3400, Z = 330, R = 200 }, { Name = "des bandits", X = 4470, Z = 480, R = 95 }, { Name = "des bandits", X = 3480, Z = -430, R = 95 },
}
for _, d in ipairs(Config.Domains) do table.insert(Config.NoBuild, { Name = "d'un grand domaine", X = Config.Plains.X + d.X, Z = d.Z, R = d.R + 45 }) end
for _, s in ipairs(Config.Spots) do table.insert(Config.NoBuild, { Name = "d'un lieu connu", X = Config.Plains.X + s.X, Z = s.Z, R = s.R + 45 }) end
for _, m in ipairs(Config.Mounts) do table.insert(Config.NoBuild, { Name = "d'une montagne sacrée", X = Config.Plains.X + m.X, Z = m.Z, R = m.R * 0.5 }) end
for i = 5, #Config.Camps do table.insert(Config.NoBuild, { Name = Config.Camps[i].Kind and "du culte" or "des bandits", X = Config.Camps[i].X, Z = Config.Camps[i].Z, R = 95 }) end
Config.LandHalf = { 45, 58, 72 } -- demi-largeur du terrain selon sa taille
Config.LandCost = { [2] = { Or = 300, Pierre = 60 }, [3] = { Or = 900, Pierre = 160, Fer = 20 } }
Config.WorldRadius = 720

function Config.RoadDistance(x, z)
	local best = math.huge
	local p = Vector3.new(x, 0, z)
	for _, road in ipairs(Config.Roads) do
		for i = 2, #road - 1 do
			local a, b = Vector3.new(road[i][1], 0, road[i][2]), Vector3.new(road[i + 1][1], 0, road[i + 1][2])
			local d = b - a
			local t = math.clamp((p - a):Dot(d) / d:Dot(d), 0, 1)
			best = math.min(best, (p - (a + d * t)).Magnitude)
		end
	end
	return best
end
function Config.LandCFrame(land)
	return CFrame.new(land.X, land.Y or 0, land.Z) * CFrame.Angles(0, math.rad(land.Turn), 0)
end
-- Peut-on poser une secte ici ? ground(x, z) donne la hauteur du sol, others les terrains déjà pris.
-- Renvoie la hauteur du plateau et la profondeur des fondations, ou nil et la raison.
function Config.CheckLand(land, ground, others)
	local half = land.Half or Config.LandHalf[1]
	local extra = half - Config.LandHalf[1]
	local flat = Vector3.new(land.X, 0, land.Z)
	if flat.Magnitude > Config.WorldRadius and not Config.InPlains(land.X, land.Z) then return nil, "Tu es au bout de la région." end
	for _, zone in ipairs(Config.NoBuild) do
		if Vector3.new(land.X - zone.X, 0, land.Z - zone.Z).Magnitude < zone.R + extra then return nil, "Trop près " .. zone.Name .. "." end
	end
	if Config.RoadDistance(land.X, land.Z) < 54 + extra then return nil, "Trop près d'un chemin." end
	for _, other in ipairs(others) do
		if Vector3.new(land.X - other.X, 0, land.Z - other.Z).Magnitude < half + (other.Half or Config.LandHalf[1]) + 35 then return nil, "Trop près d'une autre secte." end
	end
	local cf = Config.LandCFrame({ X = land.X, Y = 0, Z = land.Z, Turn = land.Turn })
	local low, high = math.huge, -math.huge
	for ix = -2, 2 do
		for iz = -2, 2 do
			local p = (cf * CFrame.new(ix * (half - 3) / 2, 0, iz * (half - 3) / 2)).Position
			local y = ground(p.X, p.Z)
			if not y then return nil, "Le sol n'est pas visible ici, rapproche-toi." end
			low, high = math.min(low, y), math.max(high, y)
		end
	end
	if land.X > 1500 and low < 1 then return nil, "Trop près de l'eau." end
	if high - low > 24 then return nil, "Le terrain est trop en pente." end
	return high + 1, high - low + 4
end

------------------------------------------------------------------
-- Pièces d'une secte : bâtiments et décorations, posés librement sur le terrain
------------------------------------------------------------------
-- W, D : place occupée. Flat : peut se superposer aux autres pièces.
Config.Pieces = {
	Dojo = { Name = "Dojo", Building = true, W = 43, D = 30 },
	Biblio = { Name = "Bibliothèque", Building = true, W = 29, D = 25 },
	Meditation = { Name = "Salle de méditation", Building = true, W = 31, D = 31 },
	Lanterne = { Name = "Lanterne", W = 3, D = 3, Cost = { Or = 6, Bois = 2 } },
	Muret = { Name = "Mur d'enceinte", W = 14, D = 3, Cost = { Bois = 2, Pierre = 4 } },
	Banniere = { Name = "Bannière", W = 6, D = 2, Cost = { Or = 15 } },
	Statue = { Name = "Lion gardien", W = 5, D = 6, Cost = { Or = 40, Pierre = 10 } },
	Encens = { Name = "Brûleur d'encens", W = 5, D = 5, Cost = { Or = 25, Fer = 2 } },
	Prunier = { Name = "Prunier", W = 5, D = 5, Cost = { Or = 25 } },
	Pin = { Name = "Pin", W = 4, D = 4, Cost = { Or = 12 } },
	Rocher = { Name = "Rocher", W = 7, D = 6, Cost = { Pierre = 5 } },
	Bassin = { Name = "Bassin", W = 20, D = 15, Cost = { Or = 60, Pierre = 15 } },
	Pont = { Name = "Petit pont", W = 6, D = 20, Flat = true, Cost = { Or = 20, Bois = 12 } },
	Allee = { Name = "Allée de pierre", W = 10, D = 10, Flat = true, Cost = { Pierre = 3 } },
	Banc = { Name = "Banc", W = 7, D = 3, Cost = { Bois = 4 } },
}
Config.DecoOrder = { "Lanterne", "Muret", "Banniere", "Statue", "Encens", "Prunier", "Pin", "Rocher", "Bassin", "Pont", "Allee", "Banc" }
Config.MaxDeco = { 40, 65, 90 }
Config.MoveCost = { Or = 25 } -- déplacer un bâtiment ; une décoration se déplace gratuitement
Config.Roofs = {
	{ Name = "Ardoise", Color = Color3.fromRGB(38, 44, 58) }, { Name = "Jade", Color = Color3.fromRGB(38, 92, 76) }, { Name = "Rouge", Color = Color3.fromRGB(120, 34, 32) },
	{ Name = "Or impérial", Color = Color3.fromRGB(190, 140, 45) }, { Name = "Nuit", Color = Color3.fromRGB(24, 22, 30) },
}
Config.Walls = {
	{ Name = "Chaux", Color = Color3.fromRGB(232, 224, 208) }, { Name = "Sable", Color = Color3.fromRGB(205, 180, 145) }, { Name = "Bois clair", Color = Color3.fromRGB(160, 110, 70) },
	{ Name = "Pierre", Color = Color3.fromRGB(150, 148, 145) }, { Name = "Encre", Color = Color3.fromRGB(62, 56, 62) },
}

local function corners(p)
	local info = Config.Pieces[p.Kind]
	local co, si = math.cos(math.rad(p.Turn)), math.sin(math.rad(p.Turn))
	local out = {}
	for i, c in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
		local x, z = c[1] * info.W / 2, c[2] * info.D / 2
		out[i] = { p.X + x * co + z * si, p.Z - x * si + z * co }
	end
	return out
end
local function apart(a, b) -- une ligne sépare-t-elle les deux rectangles ?
	for i = 1, 2 do
		local nx, nz = a[i + 1][1] - a[i][1], a[i + 1][2] - a[i][2]
		local lowA, highA, lowB, highB = math.huge, -math.huge, math.huge, -math.huge
		for k = 1, 4 do
			local da, db = a[k][1] * nx + a[k][2] * nz, b[k][1] * nx + b[k][2] * nz
			lowA, highA, lowB, highB = math.min(lowA, da), math.max(highA, da), math.min(lowB, db), math.max(highB, db)
		end
		if highA <= lowB + 0.01 or highB <= lowA + 0.01 then return true end
	end
	return false
end
-- Une pièce peut-elle aller ici ? skip : numéro de la pièce que l'on déplace
function Config.CheckPiece(piece, pieces, size, skip)
	local info = Config.Pieces[piece.Kind]
	local half = Config.LandHalf[size]
	local mine = corners(piece)
	for _, c in ipairs(mine) do
		if math.abs(c[1]) > half - 0.5 or math.abs(c[2]) > half - 0.5 then return false, "Ça dépasse du terrain." end
	end
	local gate = { { -12, -half }, { 12, -half }, { 12, -half + 11 }, { -12, -half + 11 } }
	if not info.Flat and not (apart(mine, gate) or apart(gate, mine)) then return false, "Laisse l'entrée libre." end
	local deco = 0
	for _, other in ipairs(pieces) do
		if other.Uid ~= skip then
			local o = Config.Pieces[other.Kind]
			if not o.Building then deco += 1 end
			if info.Building and other.Kind == piece.Kind then return false, "Tu as déjà ce bâtiment." end
			if not info.Flat and not o.Flat then
				local theirs = corners(other)
				if not (apart(mine, theirs) or apart(theirs, mine)) then return false, "Trop près : " .. o.Name .. "." end
			end
		end
	end
	if not info.Building and deco >= Config.MaxDeco[size] then return false, "Maximum de décorations atteint (" .. Config.MaxDeco[size] .. ")." end
	return true
end
function Config.PieceCFrame(piece) return CFrame.new(piece.X, 0, piece.Z) * CFrame.Angles(0, math.rad(piece.Turn), 0) end

-- Charpentiers
Config.Carpenter = Vector3.new(34, 0, 300) -- son atelier, en ville
Config.NpcMaxLevel = 2
Config.NpcLabour = { 40, 110 }
Config.NpcTime = { 180, 480 } -- secondes, continue hors ligne
Config.PlayerLabour = { 25, 65, 160 } -- payé au joueur charpentier
Config.Strikes = { 8, 14, 22 } -- coups de marteau
Config.MaxCraft = 5
function Config.CraftNeed(level) return 20 * level end -- coups pour le niveau suivant
function Config.WithLabour(cost, labour)
	local out = table.clone(cost)
	out.Or = (out.Or or 0) + labour
	return out
end

-- Arts martiaux externes : le corps se forge en grimpant
Config.MaxBody = 20
function Config.BodyNeed(level) return 30 + 20 * level end -- hauteur à gravir pour le niveau suivant
Config.ClimbGain = { Mountain = 1, Wall = 0.4 }
-- Le corps utilise l'endurance, jamais le Qi
Config.ClimbCost = 5 -- endurance par seconde
Config.StaminaRest = 25 -- endurance rendue par seconde quand on ne grimpe pas
function Config.MaxStamina(level) return 100 + 10 * level end
-- Sauts de mur en mur sans retoucher le sol : 3 pour tout le monde, puis un de plus tous les 2 niveaux
Config.LeapCost = 6 -- endurance
function Config.Leaps(level, realm) return 3 + math.floor(level / 2) + math.floor(((realm or 1) - 1) / 2) end -- le corps, et un de plus tous les deux royaumes
function Config.LeapSpeed(level) return 42 + 1.5 * level end
function Config.MaxHealth(level) return 100 + 2 * level end
function Config.BodyPower(level) return 1 + 0.01 * level end -- coups légers et lourds

-- Salle secrète du grand hall : une fois par joueur
Config.Relic = { Name = "Lame du Silence", Basic = 1.12, Tech = 1.08 }
Config.Elixir = { Name = "Élixir du Souffle caché", Qi = 15 }

-- Le tuto dans la vallée, dans l'ordre
Config.Tuto = {
	{ Id = "Frapper", Need = 8, Text = "Frappe un mannequin ([L] : légère, [H] : lourde)" },
	{ Id = "Parer", Need = 3, Text = "Pare des coups avec [P], face au mannequin qui frappe" },
	{ Id = "Grimper", Need = 30, Text = "Grimpe à un mur ou une falaise (saute contre lui en gardant Espace appuyé)" },
	{ Id = "Mediter", Need = 6, Text = "Médite quelques secondes ([Mediter])" },
	{ Id = "Creer", Need = 1, Text = "Crée ta première technique ([Atelier])" },
	{ Id = "Maitre", Need = 1, Text = "Bats le maître du dojo sur l'estrade" },
}
Config.Arrival = Vector3.new(4000, Config.Ground(4000, 560) + 4, 560) -- sur la route, face à Luoyang ; la route monte, on arrive au-dessus du sol
Config.Gate = Vector3.new(56, 0.5, -4) -- la Porte du murim, dans la cour

-- La naissance. Chance : sur 100
Config.OriginOrder = { "Orphelin", "Marchand", "Disciple", "Famille" }
Config.Origins = {
	Orphelin = { Name = "Orphelin", Chance = 38, Gold = 0, Perk = "Recueilli par Shaolin : son disciple, sa robe, son bâton. Corps endurci : tes arts externes montent 25 % plus vite." },
	Marchand = { Name = "Enfant de marchand", Chance = 27, Gold = 150, Perk = "Sens des affaires : tu vends 20 % plus cher au marché." },
	Disciple = { Name = "Enfant d'une petite secte", Chance = 23, Gold = 40, Perk = "Bases solides : tes techniques progressent 25 % plus vite." },
	Famille = { Name = "Enfant d'une grande famille", Chance = 12, Gold = 80, Perk = "Sang noble : +10 Qi maximum. La famille rivale te surveille déjà." },
}
Config.RaisedBy = { Orphelin = "Shaolin" } -- élevé par une maison : on en est membre dès la naissance
Config.Families = {
	{ Name = "Namgung", Art = "l'épée noble", Rival = "Peng", Color = Color3.fromRGB(60, 110, 190) },
	{ Name = "Tang", Art = "les aiguilles et le poison", Rival = "Zhuge", Color = Color3.fromRGB(60, 140, 80) },
	{ Name = "Zhuge", Art = "les pièges et les formations", Rival = "Tang", Color = Color3.fromRGB(130, 90, 170) },
	{ Name = "Peng", Art = "le sabre lourd", Rival = "Namgung", Color = Color3.fromRGB(180, 60, 45) },
	{ Id = "Murong", Name = "Moyong", Art = "l'art de rendre chaque coup", Rival = "Namgung", Color = Color3.fromRGB(70, 160, 170) },
}
Config.TalentOrder = { "Ordinaire", "Doue", "Genie", "Celeste" }
Config.Talents = {
	Ordinaire = { Name = "Ordinaire", Chance = 55, Gain = 1, Color = Color3.fromRGB(205, 200, 195) },
	Doue = { Name = "Doué", Chance = 28, Gain = 1.15, Color = Color3.fromRGB(110, 190, 255) },
	Genie = { Name = "Génie", Chance = 13, Gain = 1.3, Color = Color3.fromRGB(200, 130, 255) },
	Celeste = { Name = "Don du ciel", Chance = 4, Gain = 1.5, Color = Color3.fromRGB(255, 205, 80) },
}
-- k va de 0 à 1
function Config.Draw(order, list, k)
	local left = k * 100
	for _, id in ipairs(order) do
		left -= list[id].Chance
		if left < 0 then return id end
	end
	return order[1]
end
-- La maison où l'on est né : sa tenue, son emblème et son Qi dès le premier jour
function Config.BirthHouse(birth)
	local family = birth and Config.Families[birth.Family or 0]
	return family and (family.Id or family.Name) or nil
end
function Config.OriginText(birth)
	local family = Config.Families[birth.Family or 0]
	return family and "Enfant de la famille " .. family.Name or Config.Origins[birth.Origin].Name
end

------------------------------------------------------------------
-- Luoyang : le plan de la ville, partagé par l'installateur et les habitants
------------------------------------------------------------------
-- Side : -1 à l'ouest de l'avenue, 1 à l'est. Z : place le long de l'avenue. Floors : étages en plus.
Config.City = {
	{ Kind = "Auberge", Glyph = "酒", At = { -6, 9.2 }, Id = "Auberge", Name = "Auberge du Dragon Ivre", Side = -1, Z = 102, Floors = 2, Host = "Aubergiste", Action = "Commander un repas" },
	{ Kind = "Forge", Glyph = "鐵", At = { 7, 3.6 }, Id = "Forge", Name = "Forge de Luoyang", Side = 1, Z = 102, Host = "Forgeron", Action = "Faire affûter" },
	{ Kind = "Relais", Glyph = "馬", At = { -6, -3 }, Id = "Relais", Name = "Relais de voyage", Side = 1, Z = 182, Host = "Palefrenier", Action = "Voyager" },
	{ Kind = "Menuisier", Glyph = "木", At = { 1, -0.6 }, Id = "Menuisier", Name = "Maître charpentier", Side = -1, Z = 182, Host = "Charpentier", Action = "Parler" },
	{ Kind = "Clinique", Glyph = "醫", At = { 0, 5 }, Id = "Clinique", Name = "Clinique des Cent Herbes", Side = -1, Z = 62, Host = "Médecin", Action = "Se faire soigner" },
	{ Kind = "Guilde", Glyph = "商", At = { 0, 5 }, Id = "Guilde", Name = "Guilde marchande", Side = 1, Z = 62, Floors = 1, Host = "Marchand", Action = "Acheter ou vendre" },
	{ Kind = "Alliance", Glyph = "盟", At = { 3, 0.4 }, Id = "Alliance", Name = "Bureau de l'Alliance murim", Side = -1, Z = -62, Floors = 1, Host = "Envoyé de l'Alliance", Action = "Voir les missions" },
	{ Kind = "The", Glyph = "茶", At = { 0, 9.6 }, Id = "The", Name = "Maison de thé des Mille Oreilles", Side = 1, Z = -62, Floors = 1, Host = "Serveuse de thé", Action = "Commander un thé" },
	{ Kind = "Banque", Glyph = "銀", At = { 0, 2 }, Id = "Banque", Name = "Banque du Dragon d'Argent", Side = 1, Z = -102, Host = "Banquier", Action = "Ouvrir ton coffre" },
	{ Kind = "Apothicaire", Glyph = "藥", At = { 0, 5 }, Id = "Apothicaire", Name = "Apothicaire", Side = -1, Z = -102, Host = "Apothicaire", Action = "Acheter des pilules" },
	{ Kind = "Armurerie", Glyph = "武", At = { 0, 3.6 }, Id = "Armurerie", Name = "Armurerie", Side = 1, Z = 142, Host = "Armurier", Action = "Choisir une armure" },
	{ Kind = "Tailleur", Glyph = "衣", At = { 0, 4.4 }, Id = "Tailleur", Name = "Tailleur", Side = -1, Z = 142, Host = "Tailleur", Action = "Essayer une tenue" },
	{ Kind = "Librairie", Glyph = "書", At = { 0, 3.8 }, Id = "Librairie", Name = "Librairie", Side = 1, Z = -142, Host = "Libraire", Action = "Fouiller les rayons" },
	{ Kind = "Ecole", Glyph = "學", At = { 0, 3 }, Name = "École des lettrés", Side = -1, Z = -142, Host = "Professeur" },
	{ Kind = "Garde", Glyph = "衛", At = { 6, 9.6 }, Id = "Garde", Name = "Poste de garde", Side = -1, Z = -182, Host = "Capitaine de la garde", Action = "Voir le capitaine" },
	{ Kind = "Temple", Glyph = "祖", At = { 4.6, 8 }, Name = "Temple des ancêtres", Side = 1, Z = -182, Floors = 1, Host = "Prêtre" },
}
-- La loi. Prime ajoutée à chaque faute, en or
Config.Crimes = { Coup = 20, Ko = 60, Garde = 40, GardeKo = 80 }
Config.MaxWanted = 5000
Config.OutlawAt = 100 -- à partir de cette prime, les autres joueurs peuvent t'arrêter dans les Plaines
Config.FolkHealth, Config.KoTime, Config.MaxGuards = 60, 25, 12
Config.JailMin, Config.JailMax = 30, 300 -- secondes
Config.HouseColumns = { 100, 135, 170, 205 }
Config.HouseRows = { 62, 102, 142, 182, 222, -62, -102, -142, -182 }
Config.StallColumns = { 62, 88, 114, 140, 166 } -- étals le long de l'avenue est-ouest
-- Un point d'un bâtiment, dans son propre repère : x le long de la façade, z vers le fond
function Config.CityPoint(b, x, y, z) return Config.Plains + Vector3.new(b.Side * (50 + z), y, b.Z - b.Side * x) end
for _, b in ipairs(Config.City) do
	if b.Kind == "Garde" then
		Config.Cells = {}
		for i = 1, 3 do Config.Cells[i] = Config.CityPoint(b, (i - 2) * 9.6 + 1, 4.2, 26) end
		Config.JailExit = Config.CityPoint(b, 0, 4, -24)
	end
end
Config.Trone = Config.Plains + Vector3.new(14, 48, -236) -- devant le chef de l'Alliance, dans la salle du haut
Config.Siege = Config.Plains + Vector3.new(14, 7, -228) -- pupitre des missions, dans le grand siège de l'Alliance
-- Où se tenir pour parler à un lieu de la ville
function Config.CitySpot(id)
	for _, b in ipairs(Config.City) do
		if b.Id == id then return Config.Plains + Vector3.new(b.Side * 42, 3, b.Z) end
	end
	return nil
end

-- Journée de 20 minutes : 16 en plein jour (5 h à 21 h), 4 de nuit
Config.DayLength = 1200
function Config.Hour(t)
	local u = (t % Config.DayLength) / Config.DayLength
	return u < 0.8 and 5 + u / 0.8 * 16 or (21 + (u - 0.8) / 0.2 * 8) % 24
end
-- Seconde de la journée où l'horloge marque h (de 5 à 29 : 25 veut dire 1 h du matin)
function Config.DaySecond(h) return h <= 21 and (h - 5) / 16 * 0.8 * Config.DayLength or (0.8 + (h - 21) / 8 * 0.2) * Config.DayLength end

-- Relais de voyage : on paie, mais seulement vers un relais déjà visité
Config.TravelCost = 8
Config.Relays = {
	{ Name = "Vallée du dojo", X = 24, Z = 262 }, { Name = "Luoyang", X = 4028, Z = 182 },
	{ Name = "Monastère Shaolin", X = 0, Z = 0 }, { Name = "Village des Saules", X = 3478, Z = 268 },
}
-- Un relais devant chaque grand domaine. Celui de Shaolin garde son numéro : les sauvegardes s'en souviennent.
for _, d in ipairs(Config.Domains) do
	local at = Config.DomainPoint(d, d.Id == "CoursDeau" and 0 or 30, 0, -d.Front - 26)
	if d.Id == "Shaolin" then
		Config.Relays[3].X, Config.Relays[3].Z, Config.Relays[3].Y = at.X, at.Z, d.Y
	else
		table.insert(Config.Relays, { Name = d.Name, X = at.X, Z = at.Z, Y = d.Id == "CoursDeau" and Config.Ground(at.X, at.Z) or d.Y, Hidden = d.Hidden })
	end
end
-- Réputation et missions de l'Alliance
Config.Fame = { { 0, "Inconnu" }, { 20, "Remarqué" }, { 60, "Respecté" }, { 150, "Renommé" }, { 400, "Héros du murim" } }
Config.SectFame = 20 -- pour fonder une secte
function Config.FameName(rep)
	local name = Config.Fame[1][2]
	for _, f in ipairs(Config.Fame) do if rep >= f[1] then name = f[2] end end
	return name
end
Config.Missions = {
	{ Id = "Bandit", Name = "Nettoyer les routes", Text = "Bats 5 bandits, où que tu sois.", Need = 5, Gold = 40, Rep = 6 },
	{ Id = "Chef", Name = "Une tête mise à prix", Text = "Bats un chef de bandits. Il campe dans les Collines du Loup, au sud-est de Luoyang.", Need = 1, Gold = 90, Rep = 12 },
	{ Id = "Shaolin", Name = "Lettre pour Shaolin", Text = "Porte cette lettre au temple Shaolin, à pied, à l'est de Luoyang.", Need = 1, Gold = 50, Rep = 5, X = Config.Relays[3].X, Z = Config.Relays[3].Z },
	{ Id = "Village", Name = "Remèdes pour le village", Text = "Porte ces remèdes au Village des Saules, à pied, à l'ouest.", Need = 1, Gold = 30, Rep = 5, X = 3440, Z = 300 },
	{ Id = "Bois", Name = "Bois pour les remparts", Text = "Rapporte 12 bois au bureau de l'Alliance.", Give = { Bois = 12 }, Need = 1, Gold = 55, Rep = 4 },
	{ Id = "Culte", Name = "Fanal rouge au sud", Text = "Bats 6 fidèles du culte. Leurs avant-postes gardent le sentier du sud, au-delà du Yangtsé.", Need = 6, Gold = 110, Rep = 14 },
	{ Id = "Defi", Name = "Montrer sa valeur", Text = "Demande audience à un maître, en haut de son bâtiment, puis bats-le à la stèle du défi.", Need = 1, Gold = 150, Rep = 18 },
	-- Toujours ajouter à la fin : la sauvegarde retient le numéro du contrat. On : l'événement compté ; Sit : secondes assis dans R de At ; Time : minutes ; Fame : réputation demandée
	{ Id = "Potiers", Name = "Glaise et sel", Text = "Porte ce sac de sel au Hameau des Potiers, à pied, au nord-est.", Need = 1, Gold = 70, Rep = 6, At = "@Hameau des Potiers" },
	{ Id = "Express", Name = "Pli urgent", Text = "Un pli pour le Monastère Shaolin, avant six minutes. À pied, et vite.", Need = 1, Gold = 110, Rep = 8, At = "#Shaolin", Time = 6 },
	{ Id = "Wudang", Name = "Lettre pour Wudang", Text = "Porte cette lettre au relais de Wudang, à pied, au sud-ouest.", Need = 1, Gold = 100, Rep = 9, At = "#Wudang", Fame = 15 },
	{ Id = "Fer", Name = "Fer pour la garde", Text = "Rapporte 8 fer au bureau de l'Alliance.", Give = { Fer = 8 }, Need = 1, Gold = 90, Rep = 6 },
	{ Id = "Cascade", Name = "Écouter la cascade", Text = "Médite 30 secondes à la Cascade du Dragon d'argent, et dis-nous ce que tu y entends.", Need = 30, Gold = 90, Rep = 8, At = "@Cascade du Dragon d'argent", R = 70, Sit = true },
	{ Id = "Aube", Name = "La falaise de l'aube", Text = "Va jusqu'à la Falaise de l'Aube. Quelqu'un y allume un feu, la nuit.", Need = 1, Gold = 130, Rep = 10, At = "@Falaise de l'Aube", Fame = 20 },
	{ Id = "Grotte", Name = "Le souffle ancien", Text = "Médite 45 secondes dans la Grotte du Souffle ancien. Ressors.", Need = 45, Gold = 160, Rep = 14, At = "@Grotte du Souffle ancien", R = 70, Sit = true, Fame = 40 },
	{ Id = "Battue", On = "Bandit", Name = "Grande battue", Text = "Bats 12 bandits. Les caravanes attendent.", Need = 12, Gold = 120, Rep = 12, Fame = 20 },
	{ Id = "Maitres", On = "Defi", Name = "Trois maîtres", Text = "Bats trois maîtres à la stèle du défi, dans les domaines de ton choix.", Need = 3, Gold = 400, Rep = 40, Fame = 60 },
	{ Id = "Purge", On = "Culte", Name = "Éteindre les fanaux", Text = "Bats 15 fidèles du Culte sur le sentier du sud.", Need = 15, Gold = 280, Rep = 30, Fame = 60 },
}
do
	local AT = { Bandit = "%Bandit", Chef = "%Chef", Culte = "%Culte", Battue = "%Bandit", Purge = "%Culte" }
	Config.MissionKinds = { { "Combat", { "Bandit", "Chef", "Culte", "Battue", "Purge" } }, { "Livraisons", { "Shaolin", "Village", "Bois", "Potiers", "Express", "Wudang", "Fer" } }, { "Duels", { "Defi", "Maitres" } }, { "Exploration", { "Cascade", "Aube", "Grotte" } } }
	for _, m in ipairs(Config.Missions) do m.At = m.At or AT[m.Id] end
end
Config.MealCost, Config.TeaCost = 3, 2
Config.RestCost, Config.RestTime, Config.RestGain = 6, 600, 1.25 -- une nuit à l'auberge : techniques 25 % plus vite pendant 10 min
Config.HealCost = 3
Config.ForgeCost = { { Or = 60, Fer = 6 }, { Or = 160, Fer = 14 }, { Or = 400, Fer = 30 } }
Config.ForgePower = 0.03 -- par affûtage

-- Les boutiques de Luoyang
Config.OutfitOrder = { "Lin", "Voyage", "Disciple", "Marchand", "Nuit", "Maitre" }
Config.Outfits = {
	Lin = { Name = "Habit de lin", Cost = { Or = 20 }, A = Color3.fromRGB(196, 178, 146), B = Color3.fromRGB(120, 98, 74), C = Color3.fromRGB(86, 62, 46) },
	Voyage = { Name = "Tenue de voyage", Cost = { Or = 55 }, A = Color3.fromRGB(84, 104, 82), B = Color3.fromRGB(70, 58, 48), C = Color3.fromRGB(178, 142, 88), Cape = true },
	Disciple = { Name = "Robe de disciple", Cost = { Or = 80 }, A = Color3.fromRGB(236, 234, 226), B = Color3.fromRGB(66, 92, 140), C = Color3.fromRGB(46, 64, 108), Skirt = true },
	Marchand = { Name = "Soies de marchand", Cost = { Or = 150 }, A = Color3.fromRGB(134, 44, 62), B = Color3.fromRGB(70, 28, 42), C = Color3.fromRGB(216, 172, 84), Skirt = true },
	Nuit = { Name = "Tenue de nuit", Cost = { Or = 220 }, A = Color3.fromRGB(34, 34, 44), B = Color3.fromRGB(24, 24, 32), C = Color3.fromRGB(150, 32, 40), Mask = true },
	Maitre = { Name = "Robe de grand maître", Cost = { Or = 500 }, A = Color3.fromRGB(38, 52, 92), B = Color3.fromRGB(238, 230, 212), C = Color3.fromRGB(224, 182, 88), Skirt = true, Cape = true },
}
@@SECTES@@
@@EMBLEMES@@
@@QIATTR@@
@@CORPS@@
@@ARCANES@@
@@CARTE@@
@@TRAITES@@
@@QUETES@@
Config.TrialRest = 600 -- secondes avant de regagner la récompense d'un même domaine
Config.MendCost = 5
Config.NeatRep = 2 -- réputation en plus par mission avec une tenue propre
function Config.WearText(wear) return wear >= 65 and "propre" or wear >= 30 and "abîmée" or "en lambeaux" end
Config.Armours = {
	{ Name = "Plastron de cuir", Cost = { Or = 80 }, Guard = 0.04, Color = Color3.fromRGB(112, 70, 44) },
	{ Name = "Armure à lamelles", Cost = { Or = 240, Fer = 10 }, Guard = 0.08, Color = Color3.fromRGB(96, 100, 114) },
	{ Name = "Cuirasse du général", Cost = { Or = 600, Fer = 30 }, Guard = 0.12, Color = Color3.fromRGB(150, 116, 50) },
}
Config.PillOrder = { "Sang", "Qi", "Tigre", "Purge" }
Config.Pills = {
	Sang = { Name = "Pilule de sang", Short = "Sang", Cost = { Or = 10 }, Text = "Rend la moitié de ta vie.", Color = Color3.fromRGB(196, 52, 48) },
	Qi = { Name = "Pilule de Qi", Short = "Qi", Cost = { Or = 14 }, Text = "Rend 60 Qi.", Color = Color3.fromRGB(70, 140, 220) },
	Tigre = { Name = "Pilule du tigre", Short = "Tigre", Cost = { Or = 25 }, Text = "+15 % aux coups légers et lourds pendant 2 minutes.", Color = Color3.fromRGB(226, 160, 50) },
	Purge = { Name = "Pilule de purge", Short = "Purge", Cost = { Or = 20 }, Text = "Retire 50 de toxicité.", Color = Color3.fromRGB(110, 190, 130) },
}
Config.MaxPills, Config.PillDelay, Config.TigerTime, Config.TigerPower = 10, 15, 120, 1.15
Config.BankRate, Config.BankDaily, Config.MaxBank = 0.02, 50, 100000
-- La librairie. Les chances sont affichées au joueur.
Config.SearchCost, Config.SearchDelay = { Or = 25 }, 600
Config.SearchOdds = { Manuel = 12, Traite = 30 } -- sur 100, le reste : un livre ordinaire
Config.Books = { "Mille recettes de nouilles", "L'art de perdre avec élégance", "Mémoires d'un âne de caravane", "Poèmes d'un comptable amoureux", "Traité incomplet sur l'invisibilité", "Mes 40 défaites, tome 3" }
Config.Manuals = {
	{ Id = "Nuage", Name = "Pas du nuage errant", Text = "tu peux esquiver 15 % plus souvent" },
	{ Id = "Grue", Name = "Souffle de la grue", Text = "ton Qi revient 15 % plus vite" },
	{ Id = "Os", Name = "Os de bronze", Text = "+10 de vie maximum" },
	{ Id = "Paume", Name = "Paume qui fend la pierre", Text = "coups lourds +8 %" },
	{ Id = "Faucon", Name = "Regard du faucon", Text = "la parade parfaite est plus facile" },
}
@@SAVOIRS@@
-- Solde du jour versée par le chef de l'Alliance, selon le rang (même ordre que Config.Fame)
Config.Pay = { 10, 25, 60, 120, 250 }
function Config.PayOf(rep)
	local n = 1
	for i, f in ipairs(Config.Fame) do if rep >= f[1] then n = i end end
	return Config.Pay[n]
end
Config.Rumours = {
	"« Le libraire ne sait pas ce qu'il vend. Un manuel sur huit fouilles environ, si tu es patient. »",
	"« Les chasseurs de primes prennent l'or de ta bourse. Jamais celui de la banque. »",
	"« Le chef de l'Alliance paie ses lames tous les jours. Il faut juste oser approcher du trône. »",
	"« Il y a une pièce fermée au-dessus du dojo de la vallée. Ceux qui grimpent bien le savent. »",
	"« Le forgeron laisse n'importe qui prendre le marteau. Le métal tombé du ciel, lui, coûte une fortune. »",
	"« Une mission rendue en haillons, l'Alliance s'en moque. En belle tenue, elle s'en souvient. »",
	"« Celui au chapeau, là-bas ? Personne ne sait. Il ne vient que la nuit. »",
}

-- Forger son épée
Config.Metals = {
	{ Name = "Fer de Luoyang", Cost = { Or = 40, Fer = 6 }, Power = 0.03, Color = Color3.fromRGB(176, 180, 188) },
	{ Name = "Acier plié cent fois", Cost = { Or = 180, Fer = 18 }, Power = 0.06, Color = Color3.fromRGB(214, 226, 240) },
	{ Name = "Fer tombé du ciel", Cost = { Or = 550, Fer = 40 }, Power = 0.09, Color = Color3.fromRGB(62, 60, 84) },
}
Config.Shapes = { "Droite", "Large", "Fine", "Courbe" }
Config.MaxBlades = 3
Config.StowAfter = 10 -- secondes sans combat avant de ranger son arme
-- Les quatre gestes, dans l'ordre. Points : ce que vaut chaque coup dans la qualité (90 en tout, le reste vient de l'expérience).
Config.ForgeSteps = {
	{ Id = "Chauffe", Name = "Chauffer", Hits = 1, Points = 18, Text = "Maintiens pour actionner le soufflet, lâche dans la zone claire" },
	{ Id = "Marteau", Name = "Marteler", Hits = 6, Points = 7.5, Text = "Frappe quand le repère passe dans la zone claire" },
	{ Id = "Trempe", Name = "Tremper", Hits = 1, Points = 15, Text = "Le métal refroidit : plonge la lame au bon moment" },
	{ Id = "Aiguise", Name = "Aiguiser", Hits = 3, Points = 4, Text = "Passe la pierre quand le repère est au milieu de la zone" },
}
Config.ForgeHits = 11
function Config.ForgeStep(i)
	for n, step in ipairs(Config.ForgeSteps) do
		if i <= step.Hits then return step, i, n end
		i -= step.Hits
	end
end
Config.Grades = { { 0, "grossière" }, { 40, "correcte" }, { 65, "belle" }, { 82, "remarquable" }, { 93, "chef-d'œuvre" } }
function Config.Grade(q)
	local name
	for _, g in ipairs(Config.Grades) do if q >= g[1] then name = g[2] end end
	return name
end
function Config.BladePower(blade) return Config.Metals[blade.Metal].Power * (0.6 + 0.8 * blade.Quality / 100) end
-- Position du repère (0 à 1) après t secondes, pour le geste numéro i, puis centre de la zone et note
function Config.ForgeAt(t, i)
	local step, k = Config.ForgeStep(i)
	if step.Id == "Chauffe" then return math.min(1, t / 3) end
	if step.Id == "Trempe" then return math.max(0, 1 - t / 4) end
	local u = (t * (step.Id == "Marteau" and 0.5 + 0.09 * k or 0.8 + 0.15 * k)) % 2
	return u < 1 and u or 2 - u
end
function Config.ForgeZone(i)
	local step, k = Config.ForgeStep(i)
	return step.Id == "Chauffe" and 0.78 or step.Id == "Trempe" and 0.4 or step.Id == "Aiguise" and 0.5 or 0.28 + (k * 37 % 45) / 100
end
function Config.ForgeScore(t, i) return math.clamp(1.15 - math.abs(Config.ForgeAt(t, i) - Config.ForgeZone(i)) / 0.24, 0, 1) end
-- Les deux enclumes ouvertes aux joueurs : où l'on se tient
Config.Anvils = {}
for _, b in ipairs(Config.City) do
	if b.Kind == "Forge" then for i, x in ipairs({ 5, -5.4 }) do Config.Anvils[i] = { Stand = Config.CityPoint(b, x, 4.05, -7.6), Anvil = Config.CityPoint(b, x, 3.8, -5), Fire = Config.CityPoint(b, x + 3, 3, -7.4), Bucket = Config.CityPoint(b, x - 2.7, 2.8, -5.6), Cam = Config.CityPoint(b, x - 4.4, 6.8, 0) } end end
end
-- Et celles des forges de secte
for _, w in ipairs(Config.Workshops) do
	if w.Kind == "Forge" then
		for _, x in ipairs({ 7.4, -7.4 }) do
			local function at(a, b, e) return (w.CF * CFrame.new(x + a, b, e)).Position end
			table.insert(Config.Anvils, { Stand = at(0, 3.05, -5.6), Anvil = at(0, 2.8, -3), Fire = at(3, 2, -5.4), Bucket = at(-2.7, 1.8, -3.6), Cam = at(-4.4, 5.8, 2) })
		end
	end
end

-- Sons. Ids : numéros du Creator Store (comptes officiels Pro Sound Effects et APM), tirés au hasard. Spare : fichier livré avec Roblox, si le premier ne charge pas.
Config.Sounds = {
	PasPierre = { Ids = { 9114523345 }, Volume = 0.2, Speed = 1.25, Spare = "action_footsteps_plastic.mp3", Far = 45, Life = 1 },
	PasHerbe = { Ids = { 9120062559, 9120062960, 9120063187 }, Volume = 0.45, Spare = "action_footsteps_plastic.mp3", SpareSpeed = 0.7, Far = 45, Life = 1 },
	PasTerre = { Ids = { 9118687058, 9118688017, 9118686201 }, Volume = 0.22, Speed = 1.1, Spare = "action_footsteps_plastic.mp3", SpareSpeed = 0.8, Far = 45, Life = 1 },
	PasBois = { Ids = { 9120880314 }, Volume = 0.4, Speed = 1.1, Spare = "action_footsteps_plastic.mp3", SpareSpeed = 0.6, Far = 45, Life = 1 },
	PasEau = { Ids = { 9125703162 }, Volume = 0.3, Speed = 1.1, Spare = "impact_water.mp3", SpareSpeed = 1.6, Far = 50, Life = 1 },
	PasNeige = { Ids = { 9114166413, 9114166629 }, Volume = 0.15, Speed = 1.3, Spare = "action_footsteps_plastic.mp3", SpareSpeed = 0.5, Far = 45, Life = 1 },
	EpeeLegere = { Ids = { 9120972321, 12222216 }, Volume = 0.4, Speed = 1.15, Spare = "swordslash.wav" },
	EpeeLourde = { Ids = { 9126229927, 12222208 }, Volume = 0.5, Spare = "swordlunge.wav" },
	Poing = { Ids = { 9120728815, 9120729007 }, Volume = 0.45, Speed = 1.15, Spare = "swordslash.wav", SpareSpeed = 0.7 },
	ImpactLame = { Ids = { 9113570506, 9117969687 }, Volume = 0.5, Speed = 1.2, Spare = "snap.mp3", SpareSpeed = 0.8 },
	ImpactPoing = { Ids = { 9117969687, 9117969717, 9113570506 }, Volume = 0.6, Spare = "snap.mp3", SpareSpeed = 0.6 },
	GrosImpact = { Ids = { 9113502506, 9117969717 }, Volume = 0.8, Speed = 0.85, Spare = "snap.mp3", SpareSpeed = 0.45 },
	Metal = { Ids = { 9119747120, 9119747138, 9119072660 }, Volume = 0.5, Spare = "unsheath.wav", SpareSpeed = 1.8 },
	Souffle = { Ids = { 9120698415 }, Volume = 0.35, Speed = 1.6, Far = 70, Life = 4 },
	Enclume = { Ids = { 9113133597 }, Volume = 0.35, Spare = "unsheath.wav", SpareSpeed = 2.4, Far = 105 },
	Cloche = { Ids = { 9125597120 }, Volume = 0.7, Speed = 0.7, Near = 40, Far = 700, Life = 14 },
	Gong = { Ids = { 9114630316, 9125585534 }, Volume = 0.55, Near = 40, Far = 420, Life = 9 },
	Tambour = { Ids = { 9113343212 }, Volume = 0.55, Far = 130, Life = 5 },
}
-- Boucles : numéro, volume, musique ou non
Config.Ambience = {
	Foule = { 9112885014, 0.22 }, Oiseaux = { 9112831327, 0.22 }, Grillons = { 9112764558, 0.2 }, Vent = { 9112777807, 0.35 }, Riviere = { 9119646672, 0.3 },
	MusiqueCalme = { 1837116223, 0.16, true }, MusiqueCulte = { 1843721367, 0.3, true }, MusiqueCombat = { 1845973140, 0.2, true },
}

-- Menu admin (touche K) : seulement dans Studio, ou pour le créateur du jeu
Config.AdminActions = {
	{ Id = "photo", Name = "Mode photo (caméra libre)", Photo = true },
	{ Id = "seal", Name = "Recevoir le Sceau du maître" },
	{ Id = "res", Name = "+500 de chaque ressource" },
	{ Id = "body", Name = "+2 niveaux d'arts externes" },
	{ Id = "stars", Name = "Techniques : 12 étoiles, toutes armes" },
	{ Id = "slots", Name = "Ouvrir les 10 emplacements de techniques" },
	{ Id = "relic", Name = "Lame du Silence et élixir" },
	{ Id = "craft", Name = "Maître charpentier" },
	{ Id = "finish", Name = "Finir tous mes chantiers" },
	{ Id = "fame", Name = "+50 de réputation" },
	{ Id = "shops", Name = "Remettre solde et librairie à zéro (+10 pilules)" },
	{ Id = "arts", Name = "Gagner tous les arts et neigong des domaines" },
	{ Id = "stade", Name = "Cultivation : stade suivant" },
	{ Id = "pic", Name = "Cultivation : au bord de la percée" },
	{ Id = "transcender", Name = "Royaume Transcendant (vol et Pas du vide)" },
	{ Id = "arcanes", Name = "Toutes les techniques secrètes" },
	{ Id = "epiphanie", Name = "Épiphanie (1 minute)" },
	{ Id = "quete", Name = "Histoire : étape suivante" },
	{ Id = "foudre", Name = "Tribulation : voir la foudre céleste" },
	{ Id = "meridien", Name = "Méridien : abîmer / guérir" },
	{ Id = "deviation", Name = "Déviation et toxicité : oui / non" },
	{ Id = "corps", Name = "Constitution suivante" },
	{ Id = "espion", Name = "Espion : confiance des réseaux" },
	{ Id = "merite", Name = "+150 de mérite dans ma faction" },
	{ Id = "chef", Name = "Devenir chef de ma faction" },
	{ Id = "contrat", Name = "Prime de joueur sur ma tête (+100 or)" },
	{ Id = "raid", Name = "Raid sur le village où je suis" },
	{ Id = "wanted", Name = "Devenir recherché (+150 or de prime)" },
	{ Id = "clean", Name = "Effacer ma prime, sortir de prison" },
	{ Id = "tuto", Name = "Finir le tuto" },
	{ Id = "naitreOrphelin", Name = "Naître : orphelin" },
	{ Id = "naitreMarchand", Name = "Naître : enfant de marchand" },
	{ Id = "naitreDisciple", Name = "Naître : petite secte" },
	{ Id = "naitreFamille", Name = "Naître : grande famille" },
	{ Id = "manuel", Name = "Découvrir le Manuel de l'Épée Divine" },
	{ Id = "repertoire", Name = "Apprendre tout le répertoire de ma maison" },
	{ Id = "circuit", Name = "Scène des méridiens : la suivante" },
	{ Id = "vfx", Name = "Effets de secte : la suivante" },
	{ Id = "vfxTout", Name = "Effets de secte : les voir tous" },
	{ Id = "heal", Name = "Vie et Qi au maximum" },
	{ Id = "god", Name = "Invincible : oui / non" },
	{ Id = "reset", Name = "Recommencer à zéro", Confirm = true },
}
Config.AdminPlaces = {
	{ Name = "Dojo", X = 0, Y = 5, Z = 40 },
	{ Name = "Ville", X = 0, Y = 5, Z = 250 },
	{ Name = "Forêt", X = -230, Y = 5, Z = 42 },
	{ Name = "Mont de Fer", X = 255, Y = 5, Z = 40 },
	{ Name = "Falaises", X = 195, Y = 5, Z = -30 },
	{ Name = "Salle secrète", X = -4, Y = 35.5, Z = -84 },
	{ Name = "Luoyang", X = 4000, Y = 5, Z = 330 },
	{ Name = "Siège Alliance", X = 4000, Y = 5, Z = -196 },
	{ Name = "Place et avis", X = 3984, Y = 5, Z = 16 },
	{ Name = "Poste de garde", X = 3976, Y = 5, Z = -182 },
	{ Name = "Village", X = 3450, Y = 5, Z = 240 },
	{ Name = "Mon QG" },
}
for i, d in ipairs(Config.Domains) do
	local at = Config.DomainPoint(d, 0, 5, -d.Front - 20)
	table.insert(Config.AdminPlaces, #Config.AdminPlaces, { Name = d.Name, X = at.X, Y = at.Y, Z = at.Z })
end

for _, s in ipairs(Config.Spots) do
	if s.Kind == "Cascade" or s.Kind == "Falaise" or s.Kind == "Grotte" or s.Kind == "Corps" then
		local at = (Config.SpotFrame(s) * CFrame.new(0, 5, -44)).Position
		table.insert(Config.AdminPlaces, #Config.AdminPlaces, { Name = s.Name, X = at.X, Y = at.Y, Z = at.Z })
	end
end

Config.KeyNames = { L = "Légère", H = "Lourde", P = "Parade" }

local function isInt(v, lo, hi)
	return type(v) == "number" and v == v and v % 1 == 0 and v >= lo and v <= hi
end

-- Vérifie une technique proposée. Renvoie une copie propre, ou nil et la raison.
-- extra : points offerts quand le principe suit la philosophie de la secte
function Config.ExtraPoints(sect, principle)
	return sect and Config.Philosophies[sect.Philosophy].Principle == principle and 1 or 0
end

function Config.Validate(spec, others, extra)
	if type(spec) ~= "table" then return nil, "Technique illisible." end
	if type(spec.Name) ~= "string" or #spec.Name < 3 or #spec.Name > 60 then
		return nil, "Donne un nom de 3 à 30 lettres."
	end
	if type(spec.Weapon) ~= "string" or not Config.Weapons[spec.Weapon] then return nil, "Choisis une arme." end
	if type(spec.Principle) ~= "string" or not Config.Principles[spec.Principle] then return nil, "Choisis un principe." end
	if type(spec.Flaw) ~= "string" or not Config.Flaws[spec.Flaw] then return nil, "Choisis une faiblesse." end
	if type(spec.Stats) ~= "table" then return nil, "Répartis tes points." end
	local stats, total = {}, 0
	for _, id in ipairs(Config.StatOrder) do
		local v = spec.Stats[id]
		if not isInt(v, 0, Config.MaxStat) then return nil, "Points invalides." end
		stats[id] = v
		total += v
	end
	if total > Config.Budget + Config.Flaws[spec.Flaw].Bonus + (extra or 0) then return nil, "Tu as mis trop de points." end
	local seq = spec.Seq
	if type(seq) ~= "string" or #seq < Config.MinSeq or #seq > Config.MaxSeq or string.find(seq, "[^LHP]") then
		return nil, "Choisis une suite de 3 à 6 touches."
	end
	local start = spec.Start == nil and "Neutre" or spec.Start
	if type(start) ~= "string" or not Config.Starts[start] then return nil, "Choisis un départ." end
	for _, other in pairs(others or {}) do
		if other.Seq == seq and (other.Start or "Neutre") == start then
			return nil, "« " .. other.Name .. " » a déjà cette suite avec ce départ."
		end
	end
	if not isInt(spec.Shape, 1, Config.ShapeCount) then return nil, "Choisis une forme d'aura." end
	if not isInt(spec.Style, 0, Config.MaxStyle) then return nil, "Style inconnu." end
	return {
		Name = spec.Name, Weapon = spec.Weapon, Principle = spec.Principle, Flaw = spec.Flaw, Stats = stats, Seq = seq, Start = start,
		Shape = spec.Shape, Style = spec.Style, Vfx = type(spec.Vfx) == "string" and Config.QiAttr[spec.Vfx] and spec.Vfx or nil,
	}
end

local function text(v, lo, hi) return type(v) == "string" and #v >= lo and #v <= hi and utf8.len(v) ~= nil end

function Config.ValidateSect(spec)
	if type(spec) ~= "table" then return nil, "Secte illisible." end
	if not text(spec.Name, 3, 60) then return nil, "Donne un nom de 3 à 30 lettres à ta secte." end
	if not text(spec.Motto, 0, 120) then return nil, "La devise est trop longue." end
	if type(spec.Weapon) ~= "string" or not Config.Weapons[spec.Weapon] then return nil, "Choisis une voie." end
	if type(spec.Philosophy) ~= "string" or not Config.Philosophies[spec.Philosophy] then return nil, "Choisis une philosophie." end
	if type(spec.Ban) ~= "string" or not Config.Bans[spec.Ban] then return nil, "Choisis un interdit." end
	if not isInt(spec.Color, 1, #Config.Colors) then return nil, "Choisis une couleur." end
	if not isInt(spec.Shape, 1, #Config.EmblemShapes) or not isInt(spec.Glyph, 1, #Config.Glyphs) then return nil, "Compose ton blason." end
	if type(spec.Ranks) ~= "table" then return nil, "Rangs illisibles." end
	local ranks = {}
	for i = 1, #Config.DefaultRanks do
		if not text(spec.Ranks[i], 2, 48) then return nil, "Chaque rang doit avoir un nom de 2 à 24 lettres." end
		ranks[i] = spec.Ranks[i]
	end
	return {
		Name = spec.Name, Motto = spec.Motto, Weapon = spec.Weapon, Philosophy = spec.Philosophy, Ban = spec.Ban,
		Color = spec.Color, Shape = spec.Shape, Glyph = spec.Glyph, Ranks = ranks,
	}
end

-- Dessine le blason d'une secte dans un cadre
function Config.DrawEmblem(parent, sect)
	local color = Config.Colors[sect.Color].Color
	local f = Instance.new("Frame")
	f.Name = "Blason"
	f.AnchorPoint, f.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0)
	f.Size = sect.Shape == 3 and UDim2.new(0.7, 0, 0.7, 0) or UDim2.new(0.94, 0, 0.94, 0)
	f.BackgroundColor3, f.BorderSizePixel = color, 0
	f.Rotation = sect.Shape == 3 and 45 or 0
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.Parent = f
	local corner = Instance.new("UICorner")
	corner.CornerRadius = sect.Shape == 1 and UDim.new(0.5, 0) or sect.Shape == 4 and UDim.new(0.22, 0) or UDim.new(0, 0)
	corner.Parent = f
	local line = Instance.new("UIStroke")
	line.Color, line.Thickness = Color3.fromRGB(22, 16, 20), 3
	line.Parent = f
	local l = Instance.new("TextLabel")
	l.AnchorPoint, l.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0)
	l.Size = UDim2.new(0.78, 0, 0.78, 0)
	l.BackgroundTransparency, l.Rotation = 1, -f.Rotation
	l.Text, l.TextColor3 = Config.Glyphs[sect.Glyph], Color3.fromRGB(255, 250, 240)
	l.Font, l.TextScaled = Enum.Font.GothamBlack, true
	l.Parent = f
	f.Parent = parent
	return f
end

-- Calcule l'effet réel d'une technique avec une arme et un nombre d'étoiles.
function Config.Compute(tech, weaponId, stars)
	local w, s, tier = Config.Weapons[weaponId], tech.Stats, Config.Tiers[Config.TierOf(tech)]
	local r = {
		Damage = (16 + 5 * s.Puissance) * w.Tech * tier.Power * (1 + 0.03 * math.max(0, (stars or 1) - 1)),
		Range = w.Range + 2 + 2 * s.Portee,
		Angle = 50 + 24 * s.Zone, -- ouverture totale en degrés
		Targets = 1 + s.Zone,
		Cooldown = math.max(4.5, tier.Cool - 0.3 * s.Vitesse),
		Windup = 0.45 - 0.05 * s.Vitesse,
		Cost = tier.Qi,
		Hits = 1,
		Break = false,
		Knock = 20,
		SelfDamage = 0,
	}
	if tech.Principle == "Rapide" then
		r.Hits = 3
		r.Windup *= 0.6
		r.Knock = 6
	elseif tech.Principle == "Lourd" then
		r.Damage *= 1.15
		r.Windup += 0.25
		r.Break = true
		r.Knock = 60
	elseif tech.Principle == "Fluide" then
		r.Range += 4
		r.Damage *= 0.95
	elseif tech.Principle == "Defense" then
		r.Damage *= 0.75
		r.Range *= 0.8
		r.Angle = 360
		r.Targets += 2
	end
	if tech.Flaw == "Lente" then r.Windup += 0.5 end
	if tech.Flaw == "Blessure" then r.SelfDamage = 10 end
	if tech.Flaw == "Gourmande" then r.Cost += 20 end
	r.Damage = math.min(r.Damage, tier.Cap)
	return r
end

return Config
